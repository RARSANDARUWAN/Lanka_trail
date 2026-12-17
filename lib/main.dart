// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/discover_page.dart';
import 'screens/destination_page.dart';
import 'screens/my_trips_page.dart';
import 'screens/add_trip_page.dart';
import 'screens/trip_details_page.dart';
import 'screens/saved_page.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // keep data offline
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(const Lanka_trail_app());
}

class Lanka_trail_app extends StatelessWidget {
  const Lanka_trail_app({super.key});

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
      home: const Saved_page(),
    );
  }
}