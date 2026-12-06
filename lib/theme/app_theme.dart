import 'package:flutter/material.dart';

class AppColors {
  static const Color pageBg = Color(0xFFF1F8E9);
  static const Color appBar = Color(0xFF54C75A);
  static const Color appBarDark = Color(0xFF54C75A);
  static const Color card = Colors.white;
  static const Color cardShadow = Color(0x1A1B5E20);
  static const Color cardBorder = Color(0x14000000);
  static const Color green = Color(0xFF43A047);
  static const Color amber = Color(0xFFF9A825);
  static const Color red = Color(0xFFE53935);
  static const Color textPrimary = Color(0xFF1B2A1B);
  static const Color textSecondary = Color(0xFF5B6B5B);
}

class AppTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.appBar,
        primary: AppColors.appBar,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.pageBg,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBar,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.appBarDark,
        selectedItemColor: Colors.white,
        unselectedItemColor: Color(0xFFA5C6A5),
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
        elevation: 8,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.appBar,
        foregroundColor: Colors.white,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      dividerColor: AppColors.cardBorder,
    );
  }

  /// Shared card decoration: white surface, rounded, soft shadow + border.
  static BoxDecoration cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.cardBorder),
      boxShadow: const [
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
      ],
    );
  }
}
