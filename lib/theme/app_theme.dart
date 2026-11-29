import 'package:flutter/material.dart';

class AppTheme {
  static const bg = Color(0xFF101815);
  static const surface = Color(0xFF1A2620);
  static const green = Color(0xFF1E8A62);
  static const mint = Color(0xFF9BE2BD);
  static const muted = Color(0xFF9BAAA1);

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: green, secondary: mint, surface: surface,
      onPrimary: Colors.white, onSurface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(backgroundColor: bg, elevation: 0),
    cardTheme: CardThemeData(color: surface, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF17211C),
      indicatorColor: green.withOpacity(.25),
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70, height: 1.45),
    ),
    useMaterial3: true,
  );
}
