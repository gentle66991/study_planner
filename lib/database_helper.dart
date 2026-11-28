import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// LOGIC: Database helper class
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // LOGIC: Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('study_planner.db');
    return _database!;
  }

  // LOGIC: Initialize database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // LOGIC: Create goals table
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject TEXT NOT NULL,
        hours INTEGER NOT NULL,
        done INTEGER NOT NULL
      )
    ''');
  }

  // LOGIC: Insert a new goal into the database
  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final db = await database;

    return await db.insert(
      'goals',
      goal,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // LOGIC: Get all saved goals
  Future<List<Map<String, dynamic>>> getGoals() async {
    final db = await database;

    return await db.query('goals', orderBy: 'id ASC');
  }

  // LOGIC: Update an existing goal
  Future<int> updateGoal(Map<String, dynamic> goal) async {
    final db = await database;

    return await db.update(
      'goals',
      goal,
      where: 'id = ?',
      whereArgs: [goal['id']],
    );
  }

  // LOGIC: Delete a goal using its ID
  Future<int> deleteGoal(int id) async {
    final db = await database;

    return await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
