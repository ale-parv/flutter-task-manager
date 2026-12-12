import 'package:material_ui/material_ui.dart';

enum PriorityTextType {
  low,
  medium,
  high;

  Color get color {
    switch (this) {
      case PriorityTextType.low:
        return Colors.blue;
      case PriorityTextType.medium:
        return Colors.orange;
      case PriorityTextType.high:
        return Colors.red;
    }
  }

  String get text {
    switch (this) {
      case low:
        return 'Low';
      case medium:
        return 'Medium';
      case high:
        return 'High';
    }
  }
}

enum SettingTileWidget {
  theme,
  notification,
  aboutApp,
  clearCompletedTasks,
  resetAllData;

  String get title {
    switch (this) {
      case theme:
        return 'Theme';
      case notification:
        return 'Notification';
      case aboutApp:
        return 'About App';
      case clearCompletedTasks:
        return 'Clear Completed Tasks';
      case resetAllData:
        return 'Reset All Data';
    }
  }

  IconData get icon {
    switch (this) {
      case theme:
        return Icons.color_lens_outlined;
      case notification:
        return Icons.notifications_active_outlined;
      case aboutApp:
        return Icons.info_outline;
      case clearCompletedTasks:
        return Icons.delete_outline;
      case resetAllData:
        return Icons.restart_alt_rounded;
    }
  }
}

String formatDate(DateTime date) {
  final now = DateTime.now();

  // Remove time information
  final today = DateTime(now.year, now.month, now.day);
  final inputDate = DateTime(date.year, date.month, date.day);

  final difference = today.difference(inputDate).inDays;

  // Today
  if (difference == 0) {
    return 'Today';
  }

  // Yesterday
  if (difference == 1) {
    return 'Yesterday';
  }

  // This week (Monday to Sunday)
  final startOfWeek = today.subtract(Duration(days: today.weekday - 1));

  if (!inputDate.isBefore(startOfWeek) && inputDate.isBefore(today)) {
    return _weekdayName(date.weekday);
  }

  // Last week
  final startOfLastWeek = startOfWeek.subtract(const Duration(days: 7));

  if (!inputDate.isBefore(startOfLastWeek) && inputDate.isBefore(startOfWeek)) {
    return 'Last week';
  }

  // Last month (previous calendar month)
  final startOfThisMonth = DateTime(today.year, today.month);
  final startOfLastMonth = DateTime(today.year, today.month - 1);

  if (!inputDate.isBefore(startOfLastMonth) &&
      inputDate.isBefore(startOfThisMonth)) {
    return 'Last month';
  }

  // Normal date
  return '${_monthName(date.month)} ${date.day}, ${date.year}';
}

String _weekdayName(int weekday) {
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  return days[weekday - 1];
}

String _monthName(int month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return months[month - 1];
}

class Handler {
  static bool isSameDay(DateTime taskDate, DateTime toDay) {
    return taskDate.year == toDay.year &&
        taskDate.month == toDay.month &&
        taskDate.day == toDay.day;
  }

  static bool isThisWeek(DateTime taskDate) {
    final now = DateTime.now();
    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    return !taskDate.isBefore(startOfWeek) && taskDate.isBefore(endOfWeek);
  }

  static bool isThisMonth(DateTime taskDate) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month);
    final startOfNextMonth = DateTime(now.year, now.month + 1);

    return !taskDate.isBefore(startOfMonth) &&
        taskDate.isBefore(startOfNextMonth);
  }
}
