import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primaryPink = Color(0xFFFFB7C5); // Soft pink
  static const Color softYellow = Color(0xFFFFE8A3); // Soft pastel yellow
  static const Color babyBlue = Color(0xFFAEE1F9); // Light baby blue
  static const Color mintGreen = Color(0xFFC8E8C7); // Soft mint green
  static const Color lavender = Color(0xFFD7C2F0); // Light lavender

  // 🔥 Added missing colors required by dashboard
  static const Color primaryBlue = Color(0xFF8EC6FF); // Light pastel blue
  static const Color primaryTeal = Color(0xFF7CD4C0); // Soft teal green

  // Background
  static const Color softCream = Color(0xFFF9F8F8); // Soft cream background
  static const Color white = Colors.white;

  // Text
  static const Color textPrimary = Color(0xFF2F2F2F); // Dark gray
  static const Color textSecondary = Color(0xFF7A7A7A); // Light gray
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    fontFamily: 'Poppins',
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.softCream,

    // PRIMARY COLOR
    primaryColor: AppColors.primaryPink,
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryPink,
      secondary: AppColors.babyBlue,
      surface: AppColors.white,
    ),

    // APP BAR STYLE
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primaryPink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: IconThemeData(
        color: AppColors.textPrimary,
      ),
    ),

    // BUTTON STYLE
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryPink,
        foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        textStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // CARD STYLE
    cardTheme: CardTheme(
      color: AppColors.white,
      elevation: 4,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    ),

    // TEXT THEMES
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
    ),

    // ICON THEMES
    iconTheme: const IconThemeData(
      color: AppColors.textPrimary,
    ),

    // INPUT FIELDS
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
    ),

    // BOTTOM NAVIGATION
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.primaryPink,
      unselectedItemColor: AppColors.textSecondary,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
