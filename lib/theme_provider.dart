import 'package:flutter/material.dart';
import 'design_system.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider() {
    AppColors.setTheme();
  }

  ThemeData getTheme() {
    return _getLightTheme();
  }

  ThemeData _getLightTheme() {
    AppColors.setTheme();
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      fontFamily: AppTypography.headline1.fontFamily,
      textTheme: TextTheme(
        headlineLarge: AppTypography.headline1,
        headlineMedium: AppTypography.headline2,
        bodyLarge: AppTypography.bodyText1,
        bodyMedium: AppTypography.bodyText2,
        labelLarge: AppTypography.button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: AppButtons.primaryButton,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: AppButtons.secondaryButton,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      cardTheme: CardTheme(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
      ),
      useMaterial3: true,
    );
  }
}
