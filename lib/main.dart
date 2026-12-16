import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(const LankaTrailApp());
}

class LankaTrailApp extends StatelessWidget {
  const LankaTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LankaTrail',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF174C3C),
          surface: const Color(0xFFE9F2EC),
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('LankaTrail - Firebase Ready'),
        ),
      ),
    );
  }
}