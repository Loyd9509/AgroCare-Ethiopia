import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(const AgroCareApp());
}

class AgroCareApp extends StatelessWidget {
  const AgroCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroCare',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF287A3D),
        ),
        useMaterial3: true,
      ),

      home: const WelcomeScreen(),
    );
  }
}