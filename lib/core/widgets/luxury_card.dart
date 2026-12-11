import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Karte mit feinem Goldrand-Verlauf und sanfter Hover-/Tipp-Animation.
class LuxuryCard extends StatefulWidget {
  const LuxuryCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.background,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Gradient? background;

  @override
  State<LuxuryCard> createState() => _LuxuryCardState();
}

class _LuxuryCardState extends State<LuxuryCard> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = _hover && widget.onTap != null;
    final scale = _pressed ? 0.98 : (active ? 1.015 : 1.0);

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(1), // Breite des Goldrands
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: AppColors.goldBorder(strength: active ? 1.6 : 1),
              boxShadow: [
                BoxShadow(
                  color: active
                      ? AppColors.gold.withValues(alpha: 0.16)
                      : Colors.black.withValues(alpha: 0.35),
                  blurRadius: active ? 24 : 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              padding: widget.padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius - 1),
                gradient: widget.background ??
                    const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.surfaceHigh, AppColors.surfaceLow],
                    ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
