import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.light(
    surface: const Color(0xFFF9FAFB), // très léger, presque blanc
    primary: const Color(0xFF7C3AED), // même violet que le dark mode
    secondary: const Color(0xFF6B7280), // gris pour textes/éléments secondaires
    tertiary: const Color(0xFF9333EA), // violet un peu plus vif pour rares accents
    inversePrimary: const Color(0xFF111827),
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: const Color(0xFF111827),
  ),
  scaffoldBackgroundColor: const Color(0xFFF9FAFB),

  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFF9FAFB),

    foregroundColor: Color(0xFF111827),
    elevation: 0,
    centerTitle: true,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF7C3AED),

      foregroundColor: Colors.white,
      elevation: 2,
      shadowColor: const Color(0xFF7C3AED).withOpacity(0.25),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFF6B7280),

      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 2),

    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),

    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
  cardTheme: CardThemeData(
    elevation: 1,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    color: Colors.white,
  ),
);