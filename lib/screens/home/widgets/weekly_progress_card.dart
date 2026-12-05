// lib/screens/home/widgets/weekly_progress_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/weekly_progress_data.dart';
import '../../../providers/home_providers.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/rir_conversion.dart';
import '../../../widgets/liquid_glass_container.dart';

String _formatTonnageStatic(double kg) => kg.toStringAsFixed(0);

class WeeklyProgressCard extends ConsumerWidget {
  const WeeklyProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weeklyProgressProvider);

    return async.when(
      loading: () => _skeleton(),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) => _card(context, data),
    );
  }

  Widget _skeleton() => const LiquidGlassContainer(
        borderRadius: 18,
        blurSigma: 10,
        padding: EdgeInsets.all(14),
        child: SizedBox(height: 160),
      );

  Widget _card(BuildContext context, WeeklyProgressData data) {
    final c = context.colors;
    return LiquidGlassContainer(
      borderRadius: 18,
      blurSigma: 10,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(c, 'WEEKLY PROGRESS'),
          const SizedBox(height: 10),
          _volumeHero(c, data),
          const SizedBox(height: 12),
          _sparkline(c, data.sparkline),
          const SizedBox(height: 14),
          _statsStrip(c, data),
          const _Divider(),
          const SizedBox(height: 12),
          _sectionLabel(c, 'MUSCLE BALANCE'),
          const SizedBox(height: 10),
          _muscleBalance(c, data),
        ],
      ),
    );
  }

  Widget _sectionLabel(AppSemanticColors c, String text) => Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: c.inkMuted,
        ),
      );

  Widget _volumeHero(AppSemanticColors c, WeeklyProgressData data) {
    final delta = data.tonnageDeltaPct;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _formatTonnage(data.tonnageKg),
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    height: 1,
                    color: c.inkPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'kg',
                  style: TextStyle(
                    fontSize: 14,
                    color: c.inkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'vs ${_formatTonnage(data.lastWeekTonnageKg)} kg last week',
              style: TextStyle(
                fontSize: 10,
                color: c.inkSubtle,
              ),
            ),
          ],
        ),
        const Spacer(),
        if (delta != null) _trendPill(c, delta),
      ],
    );
  }

  Widget _trendPill(AppSemanticColors c, double pct) {
    final isUp = pct >= 0;
    final fg = isUp ? c.successFg : c.dangerFg;
    final bg = isUp ? c.successBg : c.dangerBg;
    final border = isUp ? c.successBorder : c.dangerBorder;
    final label = '${isUp ? '↑' : '↓'} ${pct.abs().toStringAsFixed(1)}%';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  String _formatTonnage(double kg) => _formatTonnageStatic(kg);

  Widget _sparkline(AppSemanticColors c, List<double> weeks) {
    final maxVal = weeks.fold(0.0, (a, b) => a > b ? a : b);
    return SizedBox(
      height: 32,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(weeks.length, (i) {
          final isCurrent = i == weeks.length - 1;
          final frac = maxVal > 0 ? weeks[i] / maxVal : 0.0;
          final alpha = isCurrent
              ? 1.0
              : (0.20 + (i / (weeks.length - 2)) * 0.20).clamp(0.20, 0.40);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: FractionallySizedBox(
                heightFactor: frac.clamp(0.05, 1.0),
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: alpha),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(3)),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _statsStrip(AppSemanticColors c, WeeklyProgressData data) {
    final tiles = <Widget>[
      _StripTile(
        value: '${data.sessionCount}',
        label: 'Sessions',
        delta: 'of ${data.plannedSessions} planned',
        deltaColor: c.inkSubtle,
      ),
    ];

    if (data.avgRir != null) {
      final rirDelta = data.lastWeekAvgRir != null
          ? data.avgRir! - data.lastWeekAvgRir!
          : null;
      tiles.add(_StripTile(
        value: fmtRir(data.avgRir!),
        label: 'Avg RIR',
        delta: rirDelta == null
            ? null
            : '${rirDelta >= 0 ? '↑' : '↓'} from ${fmtRir(data.lastWeekAvgRir!)}',
        // Lower RIR means harder, so a drop vs last week is the "harder" signal
        // (inverted from the old RPE-based coloring, where a rise meant harder).
        deltaColor: rirDelta == null
            ? null
            : rirDelta < 0
                ? c.warningFg
                : c.successFg,
      ));
    }

    final setsDelta = data.totalSets - data.lastWeekTotalSets;
    tiles.add(_StripTile(
      value: '${data.totalSets}',
      label: 'Total Sets',
      delta: setsDelta == 0
          ? null
          : '${setsDelta > 0 ? '↑' : '↓'} ${setsDelta.abs()} sets',
      deltaColor: setsDelta >= 0 ? c.successFg : c.dangerFg,
    ));

    return Row(
      children: tiles
          .expand((t) => [Expanded(child: t), const SizedBox(width: 6)])
          .toList()
        ..removeLast(),
    );
  }

  Widget _muscleBalance(AppSemanticColors c, WeeklyProgressData data) {
    final max = data.maxGroupTonnage;
    return Column(
      children: [
        _MuscleBar(
          label: 'Push',
          tonnageKg: data.pushTonnageKg,
          sets: data.pushSets,
          color: c.accent,
          textColor: c.accentInk,
          fraction: max > 0 ? data.pushTonnageKg / max : 0,
        ),
        const SizedBox(height: 7),
        _MuscleBar(
          label: 'Pull',
          tonnageKg: data.pullTonnageKg,
          sets: data.pullSets,
          color: c.infoFg,
          textColor: c.infoFg,
          fraction: max > 0 ? data.pullTonnageKg / max : 0,
        ),
        const SizedBox(height: 7),
        _MuscleBar(
          label: 'Legs',
          tonnageKg: data.legsTonnageKg,
          sets: data.legsSets,
          color: c.successFg,
          textColor: c.successFg,
          fraction: max > 0 ? data.legsTonnageKg / max : 0,
        ),
      ],
    );
  }
}

class _StripTile extends StatelessWidget {
  final String value;
  final String label;
  final String? delta;
  final Color? deltaColor;

  const _StripTile({
    required this.value,
    required this.label,
    this.delta,
    this.deltaColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.subtleFill,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: c.subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1,
                color: c.inkPrimary),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              color: c.inkSubtle,
              letterSpacing: 0.4,
            ),
          ),
          if (delta != null) ...[
            const SizedBox(height: 3),
            Text(
              delta!,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: deltaColor ?? c.inkSubtle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MuscleBar extends StatelessWidget {
  final String label;
  final double tonnageKg;
  final int sets;
  final Color color;
  final Color textColor;
  final double fraction;

  const _MuscleBar({
    required this.label,
    required this.tonnageKg,
    required this.sets,
    required this.color,
    required this.textColor,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.inkMuted,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  ColoredBox(
                    color: c.subtleFillStrong,
                    child: const SizedBox.expand(),
                  ),
                  if (fraction > 0)
                    FractionallySizedBox(
                      widthFactor: fraction.clamp(0.0, 1.0),
                      heightFactor: 1.0,
                      child: ColoredBox(color: color),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Text(
            '${tonnageKg.toStringAsFixed(0)} kg',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 38,
          child: Text(
            '$sets sets',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 9,
              color: c.inkSubtle,
            ),
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 14),
        color: context.colors.divider,
      );
}
