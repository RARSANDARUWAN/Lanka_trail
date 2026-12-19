// ignore_for_file: non_constant_identifier_names, camel_case_types

import '../firebase_service.dart';
import '../models.dart';

// save and unsave logic for places
class Destination_controller {
  final FirebaseService _Service = FirebaseService();

  // check if this place is already saved
  Future<bool> Is_saved(String Place_id) async {
    try {
      // look for this id in the saved list
      final List = await _Service.loadSavedPlaces();
      return List.any((Item) => Item['id'] == Place_id || Item['destinationId'] == Place_id);
    } catch (_) {
      return false;
    }
  }

  // save or unsave, returns the new state
  Future<bool> Toggle_saved(Destination Place, bool Current_saved) async {
    if (Current_saved) {
      await _Service.removeSavedPlace(Place.id);
      return false;
    }
    await _Service.saveDestination(Place);
    return true;
  }
}