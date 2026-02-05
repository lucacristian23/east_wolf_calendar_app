import 'package:east_wolf_calendar_app/app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';



class ThemeCubit extends Cubit<ThemeData> {
  final SharedPreferences prefs;

  // Constructor: Load saved theme immediately
  ThemeCubit({required this.prefs}) : super(_initialTheme(prefs));

  // Helper to get initial state from memory
  static ThemeData _initialTheme(SharedPreferences prefs) {
    final isDark = prefs.getBool('isDarkMode') ?? false;
    return isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
  }

  // Toggle Logic
  void toggleTheme() {
    final isDark = state.brightness == Brightness.dark;
    final newIsDark = !isDark;

    // 1. Save to memory
    prefs.setBool('isDarkMode', newIsDark);

    // 2. Update UI
    emit(newIsDark ? AppTheme.darkTheme : AppTheme.lightTheme);
  }
}