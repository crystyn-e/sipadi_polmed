import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkPurple = Color(0xFF190019);
  static const Color deepPurple = Color(0xFF2B124C);
  static const Color mediumPurple = Color(0xFF522B5B);
  static const Color mauve = Color(0xFF854F6C);
  static const Color softPink = Color(0xFFDFB6B2);
  static const Color cream = Color(0xFFFBE4D8);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: deepPurple,
    scaffoldBackgroundColor: cream,
    colorScheme: const ColorScheme.light(
      primary: deepPurple,
      secondary: mauve,
      tertiary: softPink,
      surface: Colors.white,
    ),
  );
}
