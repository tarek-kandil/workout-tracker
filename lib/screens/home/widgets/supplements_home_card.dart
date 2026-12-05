import '../../../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../database/app_database.dart';
import '../../../providers/daily_tasks_providers.dart';
import '../../../providers/database_provider.dart';
import '../../../services/notification_service.dart';
import '../../../widgets/celebration_overlay.dart';
import '../../../widgets/glass_route.dart';
import '../../../widgets/liquid_glass_container.dart';
import '../../tasks/daily_tasks_screen.dart';

class SupplementsHomeCard extends ConsumerWidget {
  final List<DailyTask> tasks;
  const SupplementsHomeCard({super.key, required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final completions = ref.watch(todayCompletionsProvider).valueOrNull ?? {};
    final takenCount = tasks.where((t) => completions.contains(t.id)).length;
    final total = tasks.length;
    final allDone = total > 0 && takenCount == total;
    final progress = total == 0 ? 0.0 : takenCount / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Prominent Section Header ─────────────────────────────────────────
        Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: c.subtleFillStrong,
              ),
            ),
          ),
          child: Row(
            children: [
              const Text('💊', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 7),
              const Text(
                'SUPPLEMENTS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.9,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  glassRoute(const DailyTasksScreen()),
                ),
                child: Text(
                  'Manage',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.accentInk,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Stack Card ───────────────────────────────────────────────────────
        LiquidGlassContainer(
          borderRadius: 20,
          blurSigma: 10,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.successFg.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: c.successFg.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '$takenCount / $total taken',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: c.successFg,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!allDone)
                    GestureDetector(
                      onTap: () async {
                        final dao = ref.read(databaseProvider).dailyTasksDao;
                        for (final t in tasks) {
                          if (!completions.contains(t.id)) {
                            await dao.setCompletion(t.id, true);
                          }
                        }
                        if (context.mounted) showTaskDoneFlash(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              c.accentInk.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color:
                                c.accentInk.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          '✓ Take All',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: c.accentInk,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: c.subtleFillStrong,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(c.successFg),
                ),
              ),
              const SizedBox(height: 10),

              // Max 4 visible rows; scrollable beyond 4
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 244),
                child: SingleChildScrollView(
                  physics: tasks.length > 4
                      ? const BouncingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      for (int i = 0; i < tasks.length; i++) ...[
                        if (i > 0) const SizedBox(height: 7),
                        _SupplementRow(
                          task: tasks[i],
                          isDone: completions.contains(tasks[i].id),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SupplementRow extends ConsumerWidget {
  final DailyTask task;
  final bool isDone;

  const _SupplementRow({required this.task, required this.isDone});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final stats = ref.watch(taskConsistencyStatsProvider(task.id)).valueOrNull;
    final subtitleParts = <String>[];
    if (task.dose != null && task.dose!.trim().isNotEmpty) {
      subtitleParts.add(task.dose!.trim());
    }
    if (stats != null) {
      subtitleParts.add('${stats.last7Count}/7 this week');
    } else if (task.reminderHour != null && task.reminderMinute != null) {
      subtitleParts.add(
        NotificationService.formatReminderSchedule(
          task.reminderDays,
          task.reminderHour!,
          task.reminderMinute!,
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final dao = ref.read(databaseProvider).dailyTasksDao;
        final next = !isDone;
        await dao.setCompletion(task.id, next);
        if (next && context.mounted) {
          showTaskDoneFlash(context);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isDone
              ? c.successFg.withValues(alpha: 0.08)
              : c.subtleFill,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isDone
                ? c.successFg.withValues(alpha: 0.28)
                : c.subtleFill,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? c.successFg : Colors.transparent,
                border: Border.all(
                  color: isDone
                      ? c.successFg
                      : c.inkSubtle,
                  width: 2,
                ),
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDone
                          ? c.inkMuted
                          : Colors.white,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      decorationColor: c.inkSubtle,
                    ),
                  ),
                  if (subtitleParts.isNotEmpty)
                    Text(
                      subtitleParts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: c.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (task.timing != null && task.timing!.trim().isNotEmpty) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: c.subtleFill,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  task.timing!.trim(),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: c.inkSecondary,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showSupplementConsistencySheet(context, task),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.subtleFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  size: 16,
                  color: c.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showSupplementConsistencySheet(BuildContext context, DailyTask task) {
    final c = context.colors;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.modalBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => _SupplementConsistencySheet(task: task),
  );
}

class _SupplementConsistencySheet extends ConsumerWidget {
  final DailyTask task;
  const _SupplementConsistencySheet({required this.task});

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final statsAsync = ref.watch(taskConsistencyStatsProvider(task.id));
    final stats = statsAsync.valueOrNull;

    final streak = stats?.streak ?? 0;
    final last7 = stats?.last7Count ?? 0;
    final last30 = stats?.last30Count ?? 0;
    final pct30 = ((last30 / 30.0) * 100).round().clamp(0, 100);
    final thisWeek = stats?.thisWeekDone ?? List.filled(7, false);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));

    final metaParts = <String>[
      if (task.dose != null && task.dose!.trim().isNotEmpty) task.dose!.trim(),
      if (task.timing != null && task.timing!.trim().isNotEmpty)
        task.timing!.trim(),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: c.inkSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💊 ${task.name}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (metaParts.isNotEmpty)
                      Text(
                        metaParts.join(' · '),
                        style: TextStyle(
                          fontSize: 12,
                          color: c.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    glassRoute(const DailyTasksScreen()),
                  );
                },
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── 3 Stat Tiles ─────────────────────────────────────────────────
          Row(
            children: [
              _StatTile(
                label: 'STREAK',
                value: '$streak day${streak == 1 ? '' : 's'}',
                color: c.successFg,
              ),
              const SizedBox(width: 8),
              _StatTile(
                label: 'LAST 7D',
                value: '$last7 / 7',
                color: c.accentInk,
              ),
              const SizedBox(width: 8),
              _StatTile(
                label: '30-DAY',
                value: '$pct30%',
                color: c.warningFg,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Interactive THIS WEEK Pills (tap to check missed days) ───────
          Row(
            children: [
              Text(
                'THIS WEEK',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: c.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                'Tap any day to edit',
                style: TextStyle(
                  fontSize: 10.5,
                  color: c.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Builder(builder: (context) {
                    final dayDate = monday.add(Duration(days: i));
                    final isFuture = dayDate.isAfter(today);
                    final isToday = dayDate == today;
                    final hit = thisWeek[i];

                    return GestureDetector(
                      onTap: isFuture
                          ? null
                          : () async {
                              await ref
                                  .read(databaseProvider)
                                  .dailyTasksDao
                                  .setCompletionForDate(
                                    task.id,
                                    dayDate,
                                    !hit,
                                  );
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: hit
                              ? c.successFg.withValues(alpha: 0.18)
                              : c.subtleFill,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isToday
                                ? c.accentInk
                                : hit
                                    ? c.successFg
                                        .withValues(alpha: 0.45)
                                    : c.subtleFillStrong,
                            width: isToday ? 1.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _dayLetters[i],
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: isFuture
                                    ? c.inkSubtle
                                    : hit
                                        ? c.successFg
                                        : c.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              hit ? '✓' : '·',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: isFuture
                                    ? c.subtleFillStrong
                                    : hit
                                        ? c.successFg
                                        : c.inkSubtle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // ── Style B Ultra-Minimal 30-Day Adherence Bar ───────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.subtleFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.subtleFill),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '30-Day Adherence',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '$last30 / 30 days',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: c.successFg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (last30 / 30.0).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: c.subtleFillStrong,
                    valueColor: AlwaysStoppedAnimation<Color>(
                        c.successFg),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: c.subtleFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.subtleFillStrong),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
                color: c.inkMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
