import 'package:flutter/material.dart';

class AppTheme {
  // --- PRIVATE CONSTANTS ---

  // --- Light Theme Colors ---
  static const Color _lightPrimary = Color(0xFF6C25FF);
  static const Color _lightScaffoldBackground = Colors.white;
  static const Color _lightAppBarBackground = Colors.white;
  static const Color _lightTextFieldFill = Color(0xFFF5F6FA);
  static const Color _lightPrimaryText = Colors.black;
  static const Color _lightSecondaryText = Color(0xFF575757); // A solid grey
  static const Color _lightIconColor = Color(0xFF8A8A8E); // For form icons

  // --- Dark Theme Colors ---
  static const Color _darkPrimary = Color(0xFF8B5CFF); // A slightly brighter purple
  static const Color _darkScaffoldBackground = Color(0xFF121212);
  static const Color _darkAppBarBackground = Color(0xFF121212);
  static const Color _darkTextFieldFill = Color(0xFF1E1E1E); // Dark surface
  static const Color _darkPrimaryText = Colors.white;
  static const Color _darkSecondaryText = Color(0xFFAAAAAA); // Light grey
  static const Color _darkIconColor = Color(0xFFAAAAAA);

  // --- Text Styles ---
  static const String _fontFamily = 'OpenSans';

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
    bodyMedium: TextStyle(
      color: _lightSecondaryText,
      fontFamily: _fontFamily,
    ),
    labelLarge: TextStyle(
      // For button text
      fontSize: 16,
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
    bodyMedium: TextStyle(
      color: _darkSecondaryText,
      fontFamily: _fontFamily,
    ),
    labelLarge: TextStyle(
      // For button text
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: _fontFamily,
    ),
  );

  // --- PUBLIC THEMES ---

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
      background: _lightScaffoldBackground,
      onBackground: _lightPrimaryText,
      surface: _lightScaffoldBackground,
      onSurface: _lightPrimaryText,
      error: Colors.red.shade700,
      onError: Colors.white,
    ),

    // --- AppBar Theme ---
    appBarTheme: const AppBarTheme(
      backgroundColor: _lightAppBarBackground,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: _lightPrimaryText), // For back arrows
      titleTextStyle: TextStyle(
        color: _lightPrimaryText,
        fontWeight: FontWeight.bold,
        fontSize: 24,
        fontFamily: _fontFamily,
      ),
    ),

    // --- Icon Theme (for logo) ---
    iconTheme: const IconThemeData(
      color: _lightPrimary,
      size: 48,
    ),

    // --- Input Decoration Theme (Text Fields) ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightTextFieldFill,
      prefixIconColor: _lightIconColor,
      suffixIconColor: _lightIconColor,
      hintStyle: TextStyle(color: Color.fromARGB(255, 37, 30, 30),),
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

    // --- Button Themes ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
        textStyle: _lightTextTheme.labelLarge,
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

    // --- Dialog Theme ---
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
      backgroundColor: const Color(0xFF333333), // Dark, charcoal color
      contentTextStyle: _lightTextTheme.bodyMedium?.copyWith(
        color: Colors.white, // Light text on dark background
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      behavior: SnackBarBehavior.floating, // Floating, rounded
     
      elevation: 4,
    ),

  );

  // --- --- --- --- ---
  // --- DARK THEME ---
  // --- --- --- --- ---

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
      background: _darkScaffoldBackground,
      onBackground: _darkPrimaryText,
      surface: _darkTextFieldFill, // Dark surfaces for cards/dialogs
      onSurface: _darkPrimaryText,
      error: Colors.red.shade400,
      onError: Colors.black,
    ),

    // --- AppBar Theme ---
    appBarTheme: const AppBarTheme(
      backgroundColor: _darkAppBarBackground,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: _darkPrimaryText), // For back arrows
      titleTextStyle: TextStyle(
        color: _darkPrimaryText,
        fontWeight: FontWeight.bold,
        fontSize: 24,
        fontFamily: _fontFamily,
      ),
    ),

    // --- Icon Theme (for logo) ---
    iconTheme: const IconThemeData(
      color: _darkPrimary,
      size: 48,
    ),

    // --- Input Decoration Theme (Text Fields) ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkTextFieldFill,
      prefixIconColor: _darkIconColor,
      suffixIconColor: _darkIconColor,
      hintStyle: TextStyle(color:Color.fromARGB(255, 255, 252, 252)),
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

    // --- Button Themes ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
        textStyle: _darkTextTheme.labelLarge,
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

    // --- Dialog Theme ---
    dialogTheme: DialogThemeData(
      backgroundColor: _darkTextFieldFill, // Use the dark surface color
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
      backgroundColor: const Color(0xFFECECEC), // Light, "inverse" color
      contentTextStyle: _darkTextTheme.bodyMedium?.copyWith(
        color: Colors.black87, // Dark text on light background
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      behavior: SnackBarBehavior.floating, // Floating, rounded
      elevation: 4,
    ),






  );
}


