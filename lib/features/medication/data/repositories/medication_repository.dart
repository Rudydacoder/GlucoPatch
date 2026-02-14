import 'package:sqflite/sqflite.dart';
import 'package:glucopatch/core/services/database_service.dart';
import 'package:glucopatch/features/medication/domain/models/medication.dart';

class MedicationRepository {
  final DatabaseService _db = DatabaseService.instance;

  Future<void> addMedication(Medication medication) async {
    final db = await _db.database;
    await db.insert(
      'medications',
      medication.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Medication>> getMedications() async {
    final db = await _db.database;
    final result = await db.query('medications');
    return result.map((json) => Medication.fromMap(json)).toList();
  }

  // Future<void> logDose(MedicationLog log) async ...
}
