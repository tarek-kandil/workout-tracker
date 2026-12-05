import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A frosted-glass / elevated stone card container.
///
/// Uses ClipRRect (not ClipPath) so BackdropFilter sits inside a Positioned.fill
/// inside the Stack — this avoids the !semantics.parentDataDirty assertion that
/// fires when BackdropFilter children use SizedBox.expand() inside ClipPath
/// inside a SliverList.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Color? tintColor;
  final double blurSigma;
  final bool enableBlur;
  final EdgeInsets padding;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 28.0,
    this.tintColor,
    this.blurSigma = 18.0,
    this.enableBlur = true,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final effectiveTint = tintColor ?? c.cardFill;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: c.cardShadow,
              blurRadius: c.isDark ? 18 : 16,
              spreadRadius: -2,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              if (enableBlur && c.isDark)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: blurSigma,
                      sigmaY: blurSigma,
                    ),
                    child: const SizedBox.shrink(),
                  ),
                ),
              Positioned.fill(child: ColoredBox(color: effectiveTint)),
              _RimLight(
                borderRadius: borderRadius,
                child: Padding(padding: padding, child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RimLight extends StatelessWidget {
  final double borderRadius;
  final Widget child;

  const _RimLight({required this.borderRadius, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (!c.isDark) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: c.cardBorder, width: 1.0),
        ),
        child: child,
      );
    }

    final rimColor = c.accentSecondary.withValues(alpha: 0.16);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            rimColor,
            c.cardBorder,
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(0.9),
        child: child,
      ),
    );
  }
}
