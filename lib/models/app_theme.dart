import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'task_model.dart';

class AppTheme {
  // Cosmic Journal Theme Colors
  static const Color bgDark = Color(0xFF020B18); // Deep space navy
  static const Color surface = Color(0xFF071428);
  static const Color cardBg = Color(0x12FFFFFF); // rgba(255,255,255,0.07)

  static const Color primary = Color(0xFFF4C842); // Warm gold
  static const Color secondary = Color(0xFFE8D5B7); // Parchment white
  static const Color highlight = Color(0xFFA78BFA); // Soft violet

  static const Color textPrimary = Color(0xFFF0EAD6); // Warm off-white
  static const Color textMuted = Color(0xFF8892A4);
  static const Color textDim = Color(0x55F0EAD6);

  // Storm Mode Palette
  static const Color stormCrimson = Color(0xFF991B1B);
  static const Color stormPurple = Color(0xFF4C1D95);
  static const Color stormElectric = Color(0xFF22D3EE);

  // Progress Ring colors
  static const Color purple = Color(0xFFA78BFA);
  static const Color pink = Color(0xFFF472B6);
  static const Color blue = Color(0xFF60A5FA);

  // Typography
  static TextStyle get headerStyle => GoogleFonts.playfairDisplay(
        color: textPrimary,
      );

  static TextStyle get bodyStyle => GoogleFonts.dmSans(
        color: textPrimary,
      );

  // Dynamic color based on tone
  static Color accentForTone(ToneMode tone) {
    switch (tone) {
      case ToneMode.supportive:
        return secondary;
      case ToneMode.strict:
        return primary;
      case ToneMode.brutal:
        return const Color(0xFFF87171); // Soft red for brutal
      case ToneMode.predict:
        return highlight;
      case ToneMode.storm:
        return stormElectric;
    }
  }

  // Priority colors for Constellation map
  static Color priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return primary;
      case 'medium':
        return secondary;
      case 'low':
        return highlight;
      default:
        return textMuted;
    }
  }

  static Color priorityBg(String priority) {
    return priorityColor(priority).withValues(alpha: 0.15);
  }

  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDark,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: secondary,
          surface: surface,
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.playfairDisplay(color: textPrimary),
          displayMedium: GoogleFonts.playfairDisplay(color: textPrimary),
          displaySmall: GoogleFonts.playfairDisplay(color: textPrimary),
          headlineLarge: GoogleFonts.playfairDisplay(color: textPrimary),
          headlineMedium: GoogleFonts.playfairDisplay(color: textPrimary),
          headlineSmall: GoogleFonts.playfairDisplay(color: textPrimary),
          titleLarge: GoogleFonts.playfairDisplay(color: textPrimary),
          titleMedium: GoogleFonts.dmSans(color: textPrimary),
          titleSmall: GoogleFonts.dmSans(color: textPrimary),
          bodyLarge: GoogleFonts.dmSans(color: textPrimary),
          bodyMedium: GoogleFonts.dmSans(color: textPrimary),
          bodySmall: GoogleFonts.dmSans(color: textMuted),
          labelLarge: GoogleFonts.dmSans(color: textPrimary),
          labelMedium: GoogleFonts.dmSans(color: textMuted),
          labelSmall: GoogleFonts.dmSans(color: textDim),
        ),
      );
}
