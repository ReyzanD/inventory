import 'package:flutter/material.dart';

class InventoryTheme {
  // Bonanno Coffee logo green & white palette
  static const Color primaryGreen = Color(
    0xFF014D2F,
  ); // Logo primary deep green
  static const Color primaryGreenDark = Color(
    0xFF013822,
  ); // Darker hover/pressed state
  static const Color primaryGreenLight = Color(
    0xFF0B6E46,
  ); // Lighter green variant
  static const Color primaryGreenVeryLight = Color(
    0xFFE6F2EC,
  ); // Subtle green tint
  static const Color primaryGreenDarkMode = Color(
    0xFF0E7A4F,
  ); // Accessible green for dark mode
  static const Color accentPurple = Color(0xFF8E6BB8); // Softer purple
  static const Color accentTeal = Color(0xFF0B6E46); // Secondary green accent
  static const Color accentOrange = Color(0xFFFFA366); // Softer orange
  static const Color backgroundLight = Color(
    0xFFF3F8F5,
  ); // Soft mint canvas so white cards read as raised surfaces
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(
    0xFFFFFFFF,
  ); // White cards on the mint canvas
  static const Color sidebarLight = Color(0xFFF8FBF9);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        brightness: Brightness.light,
        primary: primaryGreen,
        secondary: accentTeal,
        tertiary: primaryGreenLight,
        surface: surfaceLight,
      ),
      scaffoldBackgroundColor: backgroundLight,
      cardColor: surfaceGrey,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(color: Colors.black87),
        displayMedium: TextStyle(color: Colors.black87),
        displaySmall: TextStyle(color: Colors.black87),
        headlineLarge: TextStyle(color: Colors.black87),
        headlineMedium: TextStyle(color: Colors.black87),
        headlineSmall: TextStyle(color: Colors.black87),
        titleLarge: TextStyle(color: Colors.black87),
        titleMedium: TextStyle(color: Colors.black87),
        titleSmall: TextStyle(color: Colors.black87),
        bodyLarge: TextStyle(color: Colors.black87),
        bodyMedium: TextStyle(color: Colors.black87),
        bodySmall: TextStyle(color: Colors.black54),
        labelLarge: TextStyle(color: Colors.black87),
        labelMedium: TextStyle(color: Colors.black87),
        labelSmall: TextStyle(color: Colors.black54),
      ),
      cardTheme: CardThemeData(
        color: surfaceGrey,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadowColor: Colors.black.withValues(alpha: 0.04),
        margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: primaryGreen.withValues(alpha: 0.3),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(
            color: Colors.grey.shade300.withValues(alpha: 0.6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(
            color: Colors.grey.shade300.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: primaryGreen, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      listTileTheme: ListTileThemeData(
        textColor: Colors.black87,
        iconColor: Colors.black87,
      ),
      dividerTheme: DividerThemeData(color: Colors.grey.shade300),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryGreenDarkMode,
      brightness: Brightness.dark,
      primary: primaryGreenDarkMode,
      secondary: Color(0xFF14B8A6), // Teal-500 - lighter for dark mode
      tertiary: Color(0xFF34D399), // Emerald-400 for accents
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Color(
        0xFF0D1B1A,
      ), // Dark green-tinted background
      cardColor: Color(
        0xFF2A3F3C,
      ), // Lighter dark green-tinted card background for better contrast
      appBarTheme: AppBarTheme(
        backgroundColor: primaryGreenDarkMode, // Use green instead of grey
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(color: Colors.white),
        displayMedium: TextStyle(color: Colors.white),
        displaySmall: TextStyle(color: Colors.white),
        headlineLarge: TextStyle(color: Colors.white),
        headlineMedium: TextStyle(color: Colors.white),
        headlineSmall: TextStyle(color: Colors.white),
        titleLarge: TextStyle(color: Colors.white),
        titleMedium: TextStyle(color: Colors.white),
        titleSmall: TextStyle(color: Colors.white),
        bodyLarge: TextStyle(color: Colors.white70),
        bodyMedium: TextStyle(color: Colors.white70),
        bodySmall: TextStyle(color: Colors.white60),
        labelLarge: TextStyle(color: Colors.white),
        labelMedium: TextStyle(color: Colors.white70),
        labelSmall: TextStyle(color: Colors.white60),
      ),
      cardTheme: CardThemeData(
        color: Color(
          0xFF2A3F3C,
        ), // Lighter dark green-tinted card for better contrast
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: primaryGreenDarkMode.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        shadowColor: Colors.black.withValues(alpha: 0.3),
        margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreenDarkMode,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: primaryGreenDarkMode.withValues(alpha: 0.3),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryGreenDarkMode,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(
          0xFF2F4542,
        ), // Lighter dark green-tinted input background for better contrast
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(
            color: Colors.grey.shade700.withValues(alpha: 0.6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(
            color: Colors.grey.shade700.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: primaryGreenDarkMode, width: 2),
        ),
        // Label dan teks bantuan harus terbaca di atas isian gelap; jangan
        // turunkan opasitasnya sampai menyatu dengan latar kartu.
        labelStyle: TextStyle(color: Colors.white),
        floatingLabelStyle: TextStyle(color: Colors.white),
        hintStyle: TextStyle(color: Colors.white54),
        helperStyle: TextStyle(color: Colors.white60),
        helperMaxLines: 3,
        counterStyle: TextStyle(color: Colors.white60),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      listTileTheme: ListTileThemeData(
        textColor: Colors.white70,
        iconColor: Colors.white70,
      ),
      dividerTheme: DividerThemeData(color: Colors.grey.shade700),
    );
  }
}
