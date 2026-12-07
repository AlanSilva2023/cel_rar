import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const CelRarApp());
}

class CelRarApp extends StatelessWidget {
  const CelRarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'cel_rar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6200EE)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
