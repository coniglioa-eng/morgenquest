import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MorningColors {
  static const bg = Color(0xFFFBF7F0);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF3ECE1);
  static const border = Color(0xFFE6DDD0);
  static const text = Color(0xFF2A231E);
  static const muted = Color(0xFF6E6259);
  static const accent = Color(0xFFD96B43);
  static const sage = Color(0xFF5E7A68);
  static const sageSoft = Color(0xFFEAF0EC);

  static const darkBg = Color(0xFF161311);
  static const darkSurface = Color(0xFF221D1A);
  static const darkSurfaceAlt = Color(0xFF2C2622);
  static const darkBorder = Color(0xFF38302A);
  static const darkText = Color(0xFFF4EDE4);
  static const darkMuted = Color(0xFFA89B90);
  static const darkAccent = Color(0xFFE88D67);
}

ThemeData buildLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: MorningColors.bg,
    colorScheme: const ColorScheme.light(
      primary: MorningColors.accent,
      secondary: MorningColors.sage,
      surface: MorningColors.surface,
      onSurface: MorningColors.text,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: MorningColors.text,
      displayColor: MorningColors.text,
    ),
    cardTheme: CardThemeData(
      color: MorningColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: MorningColors.border),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: MorningColors.bg,
      foregroundColor: MorningColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

ThemeData buildDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: MorningColors.darkBg,
    colorScheme: const ColorScheme.dark(
      primary: MorningColors.darkAccent,
      secondary: MorningColors.sage,
      surface: MorningColors.darkSurface,
      onSurface: MorningColors.darkText,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: MorningColors.darkText,
      displayColor: MorningColors.darkText,
    ),
    cardTheme: CardThemeData(
      color: MorningColors.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: MorningColors.darkBorder),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: MorningColors.darkBg,
      foregroundColor: MorningColors.darkText,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
