import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/database/task_database/task_database.dart';

final taskDatabaseProvider = Provider<TaskDataBase>((ref) {
  return TaskDataBase();
});
