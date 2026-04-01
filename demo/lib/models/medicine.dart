class Medicine {
  final int? id;
  final int patientId;
  final String name;
  final String dosage;
  final String instructions;
  final List<String> times; // e.g., ["08:00", "14:00", "20:00"]
  final int durationDays; // Number of days to take the medicine
  final DateTime createdAt;

  Medicine({
    this.id,
    required this.patientId,
    required this.name,
    required this.dosage,
    required this.instructions,
    required this.times,
    this.durationDays = 30,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'name': name,
      'dosage': dosage,
      'instructions': instructions,
      'times': times.join(','), // Store as comma-separated string
      'durationDays': durationDays,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      patientId: map['patientId'],
      name: map['name'],
      dosage: map['dosage'],
      instructions: map['instructions'],
      times: (map['times'] as String).split(','),
      durationDays: map['durationDays'] ?? 30, // Default to 30 if not set
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
