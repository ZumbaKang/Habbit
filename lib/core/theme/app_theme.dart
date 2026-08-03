import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HabbitColors {
  static const Color meadowDeep = Color(0xFF1F4D3A);
  static const Color meadow = Color(0xFF3A7A5C);
  static const Color meadowSoft = Color(0xFF6FA88A);
  static const Color mist = Color(0xFFE8F2EA);
  static const Color leafWash = Color(0xFFD5E8D8);
  static const Color carrot = Color(0xFFE87A2E);
  static const Color carrotDeep = Color(0xFFC45A18);
  static const Color cream = Color(0xFFF7FBF6);
  static const Color ink = Color(0xFF1A2E24);
  static const Color inkMuted = Color(0xFF5A7264);
  static const Color rabbitFur = Color(0xFFF2EDE6);
  static const Color rabbitAccent = Color(0xFFE8C4B8);
}

class AppTheme {
  static ThemeData get light {
    final display = GoogleFonts.fraunces(
      fontWeight: FontWeight.w700,
      color: HabbitColors.ink,
    );
    final body = GoogleFonts.nunito(
      color: HabbitColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: HabbitColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: HabbitColors.meadow,
        primary: HabbitColors.meadowDeep,
        secondary: HabbitColors.carrot,
        surface: HabbitColors.cream,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: HabbitColors.ink,
      ),
      textTheme: TextTheme(
        displayLarge: display.copyWith(fontSize: 48, height: 1.05),
        displayMedium: display.copyWith(fontSize: 36, height: 1.1),
        headlineLarge: display.copyWith(fontSize: 28),
        headlineMedium: display.copyWith(fontSize: 22),
        titleLarge: body.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
        titleMedium: body.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
        bodyLarge: body.copyWith(fontSize: 16, height: 1.4),
        bodyMedium: body.copyWith(fontSize: 14, height: 1.4),
        labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: display.copyWith(fontSize: 24),
        foregroundColor: HabbitColors.ink,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: HabbitColors.carrot,
        foregroundColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HabbitColors.meadowDeep,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: body.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.72),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: HabbitColors.meadowSoft.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: HabbitColors.meadowSoft.withValues(alpha: 0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HabbitColors.meadowDeep, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: HabbitColors.mist.withValues(alpha: 0.92),
        indicatorColor: HabbitColors.leafWash,
        labelTextStyle: WidgetStatePropertyAll(
          body.copyWith(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
