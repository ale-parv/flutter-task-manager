import 'package:task_manager/handler.dart';

class Task {
  String id;
  DateTime? date;
  String title;
  String description;
  bool isCompleted;
  bool isFavorite;
  bool isArchive;
  PriorityTextType priorityTextType;

  Task({
    required this.id,
    required this.date,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.isFavorite,
    required this.isArchive,
    required this.priorityTextType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date?.toIso8601String(),
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'isFavorite': isFavorite ? 1 : 0,
      'isArchive': isArchive ? 1 : 0,
      'priorityTextType': priorityTextType.name,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      date: map['date'] != null ? DateTime.parse(map['date']) : null,
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] == 1,
      isFavorite: map['isFavorite'] == 1,
      isArchive: map['isArchive'] == 1,
      priorityTextType: PriorityTextType.values.firstWhere(
        (e) => e.name == map['priorityTextType'],
      ),
    );
  }
  Task copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isFavorite,
    bool? isArchive,
    PriorityTextType? priorityTextType,
  }) {
    return Task(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchive: isArchive ?? this.isArchive,
      priorityTextType: priorityTextType ?? this.priorityTextType,
    );
  }
}
