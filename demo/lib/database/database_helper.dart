import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../models/medicine_log.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'medical_app.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createTables,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add durationDays column to medicines table
      await db.execute('ALTER TABLE medicines ADD COLUMN durationDays INTEGER DEFAULT 30');
    }
  }

  Future<void> _createTables(Database db, int version) async {
    // Patients table
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT,
        doctorName TEXT NOT NULL,
        diagnosis TEXT,
        latitude TEXT,
        longitude TEXT,
        location TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Medicines table
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientId INTEGER NOT NULL,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        instructions TEXT NOT NULL,
        times TEXT NOT NULL,
        durationDays INTEGER DEFAULT 30,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (patientId) REFERENCES patients (id) ON DELETE CASCADE
      )
    ''');

    // Medicine logs table
    await db.execute('''
      CREATE TABLE medicine_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        patientId INTEGER NOT NULL,
        scheduledTime TEXT NOT NULL,
        takenTime TEXT,
        status TEXT NOT NULL,
        FOREIGN KEY (medicineId) REFERENCES medicines (id) ON DELETE CASCADE,
        FOREIGN KEY (patientId) REFERENCES patients (id) ON DELETE CASCADE
      )
    ''');
  }

  // Patient operations
  Future<int> insertPatient(Patient patient) async {
    final db = await database;
    return await db.insert('patients', patient.toMap());
  }

  Future<List<Patient>> getAllPatients() async {
    final db = await database;
    final result = await db.query('patients', orderBy: 'createdAt DESC');
    return result.map((map) => Patient.fromMap(map)).toList();
  }

  Future<Patient?> getPatient(int id) async {
    final db = await database;
    final result = await db.query('patients', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Patient.fromMap(result.first);
  }

  Future<int> updatePatient(Patient patient) async {
    final db = await database;
    return await db.update('patients', patient.toMap(), where: 'id = ?', whereArgs: [patient.id]);
  }

  Future<int> deletePatient(int id) async {
    final db = await database;
    return await db.delete('patients', where: 'id = ?', whereArgs: [id]);
  }

  // Medicine operations
  Future<int> insertMedicine(Medicine medicine) async {
    final db = await database;
    return await db.insert('medicines', medicine.toMap());
  }

  Future<List<Medicine>> getMedicinesForPatient(int patientId) async {
    final db = await database;
    final result = await db.query('medicines', where: 'patientId = ?', whereArgs: [patientId], orderBy: 'createdAt DESC');
    return result.map((map) => Medicine.fromMap(map)).toList();
  }

  Future<Medicine?> getMedicine(int id) async {
    final db = await database;
    final result = await db.query('medicines', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Medicine.fromMap(result.first);
  }

  Future<int> updateMedicine(Medicine medicine) async {
    final db = await database;
    return await db.update('medicines', medicine.toMap(), where: 'id = ?', whereArgs: [medicine.id]);
  }

  Future<int> deleteMedicine(int id) async {
    final db = await database;
    return await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  // Medicine log operations
  Future<int> insertMedicineLog(MedicineLog log) async {
    final db = await database;
    return await db.insert('medicine_logs', log.toMap());
  }

  Future<int> updateMedicineLog(MedicineLog log) async {
    final db = await database;
    return await db.update('medicine_logs', log.toMap(), where: 'id = ?', whereArgs: [log.id]);
  }

  Future<List<MedicineLog>> getScheduledLogsForDate(DateTime date) async {
    final db = await database;
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    final result = await db.query(
      'medicine_logs',
      where: 'scheduledTime >= ? AND scheduledTime <= ? AND status = ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String(), 'scheduled'],
      orderBy: 'scheduledTime ASC',
    );
    return result.map((map) => MedicineLog.fromMap(map)).toList();
  }

  Future<List<MedicineLog>> getLogsForPatientByMonth(int patientId, int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1).subtract(const Duration(days: 1));
    
    final result = await db.query(
      'medicine_logs',
      where: 'patientId = ? AND scheduledTime >= ? AND scheduledTime <= ?',
      whereArgs: [patientId, startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'scheduledTime ASC',
    );
    return result.map((map) => MedicineLog.fromMap(map)).toList();
  }

  Future<List<MedicineLog>> getLogsForMedicine(int medicineId) async {
    final db = await database;
    final result = await db.query(
      'medicine_logs',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
      orderBy: 'scheduledTime DESC',
    );
    return result.map((map) => MedicineLog.fromMap(map)).toList();
  }
}
