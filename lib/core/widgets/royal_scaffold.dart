import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Maximale Inhaltsbreite, damit die App auf großen Bildschirmen kompakt bleibt.
const double kMaxContentWidth = 720;

/// Hintergrund mit sanftem Goldschimmer und zentrierter, begrenzter Inhaltsbreite.
class RoyalScaffold extends StatelessWidget {
  const RoyalScaffold({super.key, required this.child, this.appBar});

  final Widget child;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -1.1),
            radius: 1.3,
            colors: [Color(0xFF221E17), AppColors.background],
            stops: [0, 0.65],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
