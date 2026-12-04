import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF176B61);
  static const Color secondaryColor = Color(0xFF36A58E);
  static const Color blueAccentColor = Color(0xFF4B72D8);
  static const Color purpleAccentColor = Color(0xFF8061C9);
  static const Color orangeAccentColor = Color(0xFFE8845A);
  static const Color amberAccentColor = Color(0xFFD99C35);
  static const List<Color> accentPalette = [
    primaryColor,
    blueAccentColor,
    orangeAccentColor,
    purpleAccentColor,
    secondaryColor,
  ];
  static const Color darkColor = Color(0xFF142D32);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF183237);
  static const Color mutedColor = Color(0xFF7C9292);

  static Color travelAccentFor(String content) {
    final words = content.toLowerCase().split(RegExp(r'[^a-z0-9]+')).toSet();
    bool containsAny(Iterable<String> terms) =>
        terms.any((term) => words.contains(term));

    if (containsAny(['mountain', 'mountains', 'hill', 'hills'])) {
      return purpleAccentColor;
    }
    if (containsAny(['beach', 'beaches', 'ocean', 'sea', 'coast', 'coastal'])) {
      return blueAccentColor;
    }
    if (containsAny([
      'culture',
      'temple',
      'temples',
      'heritage',
      'spiritual',
    ])) {
      return amberAccentColor;
    }
    if (containsAny(['adventure', 'trek', 'trekking', 'wildlife', 'safari'])) {
      return orangeAccentColor;
    }
    if (containsAny([
      'nature',
      'forest',
      'forests',
      'waterfall',
      'waterfalls',
      'peaceful',
      'scenic',
    ])) {
      return secondaryColor;
    }
    if (containsAny(['all', 'explore'])) {
      return purpleAccentColor;
    }

    return blueAccentColor;
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: purpleAccentColor,
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: purpleAccentColor),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: blueAccentColor,
          side: const BorderSide(color: Color(0xFFCCD7F4)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFECE7F8),
        side: const BorderSide(color: Color(0xFFE0DBED)),
        labelStyle: const TextStyle(color: textColor),
        secondaryLabelStyle: const TextStyle(color: purpleAccentColor),
        checkmarkColor: purpleAccentColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        indicatorColor: Color(0xFFECE7F8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
