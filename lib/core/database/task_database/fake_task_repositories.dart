import 'package:task_manager/core/database/task_database/task_database_repositories.dart';
import 'package:task_manager/core/model/task.dart';

class FakeTaskRepository implements TaskRepositories {
  List<Task> initialTask = [];
  @override
  Future<void> createTask(Task task) async {
    initialTask.add(task);
  }

  @override
  Future<void> deleteTask(Task task) async {
    initialTask.removeWhere((e) => e.id == task.id);
  }

  @override
  Future<List<Task>> getTasks() async {
    return List.of(initialTask);
  }

  @override
  Future<void> updateTask(Task task) async {
    final index = initialTask.indexWhere((element) => element.id == task.id);
    if (index != -1) {
      initialTask[index] = task;
    }
  }

  @override
  Future<void> deleteCompletedTasks() async {
    initialTask.removeWhere((task) => task.isCompleted);
  }

  @override
  Future<void> deleteSelectedTasks(Set<String> selectedTaskIds) async {
    if (selectedTaskIds.isEmpty) return;
    for (final tasks in selectedTaskIds) {
      initialTask.removeWhere((task) => task.id.contains(tasks));
    }
  }

  @override
  Future<void> deleteAllTasks() async {
    initialTask.clear();
  }
}
