import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color kDeepNavy = Color(0xFF0A2342);
const Color kBlue = Color(0xFF1F5AA6);
const Color kTeal = Color(0xFF0F766E);
const Color kSand = Color(0xFFE8E0D6);

ThemeData appTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: kBlue,
      primary: kBlue,
      secondary: kTeal,
      background: Colors.white,
    ),
    useMaterial3: true,
  );

  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).copyWith(
      headlineLarge: GoogleFonts.merriweather(fontWeight: FontWeight.w700, color: kDeepNavy),
      headlineMedium: GoogleFonts.merriweather(fontWeight: FontWeight.w700, color: kDeepNavy),
      titleLarge: GoogleFonts.nunito(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: GoogleFonts.merriweather(fontSize: 20, fontWeight: FontWeight.w700, color: kDeepNavy),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
