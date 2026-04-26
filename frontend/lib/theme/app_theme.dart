import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF16161E);
  static const Color surfaceLight = Color(0xFF1E1E2A);
  static const Color accent = Color(0xFFFA2D48);
  static const Color accentGlow = Color(0x66FA2D48);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E9A);
  static const Color focusBorder = Color(0xFFFA2D48);
  static const Color menuActiveBackground = Color(0xFF1C1C2E);

  static const List<Color> coverColors = [
    Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFF8B5CF6),
    Color(0xFF14B8A6), Color(0xFFF59E0B), Color(0xFF3B82F6),
  ];

  static const String fontFamily = 'Roboto';

  static const TextStyle albumTitle = TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary);
  static const TextStyle albumArtist = TextStyle(fontSize: 13, color: textSecondary);
  static const TextStyle headerTitle = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: textPrimary);
  static const TextStyle menuItem = TextStyle(fontSize: 18, color: textSecondary);
  static const TextStyle menuItemActive = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary);

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    fontFamily: fontFamily,
  );

  static const double menuWidth = 220;
  static const double cardBorderRadius = 12;
  static const double focusScaleFactor = 1.05;
  static const Duration focusAnimationDuration = Duration(milliseconds: 200);
}
