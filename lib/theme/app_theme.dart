import 'package:flutter/material.dart';

class AppTheme {
  static const Color bg = Color(0xFF0D1B16);
  static const Color surface = Color(0xFF152922);
  static const Color card = Color(0xFF1C352C);
  static const Color green = Color(0xFF1E6F50);
  static const Color mint = Color(0xFF4FD1A5);
  static const Color muted = Color(0xFF9FB3AA);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: mint,
          secondary: green,
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      );
}
