import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF369C62);
  static const Color primaryDark = Color(0xFF266E45);
  static const Color primaryLight = Color(0xFF4DB87A);
  static const Color primarySurface = Color(0xFFE8F5ED);
  static const Color primaryFaint = Color(0xFFF2FAF5);

  static const Color secondary = Color(0xFF1B2B3A);
  static const Color accent = Color(0xFF1ABC9C);
  static const Color accentSurface = Color(0xFFE8FBF6);

  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);
  static const Color infoSurface = Color(0xFFEBF5FB);

  static const Color textDark = Color(0xFF1A1D26);
  static const Color textBody = Color(0xFF4A5568);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textHint = Color(0xFFBEC5CF);

  static const Color surface = Color(0xFFF7F9FA);
  static const Color card = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFEEF0F2);
  static const Color inputBg = Color(0xFFF4F6F8);

  static const Color water = Color(0xFF5DADE2);
  static const Color waterSurface = Color(0xFFEBF5FB);

  static const Color streakBronze = Color(0xFFCD7F32);
  static const Color streakSilver = Color(0xFFC0C0C0);
  static const Color streakGold = Color(0xFFFFD700);

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static TextTheme _textTheme(Brightness brightness) {
    final base = GoogleFonts.plusJakartaSansTextTheme();
    return base.copyWith(
      headlineLarge: base.headlineLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
      headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w500),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.6),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.5),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.3),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: surface,
      textTheme: _textTheme(Brightness.light),
      colorScheme: const ColorScheme.light(
        primary: primary, onPrimary: Colors.white,
        secondary: secondary, onSecondary: Colors.white,
        tertiary: accent, surface: card, onSurface: textDark,
        error: error, onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false, elevation: 0, scrolledUnderElevation: 0.5,
        backgroundColor: card, foregroundColor: textDark, surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: textDark),
      ),
      cardTheme: CardThemeData(
        elevation: 0, color: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: divider.withOpacity(0.7), width: 1)),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: primary, foregroundColor: Colors.white, elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: primary, side: const BorderSide(color: primary, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
      )),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600),
      )),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusMd), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusMd), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: error)),
        labelStyle: GoogleFonts.plusJakartaSans(color: textMuted, fontSize: 14),
        hintStyle: GoogleFonts.plusJakartaSans(color: textHint, fontSize: 14),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary, foregroundColor: Colors.white,
        elevation: 3, shape: CircleBorder(), sizeConstraints: BoxConstraints.tightFor(width: 60, height: 60),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card, selectedItemColor: primary, unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed, elevation: 0,
        selectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 11),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaryFaint, selectedColor: primarySurface,
        labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none, showCheckmark: false,
      ),
      dividerColor: divider,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusXl)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
    );
  }
}
