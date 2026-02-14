import 'package:glucopatch/core/data/database_service.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class GlucoseRepository {
  final DatabaseService _dbService = DatabaseService();
  final _uuid = const Uuid();

  // Insert a new reading
  Future<void> addReading(double value, GlucoseTrend trend) async {
    final db = await _dbService.database;
    await db.insert('glucose_readings', {
      'id': _uuid.v4(),
      'value': value,
      'timestamp': DateTime.now().toIso8601String(),
      'trend': trend.toString(),
      'notes': '',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get readings for a specific time range
  Future<List<GlucoseReading>> getReadings(DateTime start, DateTime end) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'glucose_readings',
      where: 'timestamp BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'timestamp ASC',
    );

    return List.generate(maps.length, (i) {
      return GlucoseReading(
        value: maps[i]['value'],
        timestamp: DateTime.parse(maps[i]['timestamp']),
        trend: _parseTrend(maps[i]['trend']),
      );
    });
  }

  // Helper to parse trend string back to enum
  GlucoseTrend _parseTrend(String trendString) {
    return GlucoseTrend.values.firstWhere(
      (e) => e.toString() == trendString,
      orElse: () => GlucoseTrend.stable,
    );
  }

  // Get the latest reading
  Future<GlucoseReading?> getLatestReading() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'glucose_readings',
      orderBy: 'timestamp DESC',
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return GlucoseReading(
        value: maps[0]['value'],
        timestamp: DateTime.parse(maps[0]['timestamp']),
        trend: _parseTrend(maps[0]['trend']),
      );
    }
    return null;
  }

  // Get all readings for backup
  Future<List<GlucoseReading>> getAllReadings() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'glucose_readings',
      orderBy: 'timestamp ASC',
    );

    return List.generate(maps.length, (i) {
      return GlucoseReading(
        value: maps[i]['value'],
        timestamp: DateTime.parse(maps[i]['timestamp']),
        trend: _parseTrend(maps[i]['trend']),
      );
    });
  }
}
