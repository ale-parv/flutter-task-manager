import 'package:task_manager/core/model/task.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class TaskDataBase {
  TaskDataBase({Database? database}) : _database = database;

  final String _tableName = 'tasks';
  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<void> createTable(Database db) async {
    await _onCreate(db, 2);
  }

  Future<Database> _initDB() async {
    var path = join(await getDatabasesPath(), 'task_data.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) => _onCreate(db, version),
      onUpgrade: (db, oldVersion, newVersion) =>
          _onUpgrade(db, oldVersion, newVersion),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
        CREATE TABLE $_tableName (
          id TEXT PRIMARY KEY,
          date TEXT,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          isCompleted INTEGER NOT NULL,
          isFavorite INTEGER NOT NULL,
          isArchive INTEGER NOT NULL,
          priorityTextType TEXT NOT NULL
        )
      ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE $_tableName ADD COLUMN isArchive INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert(
      _tableName,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      _tableName,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(Task task) async {
    final db = await database;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> deleteCompletedTasks() async {
    final db = await database;

    return db.delete(_tableName, where: 'isCompleted = ?', whereArgs: [1]);
  }

  Future<int> deleteSelectedTasks(Set<String> selectedTaskIds) async {
    if (selectedTaskIds.isEmpty) return 0;
    final db = await database;
    final placeholders = List.filled(selectedTaskIds.length, '?').join(',');

    return await db.delete(
      _tableName,
      where: 'id IN ($placeholders)',
      whereArgs: selectedTaskIds.toList(),
    );
  }

  Future<int> deleteAllTasks() async {
    final db = await database;
    return await db.delete(_tableName);
  }

  Future<List<Task>> getAllTask() async {
    final db = await database;
    final result = await db.query(_tableName);
    return List.generate(result.length, (index) => Task.fromMap(result[index]));
  }
}
