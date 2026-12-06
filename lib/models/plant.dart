class Plant {
  final String id;
  final String name;
  final String species;
  final String note;
  final int intervalDays;
  final DateTime lastWatered;

  Plant({
    required this.id,
    required this.name,
    required this.species,
    required this.note,
    required this.intervalDays,
    required this.lastWatered,
  });

  /// Positive = days remaining, 0 = due today, negative = overdue.
  int get daysUntilNextWater =>
      intervalDays - DateTime.now().difference(lastWatered).inDays;

  /// Green = fine, Yellow = today, Red = overdue.
  Urgency get urgency {
    final d = daysUntilNextWater;
    if (d < 0) return Urgency.overdue;
    if (d == 0) return Urgency.today;
    return Urgency.fine;
  }

  Plant copyWith({
    String? name,
    String? species,
    String? note,
    int? intervalDays,
    DateTime? lastWatered,
  }) {
    return Plant(
      id: id,
      name: name ?? this.name,
      species: species ?? this.species,
      note: note ?? this.note,
      intervalDays: intervalDays ?? this.intervalDays,
      lastWatered: lastWatered ?? this.lastWatered,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'species': species,
    'note': note,
    'intervalDays': intervalDays,
    'lastWatered': lastWatered.toIso8601String(),
  };

  factory Plant.fromJson(Map<String, dynamic> json) => Plant(
    id: json['id'] as String,
    name: json['name'] as String,
    species: json['species'] as String? ?? '',
    note: json['note'] as String? ?? '',
    intervalDays: json['intervalDays'] as int,
    lastWatered: DateTime.parse(json['lastWatered'] as String),
  );
}

enum Urgency { fine, today, overdue }
