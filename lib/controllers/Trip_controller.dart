// ignore_for_file: non_constant_identifier_names, camel_case_types

import '../firebase_service.dart';
import '../models.dart';

class Trip_controller {
  final FirebaseService _Service = FirebaseService();

  // normalized today without time
  DateTime Today_date() {
    final Now = DateTime.now();
    return DateTime(Now.year, Now.month, Now.day);
  }

  // format YYYY-MM-DD
  String Format_date(DateTime Date_value) {
    final Y = Date_value.year.toString().padLeft(4, '0');
    final M = Date_value.month.toString().padLeft(2, '0');
    final D = Date_value.day.toString().padLeft(2, '0');
    return '$Y-$M-$D';
  }

  // validate start >= today and end > start
  String? Validate_trip({
    required String Title,
    required DateTime Start_date,
    required DateTime End_date,
    required String Budget_text,
  }) {
    if (Title.trim().isEmpty) {
      return 'Enter a trip title.';
    }

    final Start_day = DateTime(Start_date.year, Start_date.month, Start_date.day);
    final End_day = DateTime(End_date.year, End_date.month, End_date.day);

    if (Start_day.isBefore(Today_date())) {
      return 'Start date must be today or a future date.';
    }
    if (!End_day.isAfter(Start_day)) {
      return 'End date must be after the start date.';
    }

    final Budget = int.tryParse(Budget_text.trim()) ?? 0;
    if (Budget <= 0) {
      return 'Enter a valid budget.';
    }
    return null;
  }

  // save trip to firestore
  Future<String> Save_trip({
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
    final Created_id = await _Service.createTrip(Record);
    return Created_id.toString();
  }

  // seed 3 completed + 3 upcoming trips once
  Future<void> Seed_sample_trips() async {
    final Existing = await _Service.loadTrips();
    if (Existing is List && Existing.isNotEmpty) return;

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

    for (final Item in Samples) {
      await _Service.createTrip(Item);
    }
  }
}