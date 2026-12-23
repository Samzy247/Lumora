import 'package:flutter/material.dart';

class LumoraColors {
  static const primary = Color(0xFF1BA97F); // action green (from the approved UI)
  static const brand = Color(0xFF0A5C2E); // logo dark green
  static const mint = Color(0xFFE6F6EE);
  static const mintStrong = Color(0xFFCFEEDE);
  static const background = Color(0xFFF6F9F7);
  static const text = Color(0xFF1F2D2A);
  static const muted = Color(0xFF6B7A75);
  static const error = Color(0xFFD64545);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: LumoraColors.primary,
    primary: LumoraColors.primary,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: LumoraColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: LumoraColors.text,
      centerTitle: true,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: LumoraColors.text),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: LumoraColors.text),
      bodyMedium: TextStyle(fontSize: 15, color: LumoraColors.text),
      bodySmall: TextStyle(fontSize: 13, color: LumoraColors.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LumoraColors.mintStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LumoraColors.mintStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LumoraColors.primary, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LumoraColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
