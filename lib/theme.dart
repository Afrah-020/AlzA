import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      fontFamily: 'Jacques Francois',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28, // Adjusted size for a more appropriate medium headline
          fontWeight: FontWeight.w600, // Medium weight for headline
        ),
        bodyLarge: TextStyle(
          fontSize: 16, // Body text size
          fontWeight: FontWeight.normal, // Normal weight for body text
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 5,
          shadowColor: Colors.black.withOpacity(0.3),
          backgroundColor: const Color(0xFF8298D8),
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      scaffoldBackgroundColor: Colors.white, // Sets the background color for the Scaffold
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF8298D8), // Customize AppBar color
      ),
    );
  }
}

