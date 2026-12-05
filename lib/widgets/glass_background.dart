import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Subtle ambient radial glow centred in the upper portion of the screen —
/// adapts intensity to the active surface theme (Obsidian Glass vs Warm Stone).
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IgnorePointer(
      child: CustomPaint(
        painter: _GlowPainter(c.accent, c.glowAlpha),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  final Color primary;
  final double alpha;
  const _GlowPainter(this.primary, this.alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.28),
      width: size.width * 1.4,
      height: size.height * 0.55,
    );
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          primary.withValues(alpha: alpha),
          primary.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);
    canvas.drawOval(rect, paint);
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.primary != primary || old.alpha != alpha;
}
