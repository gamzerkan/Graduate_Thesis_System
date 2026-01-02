// GTS - Graduate Thesis System | Mobile App Entry Point
// Author: Gamze Erkan
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

// App starts here
void main() {
  runApp(const GTSApp());
}

// Root widget of the application
class GTSApp extends StatelessWidget {
  const GTSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GTS - Tez Yönetim Sistemi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // Custom red theme
      home: const SplashScreen(), // First screen shown
    );
  }
}
