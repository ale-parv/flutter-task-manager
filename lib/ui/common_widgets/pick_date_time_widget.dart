import 'package:material_ui/material_ui.dart';

class PickDateTimeWidget {
  static Future<DateTime?> pickDateTime({
    required BuildContext context,
    required DateTime? date,
  }) async {
    final now = DateTime.now();

    final firstDate = date != null && date.isBefore(now)
        ? DateTime(date.year, date.month, date.day)
        : DateTime(now.year, now.month, now.day);

    final initialDate = date ?? now;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2099),
    );

    if (selectedDate == null) return null;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: date != null
          ? TimeOfDay.fromDateTime(date)
          : TimeOfDay.now(),
    );

    if (selectedTime == null) return null;

    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }
}
