import 'package:task_manager/core/database/task_database/task_database.dart';
import 'package:task_manager/core/database/task_database/task_database_implt.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late TaskDataBase database;
  late TaskDatabaseImplt repository;

  var task = Task(
    id: '0',
    date: DateTime.now(),
    title: 'title',
    description: 'description',
    isCompleted: false,
    isFavorite: false,
    isArchive: false,
    priorityTextType: PriorityTextType.medium,
  );

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = TaskDataBase(
      database: await databaseFactoryFfi.openDatabase(inMemoryDatabasePath),
    );
    await database.createTable(await database.database);
    repository = TaskDatabaseImplt(database: database);
  });

  tearDown(() async {
    await database.database.then((db) => db.close());
  });

  test('', () async {
    await repository.createTask(task);

    final tasks = await repository.getTasks();

    expect(tasks.length, 1);
    expect(tasks.first.id, '0');
    expect(tasks.first.title, 'title');
  });

  test('getTasks should return an empty list when list is empty', () async {
    final tasks = await repository.getTasks();
    expect(tasks.length, 0);
  });
  test('updateTask should update an existing task', () async {
    await repository.createTask(task);

    final updatedTask = task.copyWith(title: 'Updated title');

    await repository.updateTask(updatedTask);

    final tasks = await repository.getTasks();

    expect(tasks.length, 1);
    expect(tasks.first.title, 'Updated title');
  });

  test('updateTask should not update a nonexstent task', () async {
    await repository.createTask(task);
    final updateNonExistentTask = task.copyWith(id: '120');
    await repository.updateTask(updateNonExistentTask);
    final tasks = await repository.getTasks();
    expect(tasks.any((e) => e.id == '120'), isFalse);
    expect(tasks.length, 1);
    expect(tasks.first.id, '0');
    expect(tasks.first.title, 'title');
  });

  test('deleteTask should remove an existing task', () async {
    await repository.createTask(task);

    await repository.deleteTask(task);

    final tasks = await repository.getTasks();

    expect(tasks.isEmpty, isTrue);
  });
  test(
    'deleteTask should not affect other tasks when ID does not exist',
    () async {
      await repository.createTask(task);

      final nonexistentTask = task.copyWith(id: '999');

      await repository.deleteTask(nonexistentTask);

      final tasks = await repository.getTasks();

      expect(tasks.length, 1);
      expect(tasks.first.id, '0');
    },
  );
}
