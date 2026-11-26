import 'package:flutter/material.dart';

/// "Blood and steel" palette: near-black, steel grey and crimson.
abstract final class AppColors {
  static const background = Color(0xFF0A0A0B);
  static const panel = Color(0xFF121316);
  static const panelHigh = Color(0xFF1B1D21);
  static const line = Color(0xFF2C2F35);
  static const lineStrong = Color(0xFF3A3D42);
  static const steel = Color(0xFF8D939C);
  static const steelLight = Color(0xFFC9CED6);
  static const steelDark = Color(0xFF2A2D33);
  static const text = Color(0xFFE9E9EA);
  static const muted = Color(0xFF6D7179);
  static const crimson = Color(0xFFC3142F);
  static const crimsonSoft = Color(0xFFFF8A9B);
}

abstract final class AppFonts {
  static const display = 'Oswald';
  static const body = 'Spectral';

  /// Used for glyphs the main fonts lack, such as the card suits.
  static const fallback = ['NotoSansSymbols2'];
}

/// Text styles that the Material text theme does not cover well.
abstract final class AppText {
  /// Condensed uppercase-style display text (the caller uppercases the string).
  static TextStyle display(
    double size, {
    Color color = AppColors.text,
    double weight = 400,
    double spacing = 2,
  }) =>
      TextStyle(
        fontFamily: AppFonts.display,
        fontSize: size,
        color: color,
        letterSpacing: spacing,
        height: 1.15,
        fontFamilyFallback: AppFonts.fallback,
        fontWeight: weight >= 600 ? FontWeight.w600 : FontWeight.w400,
        fontVariations: [FontVariation('wght', weight)],
      );

  /// Small spaced-out label above a value ("A SZEREPED", "VEZÉR").
  static TextStyle kicker({Color color = AppColors.muted}) =>
      display(11, color: color, spacing: 4);

  static TextStyle body(
    double size, {
    Color color = AppColors.text,
    bool italic = false,
  }) =>
      TextStyle(
        fontFamily: AppFonts.body,
        fontSize: size,
        color: color,
        height: 1.4,
        fontFamilyFallback: AppFonts.fallback,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      );
}

/// Uppercases [text] for display-font labels.
String caps(String text) => text.toUpperCase();

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.crimson,
    onPrimary: Colors.white,
    secondary: AppColors.steel,
    onSecondary: Colors.black,
    error: AppColors.crimson,
    onError: Colors.white,
    surface: AppColors.panel,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.steel,
    surfaceContainerHighest: AppColors.panelHigh,
    surfaceContainerHigh: AppColors.panelHigh,
    surfaceContainer: AppColors.panel,
    outline: AppColors.lineStrong,
    outlineVariant: AppColors.line,
    primaryContainer: Color(0xFF3A0A12),
    onPrimaryContainer: AppColors.text,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    scaffoldBackgroundColor: AppColors.background,
  );

  return base.copyWith(
    textTheme: base.textTheme
        .apply(
          bodyColor: AppColors.text,
          displayColor: AppColors.text,
          fontFamilyFallback: AppFonts.fallback,
        )
        .copyWith(
          headlineLarge: AppText.display(34, weight: 600),
          headlineMedium: AppText.display(30, weight: 600),
          headlineSmall: AppText.display(24),
          titleLarge: AppText.display(20, spacing: 1),
          titleMedium: AppText.display(16, spacing: 1),
          titleSmall: AppText.display(14, spacing: 2),
          labelLarge: AppText.display(14, spacing: 2),
          bodyLarge: AppText.body(17),
          bodyMedium: AppText.body(15),
          bodySmall: AppText.body(13, color: AppColors.steel),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.steel,
      centerTitle: false,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.steel,
      textColor: AppColors.text,
      titleTextStyle: AppText.display(17, spacing: 1),
      subtitleTextStyle: AppText.body(14, color: AppColors.steel),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.steel),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.crimson
              : AppColors.steelDark),
      trackOutlineColor: WidgetStateProperty.all(AppColors.lineStrong),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.crimson
              : Colors.transparent),
      checkColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: AppColors.steel, width: 1.5),
      shape: const RoundedRectangleBorder(),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.crimson
              : AppColors.steel),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.panel,
      selectedColor: const Color(0xFF3A0A12),
      side: const BorderSide(color: AppColors.lineStrong),
      shape: const RoundedRectangleBorder(),
      labelStyle: AppText.display(14, spacing: 1),
      checkmarkColor: AppColors.crimsonSoft,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.line),
      ),
      titleTextStyle: AppText.display(20, spacing: 2),
      contentTextStyle: AppText.body(16, color: AppColors.steelLight),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.crimsonSoft,
        textStyle: AppText.display(15, spacing: 2),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.steel),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: AppText.body(15, color: AppColors.steel),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.lineStrong),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.crimson, width: 1.5),
      ),
      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.panelHigh,
      contentTextStyle: AppText.body(15),
      behavior: SnackBarBehavior.floating,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.panel,
      textStyle: AppText.display(15, spacing: 1),
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.line),
      ),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: AppColors.steel,
      collapsedIconColor: AppColors.steel,
      textColor: AppColors.text,
      collapsedTextColor: AppColors.text,
      shape: Border(),
      collapsedShape: Border(),
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(color: AppColors.panelHigh),
    ),
  );
}
