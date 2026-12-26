import 'package:material_ui/material_ui.dart';

/// Bretter, Zuglisten, Uhren und Kurven laufen immer von links nach rechts,
/// auch wenn die Oberfläche (Arabisch, Urdu) von rechts nach links geht.
class LeftToRight extends StatelessWidget {
  const LeftToRight({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Directionality(textDirection: TextDirection.ltr, child: child);
}
