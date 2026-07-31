enum ReminderPriority { rendah, sedang, tinggi }

class Reminder {
  Reminder({
    required this.id,
    required this.title,
    required this.note,
    required this.date,
    required this.time,
    required this.priority,
    this.completed = false,
    this.notificationId,
  });

  final String id;
  String title;
  String note;
  String date; // YYYY-MM-DD
  String time; // HH:MM
  ReminderPriority priority;
  bool completed;
  int? notificationId;

  DateTime get dateTime {
    return DateTime.parse('$date $time:00');
  }

  String get priorityLabel {
    switch (priority) {
      case ReminderPriority.rendah:
        return 'Rendah';
      case ReminderPriority.sedang:
        return 'Sedang';
      case ReminderPriority.tinggi:
        return 'Tinggi';
    }
  }
}

extension ReminderPriorityLabel on ReminderPriority {
  String get label {
    switch (this) {
      case ReminderPriority.rendah:
        return 'Rendah';
      case ReminderPriority.sedang:
        return 'Sedang';
      case ReminderPriority.tinggi:
        return 'Tinggi';
    }
  }
}
