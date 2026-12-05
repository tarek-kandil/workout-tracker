// lib/screens/home/widgets/weekly_pr_card.dart

import '../../../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/home_providers.dart';
import '../../../widgets/liquid_glass_container.dart';

class WeeklyPRCard extends ConsumerWidget {
  const WeeklyPRCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(weeklyPRsProvider);
    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (prs) {
        if (prs.isEmpty) return const SizedBox.shrink();
        return LiquidGlassContainer(
          borderRadius: 18,
          blurSigma: 10,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                decoration: BoxDecoration(
                  color: c.warningFg.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: c.warningFg.withValues(alpha: 0.30)),
                ),
                child: Text(
                  '🏆 ${prs.length} PR${prs.length == 1 ? '' : 's'} this week',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: c.warningFg,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // PR rows
              ...prs.asMap().entries.map((entry) {
                final i = entry.key;
                final pr = entry.value;
                return Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.warningFg,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            pr.exerciseName,
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '${pr.weightKg.truncateToDouble() == pr.weightKg ? pr.weightKg.toInt() : pr.weightKg} kg × ${pr.reps}',
                          style: TextStyle(
                            fontSize: 12,
                            color: c.inkMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.warningFg
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'PR',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: c.warningFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (i < prs.length - 1)
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(vertical: 7),
                        color: c.subtleFill,
                      ),
                  ],
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
