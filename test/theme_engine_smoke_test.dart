import 'dart:math' as math;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/providers/database_provider.dart';
import 'package:workout_tracker/providers/theme_provider.dart';
import 'package:workout_tracker/screens/auth/auth_landing_screen.dart';
import 'package:workout_tracker/screens/settings/settings_screen.dart';
import 'package:workout_tracker/theme/app_theme.dart';

double _relLum(Color c) {
  double chan(double v) {
    return v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }
  return 0.2126 * chan(c.r) + 0.7152 * chan(c.g) + 0.0722 * chan(c.b);
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relLum(fg);
  final l2 = _relLum(bg);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('2-Axis Theme Engine (Warm Paper Stone + Obsidian Glass + Accents)', () {
    test('defaults to Iron Amber and guarantees WCAG AA contrast on Light and Dark surfaces', () {
      expect(AppPaletteLibrary.defaultPalette.name, 'Iron Amber');
      expect(AppSurfaceLibrary.defaultLight.name, 'Warm Paper Stone');
      expect(AppSurfaceLibrary.defaultDark.name, 'Obsidian Glass');

      for (final palette in AppPaletteLibrary.all) {
        final light = AppSemanticColors.from(AppSurfaceLibrary.warmPaperStone, palette);
        final dark = AppSemanticColors.from(AppSurfaceLibrary.obsidianGlass, palette);

        // Light mode contrast on Warm Paper Stone canvas (#F5F4F0) and white card (#FFFFFF)
        for (final bg in [light.canvas, light.elevatedBg]) {
          expect(
            _contrastRatio(light.inkPrimary, bg),
            greaterThanOrEqualTo(12.0),
            reason: 'Light inkPrimary contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(light.inkSecondary, bg),
            greaterThanOrEqualTo(7.0),
            reason: 'Light inkSecondary contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(light.accentInk, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'Light accentInk contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(light.successFg, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'Light successFg contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(light.warningFg, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'Light warningFg contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(light.dangerFg, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'Light dangerFg contrast on $bg for ${palette.name}',
          );
        }

        // Dark mode contrast on Obsidian Glass canvas (#080E1E) and elevated surface (#1E293B)
        for (final bg in [dark.canvas, dark.elevatedBg]) {
          expect(
            _contrastRatio(dark.inkPrimary, bg),
            greaterThanOrEqualTo(11.0),
            reason: 'Dark inkPrimary contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(dark.inkSecondary, bg),
            greaterThanOrEqualTo(7.0),
            reason: 'Dark inkSecondary contrast on $bg for ${palette.name}',
          );
          expect(
            _contrastRatio(dark.accentInk, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'Dark accentInk contrast on $bg for ${palette.name}',
          );
        }
      }
    });

    test('ThemeNotifier persists ThemeMode and AppPalette across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeProvider).themeMode, ThemeMode.dark);
      expect(container.read(themeProvider).palette.name, 'Iron Amber');

      await container.read(themeProvider.notifier).setThemeMode(ThemeMode.light);
      await container.read(themeProvider.notifier).setPalette(AppPaletteLibrary.cobaltCyan);

      final prefs = await SharedPreferences.getInstance();
      final reloaded = ThemeNotifier.preload(prefs);
      expect(reloaded.themeMode, ThemeMode.light);
      expect(reloaded.palette.name, 'Cobalt Cyan');
    });

    testWidgets('renders AuthLandingScreen and SettingsScreen cleanly in both Warm Paper Stone and Obsidian Glass', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      for (final theme in [
        AppThemeData.light(AppPaletteLibrary.ironAmber),
        AppThemeData.dark(AppPaletteLibrary.ironAmber),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: theme,
              home: const AuthLandingScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AuthLandingScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: theme,
              home: const SettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Flush Drift's 0ms StreamQueryStore cleanup timer before test teardown.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      }
    });
  });
}
