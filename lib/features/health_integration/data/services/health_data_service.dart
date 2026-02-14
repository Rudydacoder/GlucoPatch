import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class HealthDataService {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('health_data.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE health_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            value REAL NOT NULL,
            unit TEXT NOT NULL,
            timestamp INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> logHealthData(String type, double value, String unit) async {
    final db = await database;
    await db.insert('health_logs', {
      'type': type,
      'value': value,
      'unit': unit,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getHistory(String type) async {
    final db = await database;
    return await db.query(
      'health_logs',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
      limit: 50,
    );
  }

  Future<Map<String, dynamic>?> getLatest(String type) async {
    final db = await database;
    final results = await db.query(
      'health_logs',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    if (results.isNotEmpty) return results.first;
    return null;
  }

  // Convenience methods
  Future<void> logSteps(int steps) =>
      logHealthData('steps', steps.toDouble(), 'count');
  Future<void> logHeartRate(int bpm) =>
      logHealthData('heart_rate', bpm.toDouble(), 'bpm');
  Future<void> logSleep(double hours) => logHealthData('sleep', hours, 'hours');

  Future<int> getStepsToday() async {
    // Mock simple implementation: sum steps for today
    // In a real app, you'd filter by timestamp range
    final db = await database;
    final now = DateTime.now();
    final startOfDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).millisecondsSinceEpoch;

    final results = await db.query(
      'health_logs',
      where: 'type = ? AND timestamp >= ?',
      whereArgs: ['steps', startOfDay],
    );

    double total = 0;
    for (var row in results) {
      total += (row['value'] as num).toDouble();
    }
    return total.toInt();
  }
}
