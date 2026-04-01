class MedicineLog {
  final int? id;
  final int medicineId;
  final int patientId;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final String status; // "scheduled", "taken", "missed"

  MedicineLog({
    this.id,
    required this.medicineId,
    required this.patientId,
    required this.scheduledTime,
    this.takenTime,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'patientId': patientId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'takenTime': takenTime?.toIso8601String(),
      'status': status,
    };
  }

  factory MedicineLog.fromMap(Map<String, dynamic> map) {
    return MedicineLog(
      id: map['id'],
      medicineId: map['medicineId'],
      patientId: map['patientId'],
      scheduledTime: DateTime.parse(map['scheduledTime']),
      takenTime: map['takenTime'] != null ? DateTime.parse(map['takenTime']) : null,
      status: map['status'],
    );
  }
}
