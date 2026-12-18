// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:flutter/material.dart';
import '../firebase_service.dart';
import '../models.dart';

class App_provider extends ChangeNotifier {
  final FirebaseService _Service = FirebaseService();

  List<Destination> Destinations = const [
    Destination(
      id: 'sigiriya',
      name: 'Sigiriya',
      province: 'Central Province',
      category: 'Cultural',
      bestTime: 'Jan – Apr',
      description: 'Ancient rock fortress with frescoes and lion gate.',
      imageAsset: 'sigiriya.jpg',
    ),
    Destination(
      id: 'ella',
      name: 'Ella',
      province: 'Uva Province',
      category: 'Highlands',
      bestTime: 'Jan – Mar',
      description: 'Cool hill town known for Nine Arch Bridge and tea views.',
      imageAsset: 'ella.jpg',
    ),
    Destination(
      id: 'galle_fort',
      name: 'Galle Fort',
      province: 'Southern Province',
      category: 'Heritage',
      bestTime: 'Dec – Apr',
      description: 'Historic coastal fort with cobblestone lanes and cafes.',
      imageAsset: 'galle_fort.jpg',
    ),
    Destination(
      id: 'mirissa',
      name: 'Mirissa',
      province: 'Southern Province',
      category: 'Coastal',
      bestTime: 'Nov – Apr',
      description: 'Golden beach spot famous for surfing and whale watching.',
      imageAsset: 'mirissa.jpg',
    ),
    Destination(
      id: 'nuwara_eliya',
      name: 'Nuwara Eliya',
      province: 'Central Province',
      category: 'Tea Country',
      bestTime: 'Feb – May',
      description: 'Misty estates, colonial bungalows, and mountain air.',
      imageAsset: 'nuwara_eliya.jpg',
    ),
    Destination(
      id: 'kandy',
      name: 'Kandy',
      province: 'Central Province',
      category: 'Cultural',
      bestTime: 'Dec – Apr',
      description: 'Sacred temple city around Kandy Lake and hill trails.',
      imageAsset: 'kandy.jpg',
    ),
  ];

  String Query = '';
  bool Loading_places = false;

  List<Destination> get Filtered_destinations {
    final Term = Query.trim().toLowerCase();
    if (Term.isEmpty) return Destinations;
    return Destinations.where((Item) {
      return Item.name.toLowerCase().contains(Term) ||
          Item.category.toLowerCase().contains(Term) ||
          Item.province.toLowerCase().contains(Term);
    }).toList();
  }

  void Set_query(String Value) {
    Query = Value;
    notifyListeners();
  }

  Future<void> Sync_destinations() async {
    Loading_places = true;
    notifyListeners();
    try {
      final Loaded = await _Service.Load_destinations();
      if (Loaded.isNotEmpty) {
        Destinations = Loaded;
      } else {
        await _Service.Seed_destinations(Destinations);
      }
    } catch (_) {
      // keep cached/default list offline
    } finally {
      Loading_places = false;
      notifyListeners();
    }
  }

  Future<void> Logout() async {
    await _Service.logoutUser();
  }
}