import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CyberTheme {
  // Premium Light Mode Palette (inspired by modern fitness and health apps)
  static const Color background = Color(0xFFF8FAFC); // Very Clean Off-White
  static const Color surface = Color(0xFFFFFFFF);    // Pure White Card
  static const Color surfaceLighter = Color(0xFFEFF6FF); // Light Slate/Blue accent surface
  
  static const Color neonBlue = Color(0xFF2563EB);  // Faction A: Tech Cobalt Blue
  static const Color neonPink = Color(0xFFEA580C);  // Faction B: Sunset Coral Orange (replaces pink)
  static const Color neutral = Color(0xFF64748B);   // Unclaimed: Matte Slate Gray
  
  static const Color neonGreen = Color(0xFF059669); // Active Scouting / Success Mint Emerald (high contrast)
  static const Color neonYellow = Color(0xFFD97706); // Amber / Gold
  static const Color neonRed = Color(0xFFDC2626);    // Stop scouting / Alert Red
  
  static const Color textPrimary = Color(0xFF0F172A); // Deep Slate (Almost Black)
  static const Color textSecondary = Color(0xFF475569); // Cool Gray
  
  // Custom Box Decorations for Professional styling
  static BoxDecoration cyberpunkCard({
    Color borderColor = const Color(0xFFE2E8F0),
    double borderWidth = 1.0,
    double borderRadius = 16.0,
    bool glow = false,
    Color glowColor = Colors.transparent,
  }) {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: glow
          ? [
              BoxShadow(
                color: glowColor.withOpacity(0.12),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  static BoxDecoration glassmorphic({
    double borderRadius = 16.0,
    Color color = Colors.white,
  }) {
    return BoxDecoration(
      color: color.withOpacity(0.85),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: Colors.black.withOpacity(0.06), width: 1.0),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 8,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  // Gradient Backgrounds
  static LinearGradient factionAGradient = const LinearGradient(
    colors: [neonBlue, Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient factionBGradient = const LinearGradient(
    colors: [neonPink, Color(0xFFC2410C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient neutralGradient = const LinearGradient(
    colors: [neutral, Color(0xFF475569)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // App ThemeData (Light Mode)
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: neonBlue,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: neonBlue,
        secondary: neonPink,
        surface: surface,
        background: background,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          letterSpacing: 0.5,
        ),
        displayMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          letterSpacing: 0.2,
        ),
        displaySmall: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: textSecondary,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          color: textSecondary.withOpacity(0.8),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: neonBlue,
        unselectedItemColor: textSecondary,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        unselectedLabelStyle: TextStyle(fontSize: 10),
      ),
    );
  }
}
