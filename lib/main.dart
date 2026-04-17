// Koji Morioka Caballero
import 'package:flutter/material.dart';
import 'screens/auth_gate.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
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
      home: const AuthGate(),
    );
  }
}