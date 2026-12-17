import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static const componentRadius = BorderRadius.all(Radius.circular(12));

  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.primaryCobalt,
      brightness: brightness,
      primary: isDark ? AppColors.cobaltLight : AppColors.cobaltDark,
      onPrimary: isDark ? AppColors.darkBackground : AppColors.lightSurface,
      surface: surface,
      onSurface: isDark ? AppColors.lightBackground : AppColors.darkBackground,
      onSurfaceVariant: isDark
          ? AppColors.darkSecondaryText
          : AppColors.lightSecondaryText,
      outline: AppColors.outline,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    final typography = AppTypography.apply(base.textTheme);

    final border = OutlineInputBorder(
      borderRadius: componentRadius,
      borderSide: BorderSide(color: colors.outline),
    );

    return base.copyWith(
      textTheme: typography,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: colors.onSurface,
        scrolledUnderElevation: 0,
        titleTextStyle: typography.titleLarge?.copyWith(
          color: colors.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => typography.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 2,
        extendedTextStyle: typography.labelLarge,
        shape: const RoundedRectangleBorder(borderRadius: componentRadius),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: componentRadius),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: typography.titleMedium?.copyWith(
          color: colors.onSurface,
        ),
        subtitleTextStyle: typography.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        iconColor: colors.primary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.medium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        labelStyle: TextStyle(color: colors.onSurfaceVariant),
        floatingLabelStyle: TextStyle(color: colors.primary),
        prefixIconColor: colors.onSurfaceVariant,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }
}
