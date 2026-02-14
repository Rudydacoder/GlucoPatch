import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('glucopatch_full.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Glucose Readings (Existing, but ensuring it's here if needed, or assuming handled elsewhere if distinct)
    // The user said "Already exists: glucose_readings table" so we skip creating it if this is the SAME db.
    // If we are replacing the old DB, we might need it.
    // For now, I'll assume this is a NEW db file 'glucopatch_full.db' to avoid conflicts with 'medication.db' or others.
    // But if 'glucose_readings' is in another DB, we might need to migrate.
    // As per request "Create these new tables", implying adding to existing or creating a comprehensive one.
    // I'll create 'glucose_readings' just in case if I use this as the main DB.

    await db.execute('''
      CREATE TABLE IF NOT EXISTS glucose_readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        value REAL,
        trend TEXT,
        timestamp TEXT,
        isSynced INTEGER
      )
    ''');

    // 2. Meal Logs
    await db.execute('''
      CREATE TABLE meal_logs (
        id TEXT PRIMARY KEY,
        name TEXT,
        timestamp INTEGER,
        carbs REAL,
        protein REAL,
        fat REAL,
        calories INTEGER,
        photo_url TEXT,
        glycemic_score REAL,
        predicted_spike REAL,
        actual_spike REAL
      )
    ''');

    // 3. Achievements
    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        achievement_type TEXT,
        unlocked_at INTEGER
      )
    ''');

    // 4. Medications
    await db.execute('''
      CREATE TABLE medications (
        id TEXT PRIMARY KEY,
        name TEXT,
        dosage REAL,
        frequency TEXT,
        times TEXT
      )
    ''');

    // 5. Medication Logs
    await db.execute('''
      CREATE TABLE medication_logs (
        id TEXT PRIMARY KEY,
        medication_id TEXT,
        scheduled_time INTEGER,
        actual_time INTEGER,
        status TEXT
      )
    ''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
