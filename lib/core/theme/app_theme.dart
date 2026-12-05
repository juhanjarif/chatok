import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static const fontFamily = 'HindSiliguri';

  static TextStyle _style({
    required double size,
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
    Color color = AppColors.ink,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.canopy,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.canopy,
      onPrimary: Colors.white,
      primaryContainer: AppColors.canopySoft,
      onPrimaryContainer: AppColors.canopyDeep,
      secondary: AppColors.water,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.waterSoft,
      onSecondaryContainer: const Color(0xFF083344),
      tertiary: AppColors.sun,
      onTertiary: const Color(0xFF3B2500),
      tertiaryContainer: AppColors.sunSoft,
      onTertiaryContainer: const Color(0xFF451A03),
      error: AppColors.danger,
      onError: Colors.white,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: const Color(0xFF450A0A),
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      surfaceContainerHighest: AppColors.surfaceAlt,
      outline: AppColors.line,
      outlineVariant: AppColors.lineSoft,
    );

    final textTheme = TextTheme(
      displayLarge: _style(size: 40, weight: FontWeight.w700, height: 1.1, letterSpacing: -1),
      displayMedium: _style(size: 34, weight: FontWeight.w700, height: 1.12, letterSpacing: -0.8),
      displaySmall: _style(size: 30, weight: FontWeight.w700, height: 1.15, letterSpacing: -0.6),
      headlineLarge: _style(size: 27, weight: FontWeight.w700, height: 1.18, letterSpacing: -0.4),
      headlineMedium: _style(size: 23, weight: FontWeight.w700, height: 1.2, letterSpacing: -0.3),
      headlineSmall: _style(size: 20, weight: FontWeight.w700, height: 1.24, letterSpacing: -0.2),
      titleLarge: _style(size: 18, weight: FontWeight.w600, height: 1.3),
      titleMedium: _style(size: 16, weight: FontWeight.w600, height: 1.35),
      titleSmall: _style(size: 14, weight: FontWeight.w600, height: 1.35),
      bodyLarge: _style(size: 16, height: 1.55),
      bodyMedium: _style(size: 14, height: 1.5),
      bodySmall: _style(size: 12.5, height: 1.45, color: AppColors.inkMuted),
      labelLarge: _style(size: 15, weight: FontWeight.w600, height: 1.2),
      labelMedium: _style(size: 13, weight: FontWeight.w500, height: 1.2),
      labelSmall: _style(
        size: 11,
        weight: FontWeight.w600,
        height: 1.2,
        color: AppColors.inkMuted,
        letterSpacing: 0.6,
      ),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.mist,
      canvasColor: AppColors.mist,
      // InkRipple can draw immediately when a web session is offline.
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: _style(size: 18, weight: FontWeight.w600),
        iconTheme: const IconThemeData(color: AppColors.ink, size: 22),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.lineSoft),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.canopy,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: _style(size: 15, weight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.canopy,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: _style(size: 15, weight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.canopy,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          textStyle: _style(size: 14, weight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: _style(size: 14, color: AppColors.inkFaint),
        labelStyle: _style(size: 14, color: AppColors.inkMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.canopy, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: AppColors.canopySoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceAlt,
        side: const BorderSide(color: AppColors.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: _style(size: 12.5, weight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lineSoft,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: _style(size: 14, color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: _style(size: 19, weight: FontWeight.w700),
        contentTextStyle: _style(size: 14, height: 1.5, color: AppColors.inkMuted),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.canopy,
        titleTextStyle: _style(size: 15, weight: FontWeight.w600),
        subtitleTextStyle: _style(size: 12.5, color: AppColors.inkMuted),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
