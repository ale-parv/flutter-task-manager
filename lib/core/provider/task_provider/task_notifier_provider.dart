import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/notification_provider/notification_service_provider.dart';
import 'package:task_manager/core/provider/task_provider/task_repository_impl_provider.dart';
import 'package:task_manager/core/model/task.dart';

class TaskNotifier extends AsyncNotifier<List<Task>> {
  Future<void> _writeQueue = Future.value();

  Future<void> _queueWrite(Future<void> Function() action) {
    final operation = _writeQueue.then((_) => action());
    _writeQueue = operation.catchError((error) {});
    return operation;
  }

  @override
  FutureOr<List<Task>> build() async {
    return ref.read(taskRepositoryImplProvider).getTasks();
  }

  Future<void> _refreshTasks() async {
    final repository = ref.read(taskRepositoryImplProvider);
    state = AsyncData(await repository.getTasks());
  }

  Future<bool> addTask(Task task) async {
    var success = false;

    await _queueWrite(() async {
      final previousTasks = state.value;

      try {
        state = const AsyncLoading<List<Task>>().copyWithPrevious(state);

        final repository = ref.read(taskRepositoryImplProvider);
        await repository.createTask(task);

        if (task.date != null) {
          try {
            final notificationService = ref.read(notificationServiceProvider);

            await notificationService.scheduleNotification(
              id: notificationService.notificationId(task.id),
              title: task.title,
              body: task.description,
              scheduledDate: task.date!,
            );
          } catch (_) {}
        }

        await _refreshTasks();
        success = true;
      } catch (error, stackTrace) {
        try {
          await _refreshTasks();
        } catch (_) {
          if (previousTasks != null) {
            state = AsyncData(previousTasks);
          }
        }

        state = AsyncError<List<Task>>(
          error,
          stackTrace,
        ).copyWithPrevious(state);
      }
    });

    return success;
  }

  Future<bool> deleteTask(Task task) async {
    var success = false;
    await _queueWrite(() async {
      final currentTasks = state.value;
      if (currentTasks == null) return;

      final previousTasks = currentTasks;

      try {
        final updatedTasks = currentTasks
            .where((item) => item.id != task.id)
            .toList();
        state = AsyncData(updatedTasks);
        final repository = ref.read(taskRepositoryImplProvider);
        await repository.deleteTask(task);

        try {
          final notificationService = ref.read(notificationServiceProvider);

          await notificationService.cancelNotification(
            notificationService.notificationId(task.id),
          );
        } catch (_) {}

        success = true;
      } catch (error, stackTrace) {
        try {
          await _refreshTasks();
        } catch (_) {
          state = AsyncData(previousTasks);
        }
        state = AsyncError<List<Task>>(
          error,
          stackTrace,
        ).copyWithPrevious(state);
      }
    });
    return success;
  }

  Future<bool> deleteSelectedTasks(Set<String> selectedTaskids) async {
    var success = false;
    await _queueWrite(() async {
      if (selectedTaskids.isEmpty) return;

      final previousTasks = state.value;
      if (previousTasks == null) return;
      try {
        state = const AsyncLoading<List<Task>>().copyWithPrevious(state);

        final selectedTasks = previousTasks
            .where((task) => selectedTaskids.contains(task.id))
            .toList();

        final repository = ref.read(taskRepositoryImplProvider);
        await repository.deleteSelectedTasks(selectedTaskids);

        final notificationService = ref.read(notificationServiceProvider);

        for (final task in selectedTasks) {
          try {
            await notificationService.cancelNotification(
              notificationService.notificationId(task.id),
            );
          } catch (_) {}
        }

        await _refreshTasks();
        success = true;
      } catch (error, stackTrace) {
        try {
          await _refreshTasks();
        } catch (_) {
          if (previousTasks != null) {
            state = AsyncData(previousTasks);
          }
        }
        state = AsyncError<List<Task>>(
          error,
          stackTrace,
        ).copyWithPrevious(state);
      }
    });
    return success;
  }

  Future<bool> deleteCompletedTasks() async {
    var success = true;
    try {
      await _queueWrite(() async {
        final currentTasks = state.value;
        if (currentTasks == null) return;
        if (!currentTasks.any((task) => task.isCompleted)) {
          return;
        }
        try {
          state = const AsyncLoading<List<Task>>().copyWithPrevious(state);

          final completedTasks = currentTasks
              .where((task) => task.isCompleted)
              .toList();

          final repository = ref.read(taskRepositoryImplProvider);
          await repository.deleteCompletedTasks();

          final notificationService = ref.read(notificationServiceProvider);

          for (final task in completedTasks) {
            try {
              await notificationService.cancelNotification(
                notificationService.notificationId(task.id),
              );
            } catch (_) {}
          }

          await _refreshTasks();
        } catch (error, stackTrace) {
          try {
            await _refreshTasks();
          } catch (_) {
            state = AsyncData(currentTasks);
          }
          state = AsyncError<List<Task>>(
            error,
            stackTrace,
          ).copyWithPrevious(state);
          success = false;
        }
      });
    } catch (_) {
      success = false;
    }
    return success;
  }

  Future<bool> deleteAllTasks() async {
    var success = false;

    await _queueWrite(() async {
      final previousTasks = state.value;
      if (previousTasks == null) return;
      try {
        state = const AsyncLoading<List<Task>>().copyWithPrevious(state);

        final repository = ref.read(taskRepositoryImplProvider);
        await repository.deleteAllTasks();

        try {
          final notificationService = ref.read(notificationServiceProvider);
          await notificationService.cancelAllNotifications();
        } catch (_) {}

        await _refreshTasks();
        success = true;
      } catch (error, stackTrace) {
        try {
          await _refreshTasks();
        } catch (_) {
          state = AsyncData(previousTasks);
        }
        state = AsyncError<List<Task>>(
          error,
          stackTrace,
        ).copyWithPrevious(state);
      }
    });
    return success;
  }

  Future<bool> _saveUpdatedTask(
    Task task,
    Task Function(Task currentTask) update,
  ) async {
    var success = false;
    await _queueWrite(() async {
      final previousTasks = state.value;
      if (previousTasks == null) return;

      try {
        final taskExists = previousTasks.any((item) => item.id == task.id);
        if (!taskExists) return;
        final currentTask = previousTasks.firstWhere(
          (item) => item.id == task.id,
        );
        final updatedTask = update(currentTask);
        final updatedTasks = previousTasks.map((item) {
          return item.id == updatedTask.id ? updatedTask : item;
        }).toList();

        state = AsyncData(updatedTasks);

        final repository = ref.read(taskRepositoryImplProvider);
        await repository.updateTask(updatedTask);

        try {
          final notificationService = ref.read(notificationServiceProvider);
          final notificationId = notificationService.notificationId(
            updatedTask.id,
          );

          if (updatedTask.isCompleted || updatedTask.date == null) {
            await notificationService.cancelNotification(notificationId);
          } else {
            await notificationService.scheduleNotification(
              id: notificationId,
              title: updatedTask.title,
              body: updatedTask.description,
              scheduledDate: updatedTask.date!,
            );
          }
        } catch (_) {}

        success = true;
      } catch (error, stackTrace) {
        try {
          await _refreshTasks();
        } catch (_) {
          state = AsyncData(previousTasks);
        }
        state = AsyncError<List<Task>>(
          error,
          stackTrace,
        ).copyWithPrevious(state);
      }
    });
    return success;
  }

  Future<bool> updateTask(Task task) async {
    return _saveUpdatedTask(task, (_) => task);
  }

  Future<bool> toggleFavorite(Task task) async {
    return _saveUpdatedTask(
      task,
      (currentTask) =>
          currentTask.copyWith(isFavorite: !currentTask.isFavorite),
    );
  }

  Future<bool> toggleCompletion(Task task) async {
    return _saveUpdatedTask(
      task,
      (currentTask) =>
          currentTask.copyWith(isCompleted: !currentTask.isCompleted),
    );
  }

  Future<bool> toggleArchive(Task task) async {
    return _saveUpdatedTask(
      task,
      (currentTask) => currentTask.copyWith(isArchive: !currentTask.isArchive),
    );
  }
}

final tasksProvider = AsyncNotifierProvider<TaskNotifier, List<Task>>(
  TaskNotifier.new,
);
