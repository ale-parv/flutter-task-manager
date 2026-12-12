import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/database/task_database/task_database_implt.dart';
import 'package:task_manager/core/database/task_database/task_database_repositories.dart';
import 'package:task_manager/core/provider/task_provider/task_database_provider.dart';

final taskRepositoryImplProvider = Provider<TaskRepositories>((ref) {
  return TaskDatabaseImplt(database: ref.watch(taskDatabaseProvider));
});
