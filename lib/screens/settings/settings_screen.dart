import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../database/app_database.dart';
import '../../providers/database_provider.dart';
import '../../providers/next_workout_provider.dart';
import '../../providers/program_providers.dart';
import '../../providers/session_providers.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/profile_calculations.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/glass_route.dart';
import '../../widgets/liquid_glass_container.dart';
import 'exercise_library_screen.dart';
import 'profile_screen.dart';
import 'program_list_screen.dart';
import 'widgets/account_sync_card.dart';
import '../flash/flash_workouts_screen.dart';
import '../tasks/daily_tasks_screen.dart';
import '../history/session_history_screen.dart';
import '../weight/weight_hub_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;

    ProfileCalculations? calc;
    if (profile != null &&
        profile.age != null &&
        profile.heightCm != null &&
        profile.weightKg != null) {
      calc = ProfileCalculations(
        gender: profile.gender,
        age: profile.age!,
        heightCm: profile.heightCm!,
        weightKg: profile.weightKg!,
        targetWeightKg: profile.targetWeightKg ?? profile.weightKg!,
        fitnessGoal: profile.fitnessGoal,
        activityLevel: profile.activityLevel,
        weeklyRateKg: profile.weeklyRateKg ??
            ProfileCalculations.recommendedRate(profile.fitnessGoal),
      );
    }

    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hub'),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackground()),
          ListView(
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, MediaQuery.of(context).padding.bottom + 50),
            children: [
              // ── Profile hero ────────────────────────────────────────────
              _ProfileHeroCard(
                profile: profile,
                calc: calc,
                onTap: () => Navigator.of(context).push(
                  glassRoute(const ProfileScreen()),
                ),
              ),
              const SizedBox(height: 12),
              const AccountSyncCard(),
              const SizedBox(height: 24),

              // ── Training grid ───────────────────────────────────────────
              _SectionLabel(label: 'TRAINING'),
              const SizedBox(height: 8),
              _NavGrid(
                items: [
                  _NavItem(
                    icon: Icons.fitness_center,
                    color: c.accentSecondary,
                    title: 'Programs',
                    subtitle: 'Manage plans',
                    onTap: () => Navigator.of(context).push(
                      glassRoute(const ProgramListScreen()),
                    ),
                  ),
                  _NavItem(
                    icon: Icons.bolt_rounded,
                    color: c.accent,
                    title: 'Flash Workouts',
                    subtitle: 'Quick routines',
                    onTap: () => Navigator.of(context).push(
                      glassRoute(const FlashWorkoutsScreen()),
                    ),
                  ),
                  _NavItem(
                    icon: Icons.medication_outlined,
                    color: const Color(0xFF34C759),
                    title: 'Supplements',
                    subtitle: 'Stack & log',
                    onTap: () => Navigator.of(context).push(
                      glassRoute(const DailyTasksScreen()),
                    ),
                  ),
                  _NavItem(
                    icon: Icons.history,
                    color: const Color(0xFF32ADE6),
                    title: 'History',
                    subtitle: 'Past sessions',
                    onTap: () => Navigator.of(context).push(
                      glassRoute(const SessionHistoryScreen()),
                    ),
                  ),
                  _NavItem(
                    icon: Icons.menu_book,
                    color: const Color(0xFFFF9F0A),
                    title: 'Exercises',
                    subtitle: 'Library',
                    onTap: () => Navigator.of(context).push(
                      glassRoute(const ExerciseLibraryScreen()),
                    ),
                  ),
                  _NavItem(
                    icon: Icons.monitor_weight_outlined,
                    color: const Color(0xFF32ADE6),
                    title: 'Weight',
                    subtitle: 'Goal & log',
                    onTap: () => Navigator.of(context).push(
                      glassRoute(const WeightHubScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Appearance ──────────────────────────────────────────────
              _SectionLabel(label: 'APPEARANCE'),
              const SizedBox(height: 6),
              _AppearanceTile(ref: ref),
              const SizedBox(height: 24),

              // ── Data / danger ───────────────────────────────────────────
              _SectionLabel(label: 'DATA'),
              const SizedBox(height: 8),
              _DangerCard(
                onTap: () => _confirmClearHistory(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearHistory(
      BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Sessions & PRs?'),
        content: const Text(
            'This will permanently delete all logged sessions, sets, and '
            'personal records. Your program setup and exercise library are kept. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All History'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final db = ref.read(databaseProvider);
    await db.setsDao.clearAllSets();
    await db.sessionsDao.clearAllSessions();

    ref.invalidate(nextWodProvider);
    ref.invalidate(activeProgramProvider);
    ref.invalidate(personalRecordsProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout history cleared.')),
      );
    }
  }
}

// ── Profile hero card ─────────────────────────────────────────────────────────

class _ProfileHeroCard extends StatelessWidget {
  final UserProfile? profile;
  final ProfileCalculations? calc;
  final VoidCallback onTap;

  const _ProfileHeroCard({
    required this.profile,
    required this.calc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = profile?.name.isNotEmpty == true ? profile!.name : null;
    final hasStats = calc != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c.accent.withValues(alpha: c.isDark ? 0.22 : 0.14),
              c.accentSecondary.withValues(alpha: c.isDark ? 0.08 : 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.accentBorder),
        ),
        child: Row(children: [
          // Avatar
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accentBg,
              border: Border.all(color: c.accentBorder, width: 2),
            ),
            child: Icon(Icons.person_rounded, size: 28, color: c.accentInk),
          ),
          const SizedBox(width: 14),

          // Name + badges
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name ?? 'Set up your profile',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: name != null ? c.inkPrimary : c.inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                if (hasStats) ...[
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    _HeroBadge(
                      label:
                          'BMI ${calc!.bmi.toStringAsFixed(1)} · ${calc!.bmiCategory}',
                      color: _bmiColor(calc!.bmi),
                    ),
                    _HeroBadge(
                      label: '${calc!.dailyCalories.round()} kcal',
                      color: c.accent,
                    ),
                  ]),
                ] else ...[
                  Text(
                    'Tap to add your details →',
                    style: TextStyle(
                      fontSize: 12,
                      color: c.accentInk,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Icon(Icons.chevron_right_rounded, size: 22, color: c.inkSubtle),
        ]),
      ),
    );
  }

  Color _bmiColor(double bmi) {
    if (bmi < 18.5) return const Color(0xFF32ADE6);
    if (bmi < 25) return const Color(0xFF34C759);
    if (bmi < 30) return const Color(0xFFFF9F0A);
    return const Color(0xFFFF453A);
  }
}

class _HeroBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _HeroBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = c.readableTint(color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: c.isDark ? 0.15 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

// ── Nav grid ──────────────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _NavGrid extends StatelessWidget {
  final List<_NavItem> items;
  const _NavGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget tile(_NavItem item) {
      final iconColor = c.readableTint(item.color);
      return GestureDetector(
        onTap: item.onTap,
        child: LiquidGlassContainer(
          borderRadius: 16,
          blurSigma: 10,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Row + Spacer forces the Column to fill the full tile width
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: c.isDark ? 0.14 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.icon, size: 20, color: iconColor),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 10),
              Text(item.title,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.inkPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(item.subtitle,
                  style: TextStyle(fontSize: 10.5, color: c.inkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      );
    }

    final rows = <List<_NavItem>>[];
    for (var i = 0; i < items.length; i += 2) {
      rows.add(items.sublist(i, i + 2 > items.length ? items.length : i + 2));
    }

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows[i].length == 2
                  ? [
                      Expanded(child: tile(rows[i][0])),
                      const SizedBox(width: 10),
                      Expanded(child: tile(rows[i][1])),
                    ]
                  : [Expanded(child: tile(rows[i][0]))],
            ),
          ),
        ],
      ],
    );
  }
}

// ── Appearance tile ───────────────────────────────────────────────────────────

class _AppearanceTile extends StatelessWidget {
  final WidgetRef ref;
  const _AppearanceTile({required this.ref});

  static String _shortPaletteLabel(String name) {
    return switch (name) {
      'Iron Amber' => 'Amber',
      'Cobalt Cyan' => 'Cobalt',
      'Emerald Volt' => 'Emerald',
      'Royal Violet' => 'Violet',
      _ => name.split(' ').first,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final themeState = ref.watch(themeProvider);
    final notifier = ref.read(themeProvider.notifier);

    final modeSubtitle = switch (themeState.themeMode) {
      ThemeMode.light => 'Warm Stone',
      ThemeMode.dark => 'Obsidian',
      ThemeMode.system => 'System Auto',
    };

    const modes = [
      (ThemeMode.light, Icons.wb_sunny_outlined, 'Light'),
      (ThemeMode.dark, Icons.dark_mode_outlined, 'Dark'),
      (ThemeMode.system, Icons.brightness_auto_outlined, 'System'),
    ];

    return LiquidGlassContainer(
      borderRadius: 18,
      blurSigma: 10,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 1. Theme Mode Row ───────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Surface',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.inkSecondary,
                ),
              ),
              Text(
                modeSubtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: c.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: c.subtleFill,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: c.subtleBorder),
            ),
            child: Row(
              children: [
                for (final (mode, icon, label) in modes)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => notifier.setThemeMode(mode),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: themeState.themeMode == mode
                              ? c.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: themeState.themeMode == mode
                              ? [
                                  BoxShadow(
                                    color: c.accent.withValues(
                                      alpha: c.isDark ? 0.28 : 0.18,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 14,
                              color: themeState.themeMode == mode
                                  ? c.onAccent
                                  : c.inkMuted,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: themeState.themeMode == mode
                                    ? c.onAccent
                                    : c.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          Divider(height: 1, color: c.divider),
          const SizedBox(height: 12),

          // ── 2. Accent Color Swatch Row ──────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Accent',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.inkSecondary,
                ),
              ),
              Text(
                themeState.palette.name,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: c.accentInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < AppPaletteLibrary.all.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final palette = AppPaletteLibrary.all[i];
                      final isSelected =
                          themeState.palette.name == palette.name;
                      final activeInk =
                          c.isDark ? palette.onDarkInk : palette.onLightInk;
                      return GestureDetector(
                        onTap: () => notifier.setPalette(palette),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? palette.primary.withValues(
                                    alpha: c.isDark ? 0.16 : 0.11,
                                  )
                                : c.subtleFill,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? palette.primary.withValues(
                                      alpha: c.isDark ? 0.55 : 0.45,
                                    )
                                  : c.subtleBorder,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      palette.primary,
                                      palette.secondary,
                                    ],
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: palette.primary
                                                .withValues(alpha: 0.35),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _shortPaletteLabel(palette.name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected ? activeInk : c.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── Danger card ───────────────────────────────────────────────────────────────

class _DangerCard extends StatelessWidget {
  final VoidCallback onTap;
  const _DangerCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlassContainer(
        borderRadius: 18,
        blurSigma: 8,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.dangerBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.dangerBorder),
            ),
            child: Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: c.dangerFg,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clear All Sessions & PRs',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Permanently removes workout history',
                  style: TextStyle(
                    fontSize: 11,
                    color: c.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: c.inkSubtle,
          ),
        ]),
      ),
    );
  }
}

// ── Section label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: c.inkMuted,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              )),
    );
  }
}
