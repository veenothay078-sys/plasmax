import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: const Color(0xFFFF5252),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFFF5252),
    primary: const Color(0xFFFF5252),
    secondary: const Color(0xFF2196F3),
    background: Colors.grey,
    surface: Colors.white,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onBackground: Colors.black87,
    onSurface: Colors.black87,
  ),
  fontFamily: 'system',
  useMaterial3: true,
  textTheme: const TextTheme(
    displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'system'),
    displayMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'system'),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87, fontFamily: 'system'),
    bodyLarge: TextStyle(fontSize: 16, color: Colors.black87, fontFamily: 'system'),
    bodyMedium: TextStyle(fontSize: 14, color: Colors.black54, fontFamily: 'system'),
    labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'system'),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFFF5252),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      elevation: 2,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFFF5252), width: 2),
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    labelStyle: TextStyle(color: Colors.black54),
    floatingLabelStyle: TextStyle(color: Color(0xFFFF5252)),
    contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
  ),
  cardTheme: CardThemeData(
    elevation: 3,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
    color: Colors.white,
  ),
  chipTheme: ChipThemeData(
    backgroundColor: Colors.grey,
    labelStyle: TextStyle(color: Colors.black87),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: const Color(0xFFFF5252),
    elevation: 2,
    iconTheme: const IconThemeData(color: Colors.white),
    titleTextStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
  ),
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primarySwatch: Colors.red,
  scaffoldBackgroundColor: Colors.black,
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.black,
    foregroundColor: Colors.white,
  ),
);

