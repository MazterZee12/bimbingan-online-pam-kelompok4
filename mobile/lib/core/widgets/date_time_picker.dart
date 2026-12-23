import 'package:flutter/material.dart';

class DateTimePicker {
  /// Pilih tanggal lalu jam. Mengembalikan null bila dibatalkan.
  static Future<DateTime?> pick(BuildContext context, {DateTime? initial, bool withTime = true}) async {
    final now = DateTime.now();
    final base = initial ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !context.mounted) return null;
    if (!withTime) return date;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base));
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }
}
