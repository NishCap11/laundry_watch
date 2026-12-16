import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const LaundryWatchApp());
}

class LaundryWatchApp extends StatelessWidget {
  const LaundryWatchApp({super.key});

  static const Color navy = Color(0xFF1A2A5A);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laundry Watch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
