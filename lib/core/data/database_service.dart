import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'glucopatch.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Glucose Readings Table
    await db.execute('''
      CREATE TABLE glucose_readings(
        id TEXT PRIMARY KEY,
        value REAL,
        timestamp TEXT,
        trend TEXT,
        notes TEXT
      )
    ''');

    // Activity Logs Table (Meals, Insulin, Exercise)
    await db.execute('''
      CREATE TABLE activity_logs(
        id TEXT PRIMARY KEY,
        type TEXT,
        value TEXT,
        timestamp TEXT,
        notes TEXT
      )
    ''');

    // User Profile Table (Single row expected)
    await db.execute('''
      CREATE TABLE user_profile(
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT,
        age INTEGER,
        weight REAL,
        height REAL,
        gender TEXT
      )
    ''');
  }
}
