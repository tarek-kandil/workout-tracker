import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'liquid_glass_container.dart';

/// Opinionated glass/stone card surface. Wraps [LiquidGlassContainer] with
/// semantic surface tokens from [AppSemanticColors].
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final Color? tintColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTint = tintColor ?? context.colors.cardFill;
    return LiquidGlassContainer(
      borderRadius: borderRadius,
      tintColor: effectiveTint,
      blurSigma: 12,
      padding: padding,
      child: child,
    );
  }
}
