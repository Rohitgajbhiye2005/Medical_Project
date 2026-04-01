class Patient {
  final int? id;
  final String name;
  final int age;
  final String? gender;
  final String doctorName;
  final String? diagnosis;
  final String? latitude;
  final String? longitude;
  final String? location;
  final DateTime createdAt;

  Patient({
    this.id,
    required this.name,
    required this.age,
    this.gender,
    required this.doctorName,
    this.diagnosis,
    this.latitude,
    this.longitude,
    this.location,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'doctorName': doctorName,
      'diagnosis': diagnosis,
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      gender: map['gender'],
      doctorName: map['doctorName'],
      diagnosis: map['diagnosis'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      location: map['location'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
