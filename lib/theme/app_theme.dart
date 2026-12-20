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
  splashFactory: NoSplash.splashFactory,
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xff1d1d1f),
      foregroundColor: Colors.white,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
      textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 15),
      shape: const StadiumBorder(),
      animationDuration: const Duration(milliseconds: 180),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      backgroundColor: const Color(0xffebebef),
      foregroundColor: ink,
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
      shape: const StadiumBorder(),
      animationDuration: const Duration(milliseconds: 180),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      shape: const StadiumBorder(),
      foregroundColor: ink,
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xfff1f1f4),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: ink, width: 1.4),
    ),
  ),
);
