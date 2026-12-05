import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/home_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/liquid_glass_container.dart';

class ProgressiveOverloadDetailScreen extends ConsumerStatefulWidget {
  final OverloadBucket? initialFilter;
  const ProgressiveOverloadDetailScreen({super.key, this.initialFilter});

  @override
  ConsumerState<ProgressiveOverloadDetailScreen> createState() =>
      _ProgressiveOverloadDetailScreenState();
}

class _ProgressiveOverloadDetailScreenState
    extends ConsumerState<ProgressiveOverloadDetailScreen> {
  late OverloadBucket? _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(progressiveOverloadProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progressive Overload'),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackground()),
          async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (summary) => _buildContent(context, summary),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, ProgressiveOverloadSummary summary) {
    final c = context.colors;
    final baselineFg = c.readableTint(const Color(0xFFA78BFA));
    final items = _filter == null
        ? summary.items
        : summary.items.where((i) => i.bucket == _filter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
      children: [
        // ── Summary Header Card ──────────────────────────────────────────
        LiquidGlassContainer(
          borderRadius: 18,
          blurSigma: 10,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'LAST 7 DAYS SUMMARY',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: c.inkMuted,
                      ),
                    ),
                  ),
                  if (summary.vsWeek1Pct != null)
                    _VsWeek1Badge(pct: summary.vsWeek1Pct!)
                  else if (summary.firstTimeCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA78BFA)
                            .withValues(alpha: c.isDark ? 0.16 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: baselineFg.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        'Baseline Week',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: baselineFg,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (summary.totalCompared > 0)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${summary.overloadRatePct}%',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        '${summary.progressedCount} of ${summary.totalCompared} compared exercises progressed',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.firstTimeCount > 0
                          ? '${summary.firstTimeCount} baseline exercise${summary.firstTimeCount == 1 ? '' : 's'} logged'
                          : 'No workouts logged this week',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.firstTimeCount > 0
                          ? 'Week 1 establishes your reference base — progressive overload starts in Week 2'
                          : 'Complete a session to track weight & rep overload',
                      style: TextStyle(
                        fontSize: 12,
                        color: c.inkMuted,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 14),
              // ── Filter Chips ───────────────────────────────────────────
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterChip(
                    label: 'All (${summary.items.length})',
                    color: c.inkPrimary,
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  _FilterChip(
                    label: '↑ Weight Up (${summary.weightUpCount})',
                    color: c.successFg,
                    selected: _filter == OverloadBucket.weightUp,
                    onTap: () =>
                        setState(() => _filter = OverloadBucket.weightUp),
                  ),
                  _FilterChip(
                    label: '↑ Reps/Time Up (${summary.repsOrTimeUpCount})',
                    color: c.accentInk,
                    selected: _filter == OverloadBucket.repsOrTimeUp,
                    onTap: () =>
                        setState(() => _filter = OverloadBucket.repsOrTimeUp),
                  ),
                  _FilterChip(
                    label: '= Held (${summary.heldCount})',
                    color: c.inkSecondary,
                    selected: _filter == OverloadBucket.held,
                    onTap: () => setState(() => _filter = OverloadBucket.held),
                  ),
                  _FilterChip(
                    label: '↓ Dropped (${summary.droppedCount})',
                    color: c.warningFg,
                    selected: _filter == OverloadBucket.dropped,
                    onTap: () =>
                        setState(() => _filter = OverloadBucket.dropped),
                  ),
                  if (summary.firstTimeCount > 0)
                    _FilterChip(
                      label: 'Baseline (${summary.firstTimeCount})',
                      color: baselineFg,
                      selected: _filter == OverloadBucket.firstTime,
                      onTap: () =>
                          setState(() => _filter = OverloadBucket.firstTime),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'No exercises in this category this week.',
                style: TextStyle(
                  fontSize: 13,
                  color: c.inkMuted,
                ),
              ),
            ),
          )
        else
          for (final item in items) ...[
            _ExerciseOverloadTile(item: item),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: c.isDark ? 0.22 : 0.14)
              : c.subtleFill,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? color.withValues(alpha: c.isDark ? 0.65 : 0.45)
                : c.subtleBorder,
            width: selected ? 1.4 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? color : c.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _ExerciseOverloadTile extends StatelessWidget {
  final ExerciseOverloadItem item;
  const _ExerciseOverloadTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final baselineFg = c.readableTint(const Color(0xFFA78BFA));
    final (Color accent, Color bgTint, Color borderTint, String tag) =
        switch (item.bucket) {
      OverloadBucket.weightUp => (
          c.successFg,
          c.successBg,
          c.successBorder,
          '↑ WEIGHT'
        ),
      OverloadBucket.repsOrTimeUp => (
          c.accentInk,
          c.accentBg,
          c.accentBorder,
          item.exercise.isTimed ? '↑ TIME' : '↑ REPS'
        ),
      OverloadBucket.held => (
          c.inkSecondary,
          c.subtleFillStrong,
          c.subtleBorder,
          'HOLD'
        ),
      OverloadBucket.dropped => (
          c.warningFg,
          c.warningBg,
          c.warningBorder,
          '↓ DROPPED'
        ),
      OverloadBucket.firstTime => (
          baselineFg,
          const Color(0xFFA78BFA).withValues(alpha: c.isDark ? 0.16 : 0.12),
          baselineFg.withValues(alpha: 0.35),
          'BASE'
        ),
    };

    return LiquidGlassContainer(
      borderRadius: 16,
      blurSigma: 8,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.exercise.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: c.inkPrimary,
                  ),
                ),
              ),
              // Option 3 style status badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
                decoration: BoxDecoration(
                  color: bgTint,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderTint),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: accent,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.deltaLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: c.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _SetComparisonBox(
                label: item.bucket == OverloadBucket.firstTime
                    ? 'WEEK 1 BASE'
                    : 'THIS ROTATION',
                value: item.currentSummary,
                accentColor: accent,
                highlight: true,
              ),
              const SizedBox(width: 8),
              if (item.previousSummary != null)
                _SetComparisonBox(
                  label: 'PREVIOUS ROTATION',
                  value: item.previousSummary!,
                  accentColor: c.inkMuted,
                  highlight: false,
                ),
              const Spacer(),
              if (item.vsWeek1Pct != null)
                _VsWeek1Badge(pct: item.vsWeek1Pct!),
            ],
          ),
        ],
      ),
    );
  }
}

class _SetComparisonBox extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;
  final bool highlight;

  const _SetComparisonBox({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? accentColor.withValues(alpha: 0.12) : c.subtleFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight
              ? accentColor.withValues(alpha: 0.35)
              : c.subtleBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: c.inkMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: highlight ? c.inkPrimary : c.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _VsWeek1Badge extends StatelessWidget {
  final double pct;
  const _VsWeek1Badge({required this.pct});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isUp = pct >= 0;
    final fg = isUp ? c.successFg : c.warningFg;
    final bg = isUp ? c.successBg : c.warningBg;
    final border = isUp ? c.successBorder : c.warningBorder;
    final sign = isUp ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Text(
        '$sign${pct.toStringAsFixed(1)}% vs W1',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
