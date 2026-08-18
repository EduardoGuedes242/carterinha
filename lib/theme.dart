import 'package:flutter/material.dart';

/// Paleta de cores inspirada na identidade visual (vermelho MULTIVIX).
const Color kBrandRed = Color(0xFFA5100F);
const Color kBrandRedDark = Color(0xFF8C0D0C);
const Color kBrandRedLight = Color(0xFFC62828);
const Color kCardGray = Color(0xFFE4E4E4);
const Color kBoxGray = Color(0xFF9E9E9E);
const Color kScaffoldBg = Color(0xFFF4F4F4);
const Color kLabelGray = Color(0xFF8A8A8A);

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kBrandRed,
      primary: kBrandRed,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: kScaffoldBg,
    fontFamily: 'Roboto',
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: kBrandRed,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kBrandRed, width: 1.6),
      ),
      labelStyle: const TextStyle(color: kLabelGray),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kBrandRed,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
