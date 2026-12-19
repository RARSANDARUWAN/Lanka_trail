// ignore_for_file: non_constant_identifier_names, camel_case_types

import '../firebase_service.dart';
import '../models.dart';

// trip rules and database calls for the pages
class Trip_controller {
  final FirebaseService _Service = FirebaseService();
  // sample trips are added once per run
  static bool _Seeded_in_session = false;

  // today without the time
  DateTime Today_date() {
    final Now = DateTime.now();
    return DateTime(Now.year, Now.month, Now.day);
  }

  // DateTime to 2026-12-20
  String Format_date(DateTime Date_value) {
    final Y = Date_value.year.toString().padLeft(4, '0');
    final M = Date_value.month.toString().padLeft(2, '0');
    final D = Date_value.day.toString().padLeft(2, '0');
    return '$Y-$M-$D';
  }

  // 2026-12-20 back to DateTime
  DateTime Parse_date(String Raw, {DateTime? Fallback}) {
    final Parts = Raw.split('-');
    if (Parts.length == 3) {
      final Y = int.tryParse(Parts[0]);
      final M = int.tryParse(Parts[1]);
      final D = int.tryParse(Parts[2]);
      if (Y != null && M != null && D != null) {
        return DateTime(Y, M, D);
      }
    }
    return Fallback ?? Today_date();
  }

  // a trip is done once its end date has passed
  bool Is_completed_trip(Trip Record) {
    final End_day = Parse_date(Record.endDate);
    final End_norm = DateTime(End_day.year, End_day.month, End_day.day);
    return End_norm.isBefore(Today_date());
  }

  // gives an error text, or null if everything is fine
  String? Validate_trip({
    required String Title,
    required DateTime Start_date,
    required DateTime End_date,
    required String Budget_text,
    bool Allow_past_start = false,
  }) {
    if (Title.trim().isEmpty) {
      return 'Enter a trip title.';
    }

    final Start_day = DateTime(Start_date.year, Start_date.month, Start_date.day);
    final End_day = DateTime(End_date.year, End_date.month, End_date.day);

    // editing can keep an old start date
    if (!Allow_past_start && Start_day.isBefore(Today_date())) {
      return 'Start date must be today or a future date.';
    }
    // end has to come after start
    if (!End_day.isAfter(Start_day)) {
      return 'End date must be after the start date.';
    }

    // budget must be a number above 0
    final Budget = int.tryParse(Budget_text.trim()) ?? -1;
    if (Budget <= 0) {
      return 'Budget must be greater than 0.';
    }
    return null;
  }

  // used by the online badge
  Future<bool> Check_online() => _Service.hasInternet();

  // true if changes are still waiting to sync
  Future<bool> Has_pending_sync() => _Service.hasPendingTripWrites();

  // get all the trips
  Future<List<Trip>> Load_trips() async {
    return _Service.loadTrips();
  }

  // build a trip and save it
  Future<WriteOutcome> Save_trip({
    required String Title,
    required String Destination_name,
    required DateTime Start_date,
    required DateTime End_date,
    required int Budget,
    required String Notes,
  }) async {
    final Record = Trip(
      id: '',
      title: Title.trim(),
      destination: Destination_name.trim(),
      startDate: Format_date(Start_date),
      endDate: Format_date(End_date),
      budget: Budget,
      notes: Notes.trim(),
    );
    return _Service.createTrip(Record);
  }

  // update an existing trip
  Future<WriteOutcome> Update_trip(Trip Record) async {
    return _Service.updateTrip(Record);
  }

  // delete a trip by id
  Future<WriteOutcome> Delete_trip(String Trip_id) async {
    return _Service.deleteTrip(Trip_id);
  }

  // add sample trips for a new user, only when online
  Future<void> Seed_sample_trips() async {
    if (_Seeded_in_session) return;
    if (!await _Service.hasInternet()) return;

    final Existing = await Load_trips();
    _Seeded_in_session = true;
    if (Existing.isNotEmpty) return;

    // six demo trips
    final Samples = <Trip>[
      const Trip(
        id: '',
        title: 'Kandy Heritage Walk',
        destination: 'Kandy',
        startDate: '2026-08-10',
        endDate: '2026-08-12',
        budget: 24000,
        notes: 'Temple of the Tooth and lake round.',
      ),
      const Trip(
        id: '',
        title: 'Galle Fort Weekend',
        destination: 'Galle Fort',
        startDate: '2026-09-18',
        endDate: '2026-09-20',
        budget: 31000,
        notes: 'Lighthouse sunset and old town cafes.',
      ),
      const Trip(
        id: '',
        title: 'Sigiriya Rock Trip',
        destination: 'Sigiriya',
        startDate: '2026-10-04',
        endDate: '2026-10-06',
        budget: 27500,
        notes: 'Early climb and Pidurangala view.',
      ),
      const Trip(
        id: '',
        title: 'Ella Highlands Escape',
        destination: 'Ella',
        startDate: '2027-01-12',
        endDate: '2027-01-15',
        budget: 38000,
        notes: 'Nine Arch Bridge and Little Adams Peak.',
      ),
      const Trip(
        id: '',
        title: 'Mirissa Coast Days',
        destination: 'Mirissa',
        startDate: '2027-02-08',
        endDate: '2027-02-11',
        budget: 44000,
        notes: 'Whale watching and beach rest.',
      ),
      const Trip(
        id: '',
        title: 'Nuwara Eliya Tea Trail',
        destination: 'Nuwara Eliya',
        startDate: '2027-03-14',
        endDate: '2027-03-17',
        budget: 36500,
        notes: 'Tea estate tour and Gregory Lake.',
      ),
    ];

    // save them one by one
    for (final Item in Samples) {
      await _Service.createTrip(Item);
    }
  }
}