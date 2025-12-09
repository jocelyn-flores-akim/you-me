import 'package:flutter/material.dart';

ThemeData darKMode = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.dark(
    primary: const Color(0xFF7C3AED), // violet principal
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFF4C1D95), // violet plus sombre
    onPrimaryContainer: const Color(0xFFEDE9FE),
    secondary: const Color(0xFF6B7280), // gris pour éléments secondaires
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFF374151),
    onSecondaryContainer: const Color(0xFFE5E7EB),
    tertiary: const Color(0xFF9333EA), // accent violet plus vif, utilisé rarement
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFF581C87),
    onTertiaryContainer: const Color(0xFFF3E8FF),
    surface: const Color(0xFF050509), // presque noir
    onSurface: Colors.white,
    surfaceDim: const Color(0xFF050509),
    surfaceBright: const Color(0xFF111827),
    outline: const Color(0xFF4B5563),
    outlineVariant: const Color(0xFF374151),
    error: const Color(0xFFEF4444),
    onError: Colors.white,
    errorContainer: const Color(0xFF7F1D1D),
    onErrorContainer: const Color(0xFFFEE2E2),
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: const Color(0xFF050509),
    foregroundColor: Colors.white,

    elevation: 0,
    centerTitle: true,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF7C3AED),
      foregroundColor: Colors.white,

      elevation: 4,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: const Color(0xFF7C3AED),

      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF7C3AED),
      side: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),

      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF050509),

    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF374151)),

    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF374151), width: 1.5),

    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),

    ),
    hintStyle: const TextStyle(color: Color(0xFF8B8B8B)),
    labelStyle: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.w500),

    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFEF5350), width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFEF5350), width: 2),
    ),
  ),
  cardTheme: CardThemeData(
    color: const Color(0xFF050509),

    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    margin: const EdgeInsets.all(0),
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: const Color(0xFF7C3AED),
    foregroundColor: Colors.white,

    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: const Color(0xFF050509),
    selectedColor: const Color(0xFF7C3AED),
    disabledColor: const Color(0xFF374151),

    labelStyle: const TextStyle(color: Colors.white),
    secondaryLabelStyle: const TextStyle(color: Colors.white),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: const Color(0xFF020617),
    elevation: 8,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: const Color(0xFF2A2A2A),
    contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    elevation: 6,
  ),
);