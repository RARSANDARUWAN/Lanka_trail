// ignore_for_file: non_constant_identifier_names, camel_case_types

import '../firebase_service.dart';
import '../models.dart';

class Destination_controller {
  final FirebaseService _Service = FirebaseService();

  // load saved state
  Future<bool> Is_saved(String Place_id) async {
    try {
      final List = await _Service.loadSavedPlaces();
      return List.any((Item) => Item['id'] == Place_id || Item['destinationId'] == Place_id);
    } catch (_) {
      return false;
    }
  }

  // toggle firestore save
  Future<bool> Toggle_saved(Destination Place, bool Current_saved) async {
    if (Current_saved) {
      await _Service.removeSavedPlace(Place.id);
      return false;
    }
    await _Service.saveDestination(Place);
    return true;
  }
}