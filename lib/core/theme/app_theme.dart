import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Futuristic Color Palette
  static const Color cyanAccent = Color(0xFF00ECC6);
  static const Color purpleAccent = Color(0xFF6C5DD3);
  static const Color darkBg = Color(0xFF0A0D14);
  static const Color darkSurface = Color(0xFF131722);
  static const Color darkCard = Color(0xFF1B2030);
  
  static const Color lightBg = Color(0xFFF3F5F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFE8ECF5);

  // Gradient Colors
  static const List<Color> darkMeshGradients = [
    Color(0xFF0B0E14),
    Color(0xFF15122C),
    Color(0xFF0B1720),
  ];

  static const List<Color> lightMeshGradients = [
    Color(0xFFF3F5F9),
    Color(0xFFEBE6FC),
    Color(0xFFE6F3FC),
  ];

  // Neon gradient for premium badges & indicators
  static const LinearGradient accentGradient = LinearGradient(
    colors: [cyanAccent, purpleAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Cyber Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent, // Handled by our Mesh Background
      colorScheme: const ColorScheme.dark(
        primary: cyanAccent,
        secondary: purpleAccent,
        surface: darkSurface,
        background: darkBg,
        error: Colors.redAccent,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: darkCard.withOpacity(0.7),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: Colors.white.withOpacity(0.08),
            width: 1.5,
          ),
        ),
      ),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.9),
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.6),
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: cyanAccent,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
    );
  }

  // Refined Premium Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.light(
        primary: purpleAccent,
        secondary: cyanAccent,
        surface: lightSurface,
        background: lightBg,
        error: Colors.redAccent,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
      ),
      cardTheme: CardThemeData(
        color: lightCard.withOpacity(0.7),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: Colors.black.withOpacity(0.04),
            width: 1.5,
          ),
        ),
      ),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.black87.withOpacity(0.9),
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.black87.withOpacity(0.6),
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: purpleAccent,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
    );
  }
}
