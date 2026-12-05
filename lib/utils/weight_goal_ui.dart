import 'package:flutter/material.dart';
import 'weight_goal_calculations.dart';

/// Shared color/icon/label mapping for [WeightGoalVerdict] so the Weight Hub,
/// the post-weigh-in status card, and the home tile all agree on status
/// treatment. Every status pairs a color with a distinct icon + label so
/// meaning never depends on color alone (accessibility).
class WeightGoalStatusStyle {
  final Color color;
  final IconData icon;
  final String label;

  const WeightGoalStatusStyle({
    required this.color,
    required this.icon,
    required this.label,
  });

  static WeightGoalStatusStyle of(
    WeightGoalVerdict verdict, {
    bool isDark = true,
  }) {
    final good = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final ahead = isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
    final amber = isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    final orange = isDark ? const Color(0xFFFB923C) : const Color(0xFFEA580C);
    final red = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
    final neutral = isDark ? const Color(0xFF94A3B8) : const Color(0xFF71717A);

    switch (verdict) {
      case WeightGoalVerdict.noPlan:
        return WeightGoalStatusStyle(
          color: neutral,
          icon: Icons.flag_outlined,
          label: 'No goal set',
        );
      case WeightGoalVerdict.buildingTrend:
        return WeightGoalStatusStyle(
          color: neutral,
          icon: Icons.hourglass_top_rounded,
          label: 'Building trend',
        );
      case WeightGoalVerdict.onTrack:
        return WeightGoalStatusStyle(
          color: good,
          icon: Icons.check_circle_rounded,
          label: 'On track',
        );
      case WeightGoalVerdict.ahead:
        return WeightGoalStatusStyle(
          color: ahead,
          icon: Icons.trending_up_rounded,
          label: 'Ahead of pace',
        );
      case WeightGoalVerdict.behind:
        return WeightGoalStatusStyle(
          color: amber,
          icon: Icons.trending_down_rounded,
          label: 'Behind pace',
        );
      case WeightGoalVerdict.tooFast:
        return WeightGoalStatusStyle(
          color: orange,
          icon: Icons.speed_rounded,
          label: 'Too fast',
        );
      case WeightGoalVerdict.unsafe:
        return WeightGoalStatusStyle(
          color: red,
          icon: Icons.error_rounded,
          label: 'Unsafe pace',
        );
      case WeightGoalVerdict.plateau:
        return WeightGoalStatusStyle(
          color: amber,
          icon: Icons.trending_flat_rounded,
          label: 'Plateau',
        );
      case WeightGoalVerdict.maintenanceOnTrack:
        return WeightGoalStatusStyle(
          color: good,
          icon: Icons.check_circle_rounded,
          label: 'Stable',
        );
      case WeightGoalVerdict.goalReached:
        return WeightGoalStatusStyle(
          color: ahead,
          icon: Icons.emoji_events_rounded,
          label: 'Goal reached',
        );
    }
  }
}
