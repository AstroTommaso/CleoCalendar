import 'package:flutter/material.dart';

class AppTheme {
  // Palette colori
  static const Color pinkDark = Color(0xFFD6487A);
  static const Color peach = Color(0xFFE59F89);
  static const Color pinkLight = Color(0xFFE879DB);
  static const Color blueDark = Color(0xFF7583C9);
  static const Color blueLight = Color(0xFF75D1E3);
  static const Color beige = Color(0xFFDACCC7);

  static const List<Color> palette = [
    pinkDark,
    peach,
    pinkLight,
    blueDark,
    blueLight,
    beige,
  ];

  // Tema principale
  static ThemeData theme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: pinkDark,
      primary: pinkDark,
      secondary: blueLight,
      surface: Colors.white,
      background: beige,
      error: Colors.red,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: pinkDark,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 2,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: peach,
      foregroundColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: blueDark,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: pinkLight,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}
