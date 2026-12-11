import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../storage/models.dart';

/// Runder Avatar mit Initiale und Goldring.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.profile, this.size = 40});

  final PlayerProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(
      kAvatarColors[profile.avatarColor % kAvatarColors.length],
    );
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.goldGradient,
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: [Color.lerp(color, Colors.white, 0.25)!, color],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          profile.initial,
          style: AppText.display(
            size * 0.46,
            weight: 700,
            color: color.computeLuminance() > 0.4
                ? const Color(0xFF101114)
                : const Color(0xFFF5F0E6),
          ),
        ),
      ),
    );
  }
}
