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

  factory Trip.fromMap(String id, Map<String, dynamic> data) {
    return Trip(
      id: id,
      title: (data['title'] ?? '').toString(),
      destination: (data['destination'] ?? '').toString(),
      startDate: (data['startDate'] ?? '').toString(),
      endDate: (data['endDate'] ?? '').toString(),
      budget: (data['budget'] is int)
          ? data['budget'] as int
          : int.tryParse((data['budget'] ?? '0').toString()) ?? 0,
      notes: (data['notes'] ?? '').toString(),
    );
  }
}