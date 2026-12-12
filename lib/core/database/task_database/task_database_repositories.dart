import 'package:task_manager/core/model/task.dart';

abstract class TaskRepositories {
  Future<void> createTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(Task task);
  Future<void> deleteCompletedTasks();
  Future<void> deleteSelectedTasks(Set<String> selectedTaskIds);
  Future<void> deleteAllTasks();
  Future<List<Task>> getTasks();
}
