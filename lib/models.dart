// a place people can visit
class Destination {
  final String id;
  final String name;
  final String province;
  final String category;
  final String bestTime;
  final String description;
  final String imageAsset;

  const Destination({
    required this.id,
    required this.name,
    required this.province,
    required this.category,
    required this.bestTime,
    required this.description,
    required this.imageAsset,
  });
}

// a trip the user plans
class Trip {
  final String id;
  final String title;
  final String destination;
  final String startDate;
  final String endDate;
  final int budget;
  final String notes;

  const Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.notes,
  });

  // trip as a map for firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'destination': destination,
      'startDate': startDate,
      'endDate': endDate,
      'budget': budget,
      'notes': notes,
    };
  }

  // build a trip from firestore data
  factory Trip.fromMap(String id, Map<String, dynamic> data) {
    // budget can come back as int, number or text
    final rawBudget = data['budget'];
    final parsedBudget = rawBudget is int
        ? rawBudget
        : rawBudget is num
        ? rawBudget.toInt()
        : int.tryParse((rawBudget ?? '0').toString()) ?? 0;

    return Trip(
      id: id,
      title: (data['title'] ?? '').toString(),
      destination: (data['destination'] ?? '').toString(),
      startDate: (data['startDate'] ?? '').toString(),
      endDate: (data['endDate'] ?? '').toString(),
      budget: parsedBudget,
      notes: (data['notes'] ?? '').toString(),
    );
  }
}