import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/task_provider/task_notifier_provider.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/core/model/task.dart';

final pendingTasksCountProvider = Provider<int>((ref) {
  final tasks = ref.watch(tasksProvider).value ?? [];

  return tasks.where((task) => !task.isCompleted).length;
});

final favoriteTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider).value ?? [];

  return tasks.where((task) => task.isFavorite).toList();
});

final favoriteTasksCountProvider = Provider<int>((ref) {
  final tasks = ref.watch(favoriteTasksProvider);

  return tasks.length;
});

final completedTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider).value ?? [];

  return tasks.where((task) => task.isCompleted).toList();
});

final completedFavoriteTasksProvider = Provider<List<Task>>((ref) {
  final favoriteTasks = ref.watch(favoriteTasksProvider);

  return favoriteTasks.where((task) => task.isCompleted).toList();
});

final completedFavoriteTasksCountProvider = Provider<int>(((ref) {
  final tasks = ref.watch(completedFavoriteTasksProvider);
  return tasks.length;
}));

final countCompletedTasks = Provider<int>((ref) {
  final tasksLength = ref.watch(
    tasksProvider.select(
      (asyncValue) => asyncValue.value?.where((e) => e.isCompleted).length ?? 0,
    ),
  );
  return tasksLength;
});

final tasksByPriorityProvider = Provider.family
    .autoDispose<List<Task>, PriorityTextType>((ref, priority) {
      final tasks = ref.watch(tasksProvider).value ?? [];
      return tasks.where((e) => e.priorityTextType == priority).toList();
    });

final noPendingTasksProvider = Provider<void>((ref) {
  ref.listen(tasksProvider, (previous, next) {
    final nextTasks = next.value;
    final previousTasks = previous?.value;

    if (nextTasks == null || previousTasks == null) return;

    final hadPendingTasks = previousTasks.any((e) => !e.isCompleted);
    final hasNoPendingTasks = nextTasks.every((e) => e.isCompleted);

    if (hadPendingTasks && hasNoPendingTasks) {
      print('No tasks remaining!');
    }
  });
});
