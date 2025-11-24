import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212),
    // Added Segoe UI for native Windows font rendering
    fontFamily: 'Segoe UI',
    colorScheme: const ColorScheme.dark(
        primary: Color(0xFF007ACC),
        surface: Color(0xFF252526)
    ),
  );
}