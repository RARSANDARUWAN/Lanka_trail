// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/app_provider.dart';
import 'screens/discover_page.dart';
import 'screens/login_page.dart';

// start firebase before the app
Future<void> main() async {
  // needed before any async setup
  WidgetsFlutterBinding.ensureInitialized();
  // connect to the firebase project
  await Firebase.initializeApp();

  // keep a copy of the data on the phone
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(const Lanka_trail_app());
}

// root of the app
class Lanka_trail_app extends StatelessWidget {
  const Lanka_trail_app({super.key});

  @override
  Widget build(BuildContext context) {
    // shares app state with every page
    return ChangeNotifierProvider(
      create: (_) => App_provider(),
      child: MaterialApp(
        title: 'LankaTrail',
        debugShowCheckedModeBanner: false,
        // green theme
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF174C3C),
            surface: const Color(0xFFE9F2EC),
          ),
        ),
        // first page
        home: const Discover_page(),
      ),
    );
  }
}