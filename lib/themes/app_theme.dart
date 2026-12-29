import 'package:flutter/material.dart';

import 'app_colors.dart';

class InventoryTheme {
  // Emerald brand accent & high-contrast dark slate surfaces (revised shell).
  static const Color brandEmerald = Color(0xFF10B981);
  static const Color darkBackground = Color(0xFF0B1311);
  static const Color darkRail = Color(0xFF111D1A);
  static const Color darkSurface = Color(0xFF162622);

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
    0xFFF3F7F5,
  ); // Soft slate-mint canvas so white cards read as raised surfaces
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(
    0xFFFFFFFF,
  ); // White cards on the mint canvas
  static const Color sidebarLight = Color(0xFFFFFFFF);
  static const Color drawerHeader = Color(0xFF065F46); // Emerald header

  static ThemeData get theme {
    const colors = AppColors.light;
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
      extensions: const [colors],
      scaffoldBackgroundColor: backgroundLight,
      cardColor: colors.surface,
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
        displayLarge: TextStyle(color: colors.onSurface),
        displayMedium: TextStyle(color: colors.onSurface),
        displaySmall: TextStyle(color: colors.onSurface),
        headlineLarge: TextStyle(color: colors.onSurface),
        headlineMedium: TextStyle(color: colors.onSurface),
        headlineSmall: TextStyle(color: colors.onSurface),
        titleLarge: TextStyle(color: colors.onSurface),
        titleMedium: TextStyle(color: colors.onSurface),
        titleSmall: TextStyle(color: colors.onSurface),
        bodyLarge: TextStyle(color: colors.onSurface),
        bodyMedium: TextStyle(color: colors.onSurface),
        bodySmall: TextStyle(color: colors.muted),
        labelLarge: TextStyle(color: colors.onSurface),
        labelMedium: TextStyle(color: colors.onSurface),
        labelSmall: TextStyle(color: colors.muted),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadowColor: Colors.black.withValues(alpha: 0.04),
        margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: colors.disabledSurface,
          disabledForegroundColor: colors.disabledForeground,
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: primaryGreen.withValues(alpha: 0.3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledSurface
                : primaryGreen,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledForeground
                : Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledForeground
                : colors.accent,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledSurface
                : Colors.transparent,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? colors.border
                  : colors.accent.withValues(alpha: 0.55),
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledForeground
                : colors.accent,
          ),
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
        fillColor: colors.surface,
        // Form outlines must stay visible (WCAG 1.4.11 asks for 3:1).
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: primaryGreen, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      listTileTheme: ListTileThemeData(
        textColor: colors.onSurface,
        iconColor: colors.onSurface,
      ),
      dividerTheme: DividerThemeData(color: colors.border),
    );
  }

  static ThemeData get darkTheme {
    const colors = AppColors.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brandEmerald,
      brightness: Brightness.dark,
      primary: brandEmerald,
      secondary: Color(0xFF14B8A6), // Teal-500 - lighter for dark mode
      tertiary: Color(0xFF34D399), // Emerald-400 for accents
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: const [colors],
      scaffoldBackgroundColor: darkBackground,
      cardColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: darkRail, // Use rail slate instead of grey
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
        displayLarge: TextStyle(color: colors.onSurface),
        displayMedium: TextStyle(color: colors.onSurface),
        displaySmall: TextStyle(color: colors.onSurface),
        headlineLarge: TextStyle(color: colors.onSurface),
        headlineMedium: TextStyle(color: colors.onSurface),
        headlineSmall: TextStyle(color: colors.onSurface),
        titleLarge: TextStyle(color: colors.onSurface),
        titleMedium: TextStyle(color: colors.onSurface),
        titleSmall: TextStyle(color: colors.onSurface),
        bodyLarge: TextStyle(color: colors.onSurface),
        bodyMedium: TextStyle(color: colors.onSurface),
        bodySmall: TextStyle(color: colors.muted),
        labelLarge: TextStyle(color: colors.onSurface),
        labelMedium: TextStyle(color: colors.onSurface),
        labelSmall: TextStyle(color: colors.muted),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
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
          disabledBackgroundColor: colors.disabledSurface,
          disabledForegroundColor: colors.disabledForeground,
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: primaryGreenDarkMode.withValues(alpha: 0.3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledSurface
                : primaryGreenDarkMode,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledForeground
                : Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledForeground
                : colors.accent,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledSurface
                : Colors.transparent,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? colors.border
                  : colors.accent.withValues(alpha: 0.55),
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledForeground
                : colors.accent,
          ),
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
        fillColor: const Color(
          0xFF2F4542,
        ), // Lighter dark green-tinted input background for better contrast
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: colors.accent, width: 2),
        ),
        // Label dan teks bantuan harus terbaca di atas isian gelap; jangan
        // turunkan opasitasnya sampai menyatu dengan latar kartu.
        labelStyle: TextStyle(color: colors.onSurface),
        floatingLabelStyle: TextStyle(color: colors.onSurface),
        hintStyle: TextStyle(color: colors.muted),
        helperStyle: TextStyle(color: colors.muted),
        helperMaxLines: 3,
        counterStyle: TextStyle(color: colors.muted),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      listTileTheme: ListTileThemeData(
        textColor: colors.onSurface,
        iconColor: colors.onSurface,
      ),
      dividerTheme: DividerThemeData(color: colors.border),
    );
  }
}
