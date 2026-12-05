import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Text with a subtle gradient fill using BlendMode.srcIn.
/// Defaults to semantic primary ink so titles stay crisp on both Light and Dark surfaces.
class VibrantText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final List<Color>? gradientColors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final TextAlign? textAlign;

  const VibrantText(
    this.text, {
    super.key,
    required this.style,
    this.gradientColors,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.inkPrimary;
    final colors = gradientColors ?? [ink, ink.withValues(alpha: 0.85)];
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: begin,
        end: end,
        colors: colors,
      ).createShader(bounds),
      child: Text(
        text,
        style: style.copyWith(color: Colors.white),
        textAlign: textAlign,
      ),
    );
  }
}
