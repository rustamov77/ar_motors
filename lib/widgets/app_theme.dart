import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Dark ──────────────────────────────────────────
  static const Color darkBg             = Color(0xFF0A0A0F);
  static const Color darkSurface        = Color(0xFF14141E);
  static const Color darkCard           = Color(0xFF1C1C2A);
  static const Color darkBorder         = Color(0xFF2A2A3A);
  static const Color darkTextPrimary    = Color(0xFFF5F5F5);
  static const Color darkTextSecondary  = Color(0xFF8A8A9A);
  static const Color darkTextMuted      = Color(0xFF4A4A5A);

  // ── Light ─────────────────────────────────────────
  static const Color lightBg            = Color(0xFFF8F7F2);
  static const Color lightSurface       = Color(0xFFFFFFFF);
  static const Color lightCard          = Color(0xFFF0EEE6);
  static const Color lightBorder        = Color(0xFFDDDAD0);
  static const Color lightTextPrimary   = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF6B6B6B);
  static const Color lightTextMuted     = Color(0xFFAAAAAA);

  // ── Shared ────────────────────────────────────────
  static const Color accent     = Color(0xFFE8B84B);
  static const Color accentDark = Color(0xFFB8902A);
  static const Color success    = Color(0xFF2ECC71);
  static const Color error      = Color(0xFFE74C3C);

  // ── Builders ──────────────────────────────────────
  static ThemeData dark()  => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final bg            = isDark ? darkBg            : lightBg;
    final surface       = isDark ? darkSurface        : lightSurface;
    final card          = isDark ? darkCard           : lightCard;
    final border        = isDark ? darkBorder         : lightBorder;
    final textPrimary   = isDark ? darkTextPrimary    : lightTextPrimary;
    final textSecondary = isDark ? darkTextSecondary  : lightTextSecondary;
    final textMuted     = isDark ? darkTextMuted      : lightTextMuted;

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accent,
        onPrimary: bg,
        secondary: accentDark,
        onSecondary: bg,
        surface: surface,
        onSurface: textPrimary,
        surfaceContainerLowest: bg,
        error: error,
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.manropeTextTheme().apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ).copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          color: textPrimary, fontWeight: FontWeight.w700,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          color: textPrimary, fontWeight: FontWeight.w600,
        ),
        titleLarge: GoogleFonts.manrope(
          color: textPrimary, fontWeight: FontWeight.w700, fontSize: 20,
        ),
        titleMedium: GoogleFonts.manrope(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 16,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: textPrimary, fontSize: 22, fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: isDark ? 0 : 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: TextStyle(color: textMuted),
        labelStyle: TextStyle(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: bg,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.manrope(
            fontWeight: FontWeight.w700, fontSize: 15,
          ),
        ),
      ),
      dividerColor: border,
      shadowColor: isDark
          ? Colors.black.withValues(alpha: 0.4)
          : Colors.black.withValues(alpha: 0.1),
      useMaterial3: true,
    );
  }
}