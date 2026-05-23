import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryBlue = Color(0xFF2E5EAA);
  static const Color secondaryBlue = Color(0xFF4A90E2);
  static const Color warningRed = Color(0xFFE53935);
  static const Color successGreen = Color(0xFF43A047);
  static const Color neutralGray = Color(0xFF757575);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color darkGray = Color(0xFF212121);
  static const Color recordingActive = Color(0xFFE53935);
  static const Color processingYellow = Color(0xFFFFA726);
  static const Color completedGreen = Color(0xFF66BB6A);
   static const accentTeal = Color(0xFF14B8A6);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: secondaryBlue,
        error: warningRed,
        surface: Colors.white,
        onSurface: darkGray,
      ),
      
      textTheme: GoogleFonts.interTextTheme(),
      
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkGray,
        ),
        iconTheme: const IconThemeData(color: darkGray),
      ),

      cardTheme: CardThemeData(
  elevation: 2,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
),


      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark();
  }

  static BoxDecoration alertBoxDecoration({required Color color}) {
    return BoxDecoration(
      color: color.withAlpha(26),
      border: Border.all(color: color, width: 2),
      borderRadius: BorderRadius.circular(8),
    );
  }

  static TextStyle get labelStyle => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: neutralGray,
  );

  static TextStyle get errorStyle => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: warningRed,
  );
}