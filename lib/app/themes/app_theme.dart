import 'package:flutter/material.dart';

class AppTheme {
  // --- COLORS ---
  static const Color _lightPrimary = Color(0xFF6C25FF);
  static const Color _lightScaffoldBackground = Colors.white;
  static const Color _lightAppBarBackground = Colors.white;
  static const Color _lightTextFieldFill = Color(0xFFF5F6FA);
  static const Color _lightPrimaryText = Colors.black;
  static const Color _lightSecondaryText = Color(0xFF575757);
  static const Color _lightIconColor = Color(0xFF8A8A8E);

  static const Color _darkPrimary = Color(0xFF8B5CFF);
  static const Color _darkScaffoldBackground = Color(0xFF121212);
  static const Color _darkAppBarBackground = Color(0xFF121212);
  static const Color _darkTextFieldFill = Color(0xFF1E1E1E);
  static const Color _darkPrimaryText = Colors.white;
  static const Color _darkSecondaryText = Color(0xFFAAAAAA);
  static const Color _darkIconColor = Color(0xFFAAAAAA);

  // --- FONT FAMILY ---
  static const String _fontFamily = 'SourceSansPro';

  // --- TEXT THEMES ---
  static final TextTheme _lightTextTheme = TextTheme(
    headlineSmall: TextStyle(
      fontWeight: FontWeight.bold,
      color: _lightPrimaryText,
      fontFamily: _fontFamily,
    ),
    titleMedium: TextStyle(
      color: _lightSecondaryText,
      fontFamily: _fontFamily,
      fontWeight: FontWeight.w600,
    ),
    bodyMedium: TextStyle(color: _lightSecondaryText, fontFamily: _fontFamily),
    labelLarge: TextStyle(
      fontSize: 18, // ⭐️ INCREASED (was 16)
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: _fontFamily,
    ),
  );

  static final TextTheme _darkTextTheme = TextTheme(
    headlineSmall: TextStyle(
      fontWeight: FontWeight.bold,
      color: _darkPrimaryText,
      fontFamily: _fontFamily,
    ),
    titleMedium: TextStyle(
      color: _darkSecondaryText,
      fontFamily: _fontFamily,
      fontWeight: FontWeight.w600,
    ),
    bodyMedium: TextStyle(color: _darkSecondaryText, fontFamily: _fontFamily),
    labelLarge: TextStyle(
      fontSize: 18, // ⭐️ INCREASED (was 16)
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: _fontFamily,
    ),
  );

  // --- LIGHT THEME ---
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: _lightScaffoldBackground,
    primaryColor: _lightPrimary,
    textTheme: _lightTextTheme,
    colorScheme: ColorScheme.light(
      primary: _lightPrimary,
      onPrimary: Colors.white,
      secondary: _lightPrimary,
      onSecondary: Colors.white,
      surface: _lightScaffoldBackground,
      onSurface: _lightPrimaryText,
      error: Colors.red.shade700,
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _lightAppBarBackground,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: _lightPrimaryText),
      titleTextStyle: TextStyle(
        color: _lightPrimaryText,
        fontWeight: FontWeight.bold,
        fontSize: 24,
        fontFamily: _fontFamily,
      ),
    ),
    iconTheme: const IconThemeData(color: _lightPrimary, size: 48),
    
    // --- INPUTS ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightTextFieldFill,
      prefixIconColor: _lightIconColor,
      suffixIconColor: _lightIconColor,
      hintStyle: const TextStyle(
        color: Color.fromARGB(255, 37, 30, 30),
        fontFamily: _fontFamily,
        fontSize: 16, // ⭐️ INCREASED (was 15)
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _lightPrimary, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    
    // --- BUTTONS ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 18, // ⭐️ INCREASED (was 16)
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _lightPrimary,
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontFamily: _fontFamily,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _lightScaffoldBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: _lightPrimaryText,
        fontSize: 20,
        fontFamily: _fontFamily,
      ),
      contentTextStyle: TextStyle(
        color: _lightSecondaryText,
        fontSize: 16,
        fontFamily: _fontFamily,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF333333),
      contentTextStyle: _lightTextTheme.bodyMedium?.copyWith(
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
      elevation: 4,
    ),
  );

  // --- DARK THEME ---
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: _darkScaffoldBackground,
    primaryColor: _darkPrimary,
    textTheme: _darkTextTheme,
    colorScheme: ColorScheme.dark(
      primary: _darkPrimary,
      onPrimary: Colors.white,
      secondary: _darkPrimary,
      onSecondary: Colors.white,
      surface: _darkTextFieldFill,
      onSurface: _darkPrimaryText,
      error: Colors.red.shade400,
      onError: Colors.black,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _darkAppBarBackground,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: _darkPrimaryText),
      titleTextStyle: TextStyle(
        color: _darkPrimaryText,
        fontWeight: FontWeight.bold,
        fontSize: 24,
        fontFamily: _fontFamily,
      ),
    ),
    iconTheme: const IconThemeData(color: _darkPrimary, size: 48),
    
    // --- INPUTS ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkTextFieldFill,
      prefixIconColor: _darkIconColor,
      suffixIconColor: _darkIconColor,
      hintStyle: const TextStyle(
        color: Color.fromARGB(255, 255, 252, 252),
        fontFamily: _fontFamily,
        fontSize: 16, // ⭐️ INCREASED (was 15)
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _darkPrimary, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    
    // --- BUTTONS ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 18, // ⭐️ INCREASED (was 16)
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _darkPrimary,
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontFamily: _fontFamily,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _darkTextFieldFill,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: _darkPrimaryText,
        fontSize: 20,
        fontFamily: _fontFamily,
      ),
      contentTextStyle: TextStyle(
        color: _darkSecondaryText,
        fontSize: 16,
        fontFamily: _fontFamily,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFFECECEC),
      contentTextStyle: _darkTextTheme.bodyMedium?.copyWith(
        color: Colors.black87,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
      elevation: 4,
    ),
  );
}



