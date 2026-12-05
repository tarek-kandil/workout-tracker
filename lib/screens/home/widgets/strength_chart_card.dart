import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../providers/home_providers.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/liquid_glass_container.dart';

class StrengthChartCard extends ConsumerWidget {
  const StrengthChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(chartExerciseProvider);

    return exerciseAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (exercise) {
        if (exercise == null) return const SizedBox.shrink();
        return _ChartContent(
            exerciseId: exercise.id, exerciseName: exercise.name);
      },
    );
  }
}

class _ChartContent extends ConsumerWidget {
  final int exerciseId;
  final String exerciseName;
  const _ChartContent(
      {required this.exerciseId, required this.exerciseName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final historyAsync = ref.watch(strengthHistoryProvider(exerciseId));

    // No blur — fl_chart repaints on touch, compositing a BackdropFilter under
    // an animating canvas causes dropped frames.
    return LiquidGlassContainer(
      borderRadius: 28,
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, color: c.inkSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$exerciseName Progress',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          historyAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (history) {
              if (history.length < 2) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Log at least 2 sessions to see your progress chart.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: c.inkMuted),
                  ),
                );
              }

              final spots = history
                  .asMap()
                  .entries
                  .map((e) =>
                      FlSpot(e.key.toDouble(), e.value.maxWeightKg))
                  .toList();

              final minY = history
                      .map((h) => h.maxWeightKg)
                      .reduce((a, b) => a < b ? a : b) -
                  5;
              final maxY = history
                      .map((h) => h.maxWeightKg)
                      .reduce((a, b) => a > b ? a : b) +
                  5;

              final gained =
                  history.last.maxWeightKg - history.first.maxWeightKg;
              final gainedLabel = gained >= 0
                  ? '+${gained.toStringAsFixed(1)} kg'
                  : '${gained.toStringAsFixed(1)} kg';
              final trendColor = gained >= 0 ? c.successFg : c.warningFg;

              return Column(
                children: [
                  SizedBox(
                    height: 160,
                    child: LineChart(
                      LineChartData(
                        minY: minY,
                        maxY: maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: c.divider,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) => Text(
                                '${value.toInt()}',
                                style: TextStyle(
                                    fontSize: 10, color: c.inkMuted),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: (history.length / 4)
                                  .ceilToDouble()
                                  .clamp(1, double.infinity),
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= history.length) {
                                  return const SizedBox.shrink();
                                }
                                return Text(
                                  DateFormat('MMM d')
                                      .format(history[idx].date),
                                  style: TextStyle(
                                      fontSize: 9, color: c.inkMuted),
                                );
                              },
                            ),
                          ),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: c.accent,
                            barWidth: 2.5,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter:
                                  (spot, percent, bar, index) =>
                                      FlDotCirclePainter(
                                radius: 3,
                                color: c.accent,
                                strokeWidth: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        gained >= 0
                            ? Icons.trending_up
                            : Icons.trending_down,
                        size: 16,
                        color: trendColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$gainedLabel since first session',
                        style: TextStyle(
                          fontSize: 12,
                          color: trendColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
