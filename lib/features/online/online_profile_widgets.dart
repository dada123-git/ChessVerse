import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_board.dart' show PieceView;
import '../board/chess_position.dart';
import '../library/library_content.dart';
import '../storage/models.dart' show kAvatarColors;
import 'chat_filter.dart';
import 'online_api.dart';
import 'online_service.dart';
import '../storage/app_data.dart';

/// Länder zur Auswahl (ISO-Code, Name). Andere Codes werden trotzdem angezeigt.
const kOnlineCountries = <(String, String, String)>[
  ('DE', 'Deutschland', 'Germany'),
  ('AT', 'Österreich', 'Austria'),
  ('CH', 'Schweiz', 'Switzerland'),
  ('NL', 'Niederlande', 'Netherlands'),
  ('BE', 'Belgien', 'Belgium'),
  ('LU', 'Luxemburg', 'Luxembourg'),
  ('FR', 'Frankreich', 'France'),
  ('IT', 'Italien', 'Italy'),
  ('ES', 'Spanien', 'Spain'),
  ('PL', 'Polen', 'Poland'),
  ('CZ', 'Tschechien', 'Czechia'),
  ('DK', 'Dänemark', 'Denmark'),
  ('GB', 'Großbritannien', 'United Kingdom'),
  ('US', 'USA', 'USA'),
  ('TR', 'Türkei', 'Turkey'),
  ('UA', 'Ukraine', 'Ukraine'),
];

/// Flagge als Emoji aus dem Ländercode (z. B. DE -> 🇩🇪), '' wenn unbekannt.
String countryFlag(String? code) {
  if (code == null || !RegExp(r'^[A-Z]{2}$').hasMatch(code)) return '';
  return String.fromCharCodes([for (final c in code.codeUnits) 0x1F1E6 + c - 0x41]);
}

String countryName(String code) {
  for (final (c, de, en) in kOnlineCountries) {
    if (c == code) return tx(de, en);
  }
  return code;
}

Opening? openingById(String id) {
  if (id.isEmpty) return null;
  for (final o in openings) {
    if (o.id == id) return o;
  }
  return null;
}

PieceType? _avatarPiece(String a) => switch (a) {
  'king' => PieceType.king,
  'queen' => PieceType.queen,
  'rook' => PieceType.rook,
  'bishop' => PieceType.bishop,
  'knight' => PieceType.knight,
  'pawn' => PieceType.pawn,
  _ => null,
};

/// Rundes Bild eines Online-Spielers: Figur oder Anfangsbuchstabe auf seiner Farbe.
class OnlineAvatar extends StatelessWidget {
  const OnlineAvatar({super.key, required this.profile, this.size = 32});
  final OnlineProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) => avatarCircle(
    name: profile.name,
    avatar: profile.avatar,
    colorIndex: profile.avatarColor,
    size: size,
  );
}

Widget avatarCircle({
  required String name,
  required String avatar,
  required int? colorIndex,
  required double size,
}) {
  final color = Color(kAvatarColors[(colorIndex ?? 0) % kAvatarColors.length]);
  final piece = _avatarPiece(avatar);
  final light = color.computeLuminance() > 0.4;
  return Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.05),
    decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.goldGradient),
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [Color.lerp(color, Colors.white, 0.25)!, color],
        ),
      ),
      alignment: Alignment.center,
      child: piece != null
          ? PieceView(Piece(piece, light ? PieceColor.black : PieceColor.white), size: size * 0.72)
          : Text(
              name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              style: AppText.display(
                size * 0.46,
                weight: 700,
                color: light ? const Color(0xFF101114) : const Color(0xFFF5F0E6),
              ),
            ),
    ),
  );
}

/// Eigenes Online-Profil bearbeiten.
class EditOnlineProfilePage extends StatefulWidget {
  const EditOnlineProfilePage({super.key, required this.me});
  final OnlineProfile me;

  @override
  State<EditOnlineProfilePage> createState() => _EditOnlineProfilePageState();
}

class _EditOnlineProfilePageState extends State<EditOnlineProfilePage> {
  late final _name = TextEditingController(text: widget.me.name);
  late final _bio = TextEditingController(text: widget.me.bio);
  late String _avatar = widget.me.avatar;
  late int _color = widget.me.avatarColor ?? 0;
  late String _country = widget.me.country ?? '';
  late String _opening = widget.me.favoriteOpening;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tx('Bitte einen Namen eingeben.', 'Please enter a name.'))),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await OnlineService.instance.updateProfile(
        name: _name.text,
        bio: filterChat(_bio.text.trim()),
        avatar: _avatar,
        avatarColor: _color,
        country: _country,
        favoriteOpening: _opening,
      );
      // Ein Name für die ganze App: auch lokal übernehmen.
      await AppData.instance.updateProfile(name: _name.text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.me.copyWith(name: _name.text, avatar: _avatar, avatarColor: _color);
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Profil bearbeiten', 'Edit profile')), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Center(child: OnlineAvatar(key: const Key('oprof_preview'), profile: preview, size: 84)),
          const SizedBox(height: 18),
          TextField(
            key: const Key('oprof_name'),
            controller: _name,
            maxLength: 24,
            decoration: InputDecoration(labelText: tx('Online-Name', 'Online name')),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 6),
          TextField(
            key: const Key('oprof_bio'),
            controller: _bio,
            maxLength: OnlineProfile.bioMax,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(
              labelText: tx('Über mich', 'About me'),
              hintText: tx('z. B. Spiele gern Blitz und die Italienische Partie.',
                  'e.g. I like blitz and the Italian Game.'),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Symbol', 'Symbol')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final a in OnlineProfile.avatars)
                _pick(
                  key: Key('oprof_avatar_${a.isEmpty ? 'letter' : a}'),
                  selected: a == _avatar,
                  onTap: () => setState(() => _avatar = a),
                  child: avatarCircle(name: _name.text, avatar: a, colorIndex: _color, size: 44),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Farbe', 'Colour')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < kAvatarColors.length; i++)
                _pick(
                  key: Key('oprof_color_$i'),
                  selected: i == _color,
                  onTap: () => setState(() => _color = i),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Color(kAvatarColors[i])),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Land', 'Country')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                key: const Key('oprof_country_none'),
                label: Text(tx('Keine Angabe', 'Not set')),
                selected: _country.isEmpty,
                onSelected: (_) => setState(() => _country = ''),
              ),
              for (final (c, _, _) in kOnlineCountries)
                ChoiceChip(
                  key: Key('oprof_country_$c'),
                  label: Text('${countryFlag(c)} ${countryName(c)}'),
                  selected: _country == c,
                  onSelected: (_) => setState(() => _country = c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Lieblingseröffnung', 'Favourite opening')),
          const SizedBox(height: 10),
          LuxuryCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: DropdownButton<String>(
              key: const Key('oprof_opening'),
              value: openingById(_opening) == null ? '' : _opening,
              isExpanded: true,
              underline: const SizedBox.shrink(),
              dropdownColor: AppColors.surfaceHigh,
              items: [
                DropdownMenuItem(value: '', child: Text(tx('Keine', 'None'))),
                for (final o in openings)
                  DropdownMenuItem(
                    value: o.id,
                    child: Text('${o.name} (${o.eco})', maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _opening = v ?? ''),
            ),
          ),
          const SizedBox(height: 22),
          GoldButton(
            key: const Key('oprof_save'),
            label: _saving ? tx('Speichere …', 'Saving …') : tx('Speichern', 'Save'),
            icon: Icons.check,
            onPressed: _saving ? () {} : _save,
          ),
        ],
      ),
    );
  }

  Widget _pick({required Key key, required bool selected, required VoidCallback onTap, required Widget child}) =>
      InkWell(
        key: key,
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: selected ? AppColors.gold : Colors.transparent, width: 2.5),
          ),
          child: child,
        ),
      );
}
