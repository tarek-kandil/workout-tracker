import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ThemeState {
  final ThemeMode themeMode;
  final AppPalette palette;
  final AppSurfaceTheme lightSurface;
  final AppSurfaceTheme darkSurface;

  const ThemeState({
    this.themeMode = ThemeMode.dark,
    this.palette = AppPaletteLibrary.defaultPalette,
    this.lightSurface = AppSurfaceLibrary.defaultLight,
    this.darkSurface = AppSurfaceLibrary.defaultDark,
  });

  /// Backwards-compatible helper for callers checking explicit dark/light toggle.
  Brightness get brightness =>
      themeMode == ThemeMode.light ? Brightness.light : Brightness.dark;

  ThemeState copyWith({
    ThemeMode? themeMode,
    AppPalette? palette,
    AppSurfaceTheme? lightSurface,
    AppSurfaceTheme? darkSurface,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      palette: palette ?? this.palette,
      lightSurface: lightSurface ?? this.lightSurface,
      darkSurface: darkSurface ?? this.darkSurface,
    );
  }
}

class ThemeNotifier extends Notifier<ThemeState> {
  static const _keyMode = 'theme_mode';
  static const _keyBrightnessLegacy = 'theme_brightness';
  static const _keyPalette = 'theme_palette';

  /// Preload from SharedPreferences before ProviderScope starts.
  static ThemeState preload(SharedPreferences prefs) {
    final modeStr = prefs.getString(_keyMode) ??
        prefs.getString(_keyBrightnessLegacy) ??
        'dark';
    final themeMode = switch (modeStr) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };

    final pName = prefs.getString(_keyPalette) ?? '';
    final palette = AppPaletteLibrary.all.firstWhere(
      (p) => p.name == pName,
      orElse: () => AppPaletteLibrary.defaultPalette,
    );

    return ThemeState(
      themeMode: themeMode,
      palette: palette,
    );
  }

  ThemeNotifier([this._initial]);
  final ThemeState? _initial;

  @override
  ThemeState build() => _initial ?? const ThemeState();

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    final str = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    };
    await prefs.setString(_keyMode, str);
    await prefs.setString(
      _keyBrightnessLegacy,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  }

  Future<void> toggleBrightness() async {
    final next = state.themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    await setThemeMode(next);
  }

  Future<void> setPalette(AppPalette palette) async {
    state = state.copyWith(palette: palette);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPalette, palette.name);
  }
}

final themeProvider =
    NotifierProvider<ThemeNotifier, ThemeState>(ThemeNotifier.new);
