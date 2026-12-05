import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Accent Palette Axis ──────────────────────────────────────────────────────

class AppPalette {
  final String name;
  final Color primary;    // main accent (CTA buttons, active controls, glows)
  final Color secondary;  // highlight accent (gradient pair, rim lights)
  final Color onLightInk; // contrast-safe accent ink on light surfaces (WCAG AA)
  final Color onDarkInk;  // contrast-safe accent ink on dark surfaces (WCAG AA)

  const AppPalette({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.onLightInk,
    required this.onDarkInk,
  });
}

class AppPaletteLibrary {
  static const ironAmber = AppPalette(
    name: 'Iron Amber',
    primary: Color(0xFFEA580C),
    secondary: Color(0xFFF59E0B),
    onLightInk: Color(0xFFC2410C),
    onDarkInk: Color(0xFFFB923C),
  );

  static const cobaltCyan = AppPalette(
    name: 'Cobalt Cyan',
    primary: Color(0xFF2563EB),
    secondary: Color(0xFF06B6D4),
    onLightInk: Color(0xFF1D4ED8),
    onDarkInk: Color(0xFF38BDF8),
  );

  static const emeraldVolt = AppPalette(
    name: 'Emerald Volt',
    primary: Color(0xFF059669),
    secondary: Color(0xFF10B981),
    onLightInk: Color(0xFF047857),
    onDarkInk: Color(0xFF34D399),
  );

  static const royalViolet = AppPalette(
    name: 'Royal Violet',
    primary: Color(0xFF7C3AED),
    secondary: Color(0xFFA855F7),
    onLightInk: Color(0xFF6D28D9),
    onDarkInk: Color(0xFFA78BFA),
  );

  static const all = [
    ironAmber,
    cobaltCyan,
    emeraldVolt,
    royalViolet,
  ];

  static const defaultPalette = ironAmber;

  AppPaletteLibrary._();
}

// ─── Surface Theme Axis ───────────────────────────────────────────────────────

class AppSurfaceTheme {
  final String id;
  final String name;
  final Brightness brightness;
  final Color canvas;
  final double glowAlpha;
  final Color cardFill;
  final Color cardBorder;
  final Color cardShadow;
  final Color modalBg;
  final Color elevatedBg;
  final Color subtleFill;
  final Color subtleFillStrong;
  final Color subtleBorder;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color inkSubtle;
  final Color divider;
  final Color successFg;
  final Color successBg;
  final Color successBorder;
  final Color warningFg;
  final Color warningBg;
  final Color warningBorder;
  final Color dangerFg;
  final Color dangerBg;
  final Color dangerBorder;
  final Color infoFg;
  final Color infoBg;
  final Color infoBorder;

  const AppSurfaceTheme({
    required this.id,
    required this.name,
    required this.brightness,
    required this.canvas,
    required this.glowAlpha,
    required this.cardFill,
    required this.cardBorder,
    required this.cardShadow,
    required this.modalBg,
    required this.elevatedBg,
    required this.subtleFill,
    required this.subtleFillStrong,
    required this.subtleBorder,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.inkSubtle,
    required this.divider,
    required this.successFg,
    required this.successBg,
    required this.successBorder,
    required this.warningFg,
    required this.warningBg,
    required this.warningBorder,
    required this.dangerFg,
    required this.dangerBg,
    required this.dangerBorder,
    required this.infoFg,
    required this.infoBg,
    required this.infoBorder,
  });
}

class AppSurfaceLibrary {
  /// Default Light surface — tactile glare-free warm stone + elevated white cards.
  static const warmPaperStone = AppSurfaceTheme(
    id: 'warm_paper_stone',
    name: 'Warm Paper Stone',
    brightness: Brightness.light,
    canvas: Color(0xFFF5F4F0),
    glowAlpha: 0.08,
    cardFill: Color(0xEBFFFFFF),
    cardBorder: Color(0xFFD6D3CD),
    cardShadow: Color(0x141C1917),
    modalBg: Color(0xFFFAF9F6),
    elevatedBg: Color(0xFFFFFFFF),
    subtleFill: Color(0x0D18181B),
    subtleFillStrong: Color(0x1718181B),
    subtleBorder: Color(0x2218181B),
    inkPrimary: Color(0xFF18181B),
    inkSecondary: Color(0xFF3F3F46),
    inkMuted: Color(0xFF71717A),
    inkSubtle: Color(0xFFA1A1AA),
    divider: Color(0xFFD6D3CD),
    successFg: Color(0xFF047857),
    successBg: Color(0x1F10B981),
    successBorder: Color(0x4D059669),
    warningFg: Color(0xFFB45309),
    warningBg: Color(0x24F59E0B),
    warningBorder: Color(0x4DD97706),
    dangerFg: Color(0xFFB91C1C),
    dangerBg: Color(0x1FEF4444),
    dangerBorder: Color(0x4DB91C1C),
    infoFg: Color(0xFF0369A1),
    infoBg: Color(0x1F0EA5E9),
    infoBorder: Color(0x4D0284C7),
  );

  /// Default Dark surface — deep obsidian slate + translucent frosted glass cards.
  static const obsidianGlass = AppSurfaceTheme(
    id: 'obsidian_glass',
    name: 'Obsidian Glass',
    brightness: Brightness.dark,
    canvas: Color(0xFF080E1E),
    glowAlpha: 0.18,
    cardFill: Color(0x9E1E293B),
    cardBorder: Color(0x1AFFFFFF),
    cardShadow: Color(0x59000000),
    modalBg: Color(0xFF0F172A),
    elevatedBg: Color(0xFF1E293B),
    subtleFill: Color(0x0DFFFFFF),
    subtleFillStrong: Color(0x17FFFFFF),
    subtleBorder: Color(0x1AFFFFFF),
    inkPrimary: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFFCBD5E1),
    inkMuted: Color(0xFF94A3B8),
    inkSubtle: Color(0xFF64748B),
    divider: Color(0x1AFFFFFF),
    successFg: Color(0xFF34D399),
    successBg: Color(0x2434D399),
    successBorder: Color(0x5234D399),
    warningFg: Color(0xFFFBBF24),
    warningBg: Color(0x1FFBBF24),
    warningBorder: Color(0x4DFBBF24),
    dangerFg: Color(0xFFF87171),
    dangerBg: Color(0x24F87171),
    dangerBorder: Color(0x4DF87171),
    infoFg: Color(0xFF38BDF8),
    infoBg: Color(0x2438BDF8),
    infoBorder: Color(0x4D38BDF8),
  );

  static const lightThemes = [warmPaperStone];
  static const darkThemes = [obsidianGlass];

  static const defaultLight = warmPaperStone;
  static const defaultDark = obsidianGlass;

  AppSurfaceLibrary._();
}

// ─── Semantic ThemeExtension ──────────────────────────────────────────────────

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final bool isDark;
  final Color canvas;
  final double glowAlpha;
  final Color cardFill;
  final Color cardBorder;
  final Color cardShadow;
  final Color modalBg;
  final Color elevatedBg;
  final Color subtleFill;
  final Color subtleFillStrong;
  final Color subtleBorder;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color inkSubtle;
  final Color divider;
  final Color accent;
  final Color accentSecondary;
  final Color accentInk;
  final Color accentBg;
  final Color accentBorder;
  final Color onAccent;
  final Color successFg;
  final Color successBg;
  final Color successBorder;
  final Color warningFg;
  final Color warningBg;
  final Color warningBorder;
  final Color dangerFg;
  final Color dangerBg;
  final Color dangerBorder;
  final Color infoFg;
  final Color infoBg;
  final Color infoBorder;

  const AppSemanticColors({
    required this.isDark,
    required this.canvas,
    required this.glowAlpha,
    required this.cardFill,
    required this.cardBorder,
    required this.cardShadow,
    required this.modalBg,
    required this.elevatedBg,
    required this.subtleFill,
    required this.subtleFillStrong,
    required this.subtleBorder,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.inkSubtle,
    required this.divider,
    required this.accent,
    required this.accentSecondary,
    required this.accentInk,
    required this.accentBg,
    required this.accentBorder,
    required this.onAccent,
    required this.successFg,
    required this.successBg,
    required this.successBorder,
    required this.warningFg,
    required this.warningBg,
    required this.warningBorder,
    required this.dangerFg,
    required this.dangerBg,
    required this.dangerBorder,
    required this.infoFg,
    required this.infoBg,
    required this.infoBorder,
  });

  factory AppSemanticColors.from(AppSurfaceTheme surface, AppPalette palette) {
    final isDark = surface.brightness == Brightness.dark;
    return AppSemanticColors(
      isDark: isDark,
      canvas: surface.canvas,
      glowAlpha: surface.glowAlpha,
      cardFill: surface.cardFill,
      cardBorder: surface.cardBorder,
      cardShadow: surface.cardShadow,
      modalBg: surface.modalBg,
      elevatedBg: surface.elevatedBg,
      subtleFill: surface.subtleFill,
      subtleFillStrong: surface.subtleFillStrong,
      subtleBorder: surface.subtleBorder,
      inkPrimary: surface.inkPrimary,
      inkSecondary: surface.inkSecondary,
      inkMuted: surface.inkMuted,
      inkSubtle: surface.inkSubtle,
      divider: surface.divider,
      accent: palette.primary,
      accentSecondary: palette.secondary,
      accentInk: isDark ? palette.onDarkInk : palette.onLightInk,
      accentBg: palette.primary.withValues(alpha: isDark ? 0.15 : 0.11),
      accentBorder: palette.primary.withValues(alpha: isDark ? 0.34 : 0.28),
      onAccent: Colors.white,
      successFg: surface.successFg,
      successBg: surface.successBg,
      successBorder: surface.successBorder,
      warningFg: surface.warningFg,
      warningBg: surface.warningBg,
      warningBorder: surface.warningBorder,
      dangerFg: surface.dangerFg,
      dangerBg: surface.dangerBg,
      dangerBorder: surface.dangerBorder,
      infoFg: surface.infoFg,
      infoBg: surface.infoBg,
      infoBorder: surface.infoBorder,
    );
  }

  /// Ensures arbitrary category/icon colors remain contrast-safe when rendered
  /// as text or foreground icons on light surfaces.
  Color readableTint(Color color) {
    if (isDark) return color;
    final hsl = HSLColor.fromColor(color);
    if (hsl.lightness > 0.38) {
      return hsl.withLightness(0.34).withSaturation((hsl.saturation * 1.08).clamp(0.0, 1.0)).toColor();
    }
    return color;
  }

  @override
  AppSemanticColors copyWith({
    bool? isDark,
    Color? canvas,
    double? glowAlpha,
    Color? cardFill,
    Color? cardBorder,
    Color? cardShadow,
    Color? modalBg,
    Color? elevatedBg,
    Color? subtleFill,
    Color? subtleFillStrong,
    Color? subtleBorder,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? inkSubtle,
    Color? divider,
    Color? accent,
    Color? accentSecondary,
    Color? accentInk,
    Color? accentBg,
    Color? accentBorder,
    Color? onAccent,
    Color? successFg,
    Color? successBg,
    Color? successBorder,
    Color? warningFg,
    Color? warningBg,
    Color? warningBorder,
    Color? dangerFg,
    Color? dangerBg,
    Color? dangerBorder,
    Color? infoFg,
    Color? infoBg,
    Color? infoBorder,
  }) {
    return AppSemanticColors(
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      glowAlpha: glowAlpha ?? this.glowAlpha,
      cardFill: cardFill ?? this.cardFill,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      modalBg: modalBg ?? this.modalBg,
      elevatedBg: elevatedBg ?? this.elevatedBg,
      subtleFill: subtleFill ?? this.subtleFill,
      subtleFillStrong: subtleFillStrong ?? this.subtleFillStrong,
      subtleBorder: subtleBorder ?? this.subtleBorder,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      accentInk: accentInk ?? this.accentInk,
      accentBg: accentBg ?? this.accentBg,
      accentBorder: accentBorder ?? this.accentBorder,
      onAccent: onAccent ?? this.onAccent,
      successFg: successFg ?? this.successFg,
      successBg: successBg ?? this.successBg,
      successBorder: successBorder ?? this.successBorder,
      warningFg: warningFg ?? this.warningFg,
      warningBg: warningBg ?? this.warningBg,
      warningBorder: warningBorder ?? this.warningBorder,
      dangerFg: dangerFg ?? this.dangerFg,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      infoFg: infoFg ?? this.infoFg,
      infoBg: infoBg ?? this.infoBg,
      infoBorder: infoBorder ?? this.infoBorder,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      glowAlpha: glowAlpha + (other.glowAlpha - glowAlpha) * t,
      cardFill: Color.lerp(cardFill, other.cardFill, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      modalBg: Color.lerp(modalBg, other.modalBg, t)!,
      elevatedBg: Color.lerp(elevatedBg, other.elevatedBg, t)!,
      subtleFill: Color.lerp(subtleFill, other.subtleFill, t)!,
      subtleFillStrong: Color.lerp(subtleFillStrong, other.subtleFillStrong, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      accentBg: Color.lerp(accentBg, other.accentBg, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  /// Access semantic surface + accent tokens. Falls back safely if a test
  /// mounts a widget inside a plain [MaterialApp] without [AppThemeData].
  AppSemanticColors get colors {
    final ext = Theme.of(this).extension<AppSemanticColors>();
    if (ext != null) return ext;
    final brightness = Theme.of(this).brightness;
    return AppSemanticColors.from(
      brightness == Brightness.light
          ? AppSurfaceLibrary.defaultLight
          : AppSurfaceLibrary.defaultDark,
      AppPaletteLibrary.defaultPalette,
    );
  }

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

// ─── Theme Builder ────────────────────────────────────────────────────────────

class AppThemeData {
  AppThemeData._();

  static ThemeData dark(
    AppPalette palette, [
    AppSurfaceTheme surface = AppSurfaceLibrary.defaultDark,
  ]) =>
      _build(palette, surface);

  static ThemeData light(
    AppPalette palette, [
    AppSurfaceTheme surface = AppSurfaceLibrary.defaultLight,
  ]) =>
      _build(palette, surface);

  static ThemeData _build(AppPalette palette, AppSurfaceTheme surface) {
    final brightness = surface.brightness;
    final isDark = brightness == Brightness.dark;
    final tokens = AppSemanticColors.from(surface, palette);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: palette.primary,
      onPrimary: Colors.white,
      secondary: palette.secondary,
      onSecondary: Colors.white,
      tertiary: tokens.accentInk,
      surface: surface.elevatedBg,
      onSurface: surface.inkPrimary,
      onSurfaceVariant: surface.inkMuted,
      outline: surface.cardBorder,
      outlineVariant: surface.subtleBorder,
      error: surface.dangerFg,
    );

    final baseTextTheme = GoogleFonts.spaceGroteskTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(
      bodyColor: surface.inkPrimary,
      displayColor: surface.inkPrimary,
    );

    return ThemeData(
      colorScheme: colorScheme,
      brightness: brightness,
      useMaterial3: true,
      extensions: [tokens],
      textTheme: baseTextTheme,
      scaffoldBackgroundColor: surface.canvas,
      canvasColor: surface.modalBg,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: surface.cardFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: surface.cardBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface.modalBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: surface.cardBorder),
        ),
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: surface.inkPrimary,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: surface.inkSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface.modalBg,
        modalBackgroundColor: surface.modalBg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface.elevatedBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: surface.cardBorder),
        ),
        textStyle: baseTextTheme.bodyMedium?.copyWith(
          color: surface.inkPrimary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFF18181B),
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size.fromHeight(48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: surface.inkPrimary,
          side: BorderSide(color: surface.cardBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.accentInk,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return surface.inkMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return palette.primary;
          return surface.subtleFillStrong;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return surface.subtleBorder;
        }),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: surface.canvas.withValues(alpha: 0.85),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: surface.inkPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: surface.inkPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface.canvas,
        elevation: 0,
        height: 64,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.accentBg,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.spaceGrotesk(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: tokens.accentInk,
            );
          }
          return GoogleFonts.spaceGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: surface.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: tokens.accentInk);
          }
          return IconThemeData(color: surface.inkMuted);
        }),
      ),
      dividerTheme: DividerThemeData(color: surface.divider),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? surface.subtleFillStrong : surface.elevatedBg,
        hintStyle: TextStyle(color: surface.inkMuted),
        labelStyle: TextStyle(color: surface.inkSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: surface.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: surface.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.primary, width: 1.5),
        ),
        isDense: true,
      ),
    );
  }
}
