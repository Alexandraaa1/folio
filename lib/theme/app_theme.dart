import 'package:flutter/material.dart';

const ink = Color(0xff242424);
const muted = Color(0xff696969);
const line = Color(0xffdcdcdc);
const cover = Color(0xffe6e4e0);
const accent = Color(0xff292929);
// Здесь меняются цвета, шрифт и оформление всех кнопок.
final appTheme = ThemeData(
  fontFamily: 'Inter',
  scaffoldBackgroundColor: const Color(0xfff8f8f8),
  colorScheme: const ColorScheme.light(
    primary: accent,
    onSurface: ink,
    surface: Colors.white,
    outline: muted,
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: 14, color: muted),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);
