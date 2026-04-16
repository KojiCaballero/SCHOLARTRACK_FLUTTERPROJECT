// Koji Morioka Caballero
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const ScholarTrackApp());
}

class ScholarTrackApp extends StatelessWidget {
  const ScholarTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScholarTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const LoginScreen(),
    );
  }
}