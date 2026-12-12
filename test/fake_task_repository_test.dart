// import 'package:task_manager/database/fake_task_repositories.dart';
// import 'package:task_manager/handler.dart';
// import 'package:task_manager/model.dart/task.dart';
// import 'package:flutter_test/flutter_test.dart';

// void main() {
//   late FakeTaskRepository repository;
//   setUp(() {
//     repository = FakeTaskRepository();
//   });

//   test('createTask should add a task', () async {
//     final task = Task(
//       id: '1',
//       date: DateTime.now(),
//       title: 'Potato',
//       description: 'Best creation of God',
//       isCompleted: false,
//       isFavorite: true,
//       priorityTextType: PriorityTextType.high,
//     );
//     await repository.createTask(task);
//     final tasks = await repository.getTasks();
//     expect(tasks.any((e) => e.id == '1'), isTrue);
//   });

//   test('deleteTask should remove the task', () async {
//     final task = Task(
//       id: '2',
//       date: DateTime.now(),
//       title: 'kh98',
//       description: 'nonsense',
//       isCompleted: false,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     await repository.createTask(task);
//     await repository.deleteTask(task);
//     final tasks = await repository.getTasks();
//     expect(tasks.any((e) => e.id == '2'), isFalse);
//   });
//   test('updateTask should modify the specific task details', () async {
//     final createdTask = Task(
//       id: '13',
//       date: DateTime(1945),
//       title: 'End',
//       description: '',
//       isCompleted: true,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     await repository.createTask(createdTask);
//     final tasks = await repository.getTasks();
//     final updatedTask = tasks
//         .singleWhere((task) => task.id == '13')
//         .copyWith(
//           title: 'Potato codes',
//           isFavorite: true,
//           priorityTextType: PriorityTextType.high,
//         );
//     await repository.updateTask(updatedTask);
//     final savedTask = (await repository.getTasks()).singleWhere(
//       (task) => task.id == '13',
//     );
//     expect(savedTask.title, 'Potato codes');
//     expect(savedTask.isFavorite, true);
//     expect(savedTask.priorityTextType, PriorityTextType.high);
//   });

//   test('getTasks should reveal all tasks', () async {
//     final task1 = Task(
//       id: '2',
//       date: DateTime.now(),
//       title: 'kh98',
//       description: 'nonsense',
//       isCompleted: false,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     final task2 = Task(
//       id: '13',
//       date: DateTime(1945),
//       title: 'End',
//       description: '',
//       isCompleted: true,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     final task3 = Task(
//       id: '14',
//       date: DateTime(2030),
//       title: 'AI endz the Human Race',
//       description: 'Just a joke',
//       isCompleted: true,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.high,
//     );

//     await repository.createTask(task1);
//     await repository.createTask(task2);
//     await repository.createTask(task3);

//     final tasks = await repository.getTasks();
//     expect(tasks.length, 4);
//     expect(tasks[0].title, 'Potato');
//     expect(tasks[1].title, 'kh98');
//     expect(tasks[2].title, 'End');
//     expect(tasks[3].title, 'AI endz the Human Race');
//   });

//   test('updateTask should do nothing when task does not exist', () async {
//     final task = Task(
//       id: '999',
//       date: null,
//       title: 'null',
//       description: '',
//       isCompleted: false,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.medium,
//     );
//     await repository.updateTask(task);
//     final tasks = await repository.getTasks();
//     expect(tasks.isNotEmpty, isTrue);
//     expect(tasks.any((e) => e.id == '999'), isFalse);
//     expect(tasks[0].title, 'Potato');
//   });

//   test('deleting a nonexistent task should do nothing', () async {
//     final task = Task(
//       id: '00',
//       date: null,
//       title: 'error404',
//       description: 'eror43892',
//       isCompleted: false,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     await repository.deleteTask(task);
//     final tasks = await repository.getTasks();
//     expect(tasks.any((e) => e.id == '00'), isFalse);
//     expect(tasks.any((e) => e.title == 'error404'), isFalse);
//     expect(tasks.any((e) => e.description == 'eror43892'), isFalse);
//   });
//   test('getTask at the initialization should be empty', () async {
//     final tasks = await repository.getTasks();
//     expect(tasks.isEmpty, isTrue);
//   });
//   test('createTask should add one task to an empty repository', () async {
//     var tasks = await repository.getTasks();
//     expect(tasks.isEmpty, isTrue);
//     final createdTask = Task(
//       id: '0',
//       date: DateTime.now(),
//       title: 'Potato comes back',
//       description: "i'm Board stop testing me",
//       isCompleted: true,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.high,
//     );
//     await repository.createTask(createdTask);
//     tasks = await repository.getTasks();
//     expect(tasks.length, 1);
//     expect(tasks.first.id, '0');
//   });
//   Future<Task> validateTask(Task task) async {
//     if (task.title.isEmpty) {
//       throw Exception('Title is required');
//     }
//     return task;
//   }

//   test('task title must be defined', () async {
//     final task = Task(
//       id: '0',
//       date: null,
//       title: '',
//       description: 'description',
//       isCompleted: false,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     await expectLater(
//       validateTask(task),
//       throwsA(
//         isA<Exception>().having(
//           (e) => e.toString(),
//           'message',
//           contains('Title is required'),
//         ),
//       ),
//     );
//   });
//   test('task title is defined', () async {
//     final task = Task(
//       id: '0',
//       date: null,
//       title: 'Potato',
//       description: 'description',
//       isCompleted: false,
//       isFavorite: false,
//       priorityTextType: PriorityTextType.low,
//     );
//     final result = await validateTask(task);
//     expect(result.title, 'Potato');
//   });
// }
