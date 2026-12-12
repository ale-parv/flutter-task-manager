import 'package:task_manager/core/database/task_database/task_database.dart';
import 'package:task_manager/core/database/task_database/task_database_repositories.dart';
import 'package:task_manager/core/model/task.dart';

class TaskDatabaseImplt implements TaskRepositories {
  TaskDatabaseImplt({required this._database});
  final TaskDataBase _database;

  @override
  Future<void> createTask(Task task) async {
    try {
      await _database.insertTask(task);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteTask(Task task) async {
    try {
      await _database.deleteTask(task);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Task>> getTasks() async {
    try {
      return await _database.getAllTask();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    try {
      await _database.updateTask(task);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteCompletedTasks() async {
    try {
      await _database.deleteCompletedTasks();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteSelectedTasks(Set<String> selectedTaskIds) async {
    try {
      await _database.deleteSelectedTasks(selectedTaskIds);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteAllTasks()async {
    try {
      await _database.deleteAllTasks();
    } catch (_) {
      rethrow;
    }
  }
}
