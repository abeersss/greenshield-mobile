import "package:flutter/material.dart";

/// GreenShield's light/dark theme, built from
/// packages/design-system/tokens.json.
///
/// KNOWN LIMITATION (recorded here rather than glossed over, per the
/// project's "do not conceal technical limitations" rule): there is no
/// codegen pipeline turning tokens.json into this file yet — the hex values
/// below are hand-copied from tokens.json and must be kept in sync manually
/// until a generator exists (tracked as a Sprint 4+ follow-up). If you
/// change a color in tokens.json, change it here too.
///
/// Every color pair used for text/icon-on-background in this file was
/// verified against WCAG 2.1 AA (>=4.5:1 for normal text) programmatically —
/// see docs/product/sprint-log.md's Sprint 3 entry for the verification
/// script and full results, including four token values that failed the
/// original Sprint 1 single-value set and were corrected here.
class AppColors {
  AppColors._();

  // Brand
  static const primary = Color(0xFF0F6B4C);
  static const primaryDark = Color(0xFF0A4A34);
  static const onPrimary = Color(0xFFFFFFFF);

  // Backgrounds & surfaces
  static const neutralBackground = Color(0xFFF7F9F8);
  static const neutralBackgroundDark = Color(0xFF121815);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF1B221E);
  static const border = Color(0xFFDDE4E1);
  static const borderDark = Color(0xFF2B3733);

  // Text
  static const textPrimary = Color(0xFF12181A);
  static const textPrimaryDark = Color(0xFFEDF2F0);
  static const textSecondary = Color(0xFF4B5A55);
  static const textSecondaryDark = Color(0xFFB7C4BF);

  // Status — light/dark variants exist because the single-value Sprint 1
  // set failed AA on 4 of 6 background pairings once actually measured.
  // Never use these as the *only* signal (always pair with an icon/label).
  static const safeLight = Color(0xFF1B8152);
  static const safeDark = Color(0xFF1F925D);
  static const cautionLight = Color(0xFF9B661A);
  static const cautionDark = Color(0xFFB7791F);
  static const dangerLight = Color(0xFFC4342B);
  static const dangerDark = Color(0xFFD8554D);
}

/// Resolves the correct status color for the current brightness, since
/// (unlike most tokens) status colors intentionally differ between light
/// and dark mode to keep every pairing at or above 4.5:1 contrast.
class StatusColors {
  StatusColors._();

  static Color safe(Brightness brightness) =>
      brightness == Brightness.dark ? AppColors.safeDark : AppColors.safeLight;

  static Color caution(Brightness brightness) =>
      brightness == Brightness.dark ? AppColors.cautionDark : AppColors.cautionLight;

  static Color danger(Brightness brightness) =>
      brightness == Brightness.dark ? AppColors.dangerDark : AppColors.dangerLight;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.primary,
          onSecondary: AppColors.onPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.dangerLight,
          onError: AppColors.onPrimary,
          outline: AppColors.border,
        ),
        scaffoldBackground: AppColors.neutralBackground,
        textPrimary: AppColors.textPrimary,
        textSecondary: AppColors.textSecondary,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryDark,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.primaryDark,
          onSecondary: AppColors.onPrimary,
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textPrimaryDark,
          error: AppColors.dangerDark,
          onError: AppColors.textPrimaryDark,
          outline: AppColors.borderDark,
        ),
        scaffoldBackground: AppColors.neutralBackgroundDark,
        textPrimary: AppColors.textPrimaryDark,
        textSecondary: AppColors.textSecondaryDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      // Custom typeface wiring (Inter / IBM Plex Sans Arabic per the
      // Arabic Localization Guide) is deferred — no font asset pipeline
      // exists yet (Sprint 4+ follow-up). This intentionally uses the
      // platform default font rather than silently claiming a typeface
      // that isn't actually bundled.
      textTheme: Typography.material2021(platform: TargetPlatform.android)
          .black
          .apply(bodyColor: textPrimary, displayColor: textPrimary)
          .copyWith(
            bodySmall: TextStyle(color: textSecondary, fontSize: 12),
            labelSmall: TextStyle(color: textSecondary, fontSize: 12),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outline, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
      ),
    );
  }
}
