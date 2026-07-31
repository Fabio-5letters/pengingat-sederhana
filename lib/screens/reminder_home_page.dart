import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pengingatsederhana/models/reminder.dart';
import 'package:pengingatsederhana/services/notification_service.dart';
import 'package:pengingatsederhana/widgets/header_section.dart';
import 'package:pengingatsederhana/widgets/reminder_modal.dart';
import 'package:pengingatsederhana/widgets/reminder_list_section.dart';

class ReminderHomePage extends StatefulWidget {
  const ReminderHomePage({super.key});

  @override
  State<ReminderHomePage> createState() => _ReminderHomePageState();
}

class _ReminderHomePageState extends State<ReminderHomePage> {
  String _filter = 'Semua';
  Timer? _autoCompleteTimer;

  final List<Reminder> _reminders = [
    Reminder(
      id: '1',
      title: 'Rapat tim mingguan',
      note: 'Persiapkan slide presentasi Q3 dan review target',
      date: '2026-07-24',
      time: '10:00',
      priority: ReminderPriority.tinggi,
    ),
    Reminder(
      id: '2',
      title: 'Beli bahan makanan',
      note: 'Sayur, buah, telur, dan bahan masak malam',
      date: '2026-07-24',
      time: '08:00',
      priority: ReminderPriority.sedang,
    ),
    Reminder(
      id: '3',
      title: 'Bayar tagihan listrik',
      note: 'Jatuh tempo akhir bulan ini',
      date: '2026-07-25',
      time: '12:00',
      priority: ReminderPriority.tinggi,
    ),
    Reminder(
      id: '4',
      title: 'Olahraga pagi',
      note: 'Lari 30 menit di taman kota',
      date: '2026-07-24',
      time: '06:00',
      priority: ReminderPriority.rendah,
      completed: true,
    ),
    Reminder(
      id: '5',
      title: 'Review dokumen proyek',
      note: 'Periksa kembali sebelum dikirim ke klien',
      date: '2026-07-26',
      time: '14:00',
      priority: ReminderPriority.sedang,
    ),
    Reminder(
      id: '6',
      title: 'Hubungi dokter gigi',
      note: 'Jadwalkan pemeriksaan rutin',
      date: '2026-07-28',
      time: '09:00',
      priority: ReminderPriority.rendah,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _autoCompleteTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _autoCompleteOverdueReminders(),
    );
  }

  void _autoCompleteOverdueReminders() {
    bool changed = false;
    final now = DateTime.now();
    for (final reminder in _reminders) {
      if (!reminder.completed && reminder.dateTime.isBefore(now)) {
        reminder.completed = true;
        if (reminder.notificationId != null) {
          NotificationService().cancelNotification(reminder.notificationId!);
        }
        changed = true;
      }
    }
    if (changed && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _autoCompleteTimer?.cancel();
    super.dispose();
  }

  List<Reminder> get _filteredReminders {
    if (_filter == 'Semua') return _reminders;
    if (_filter == 'Aktif') {
      return _reminders.where((r) => !r.completed).toList();
    }
    return _reminders.where((r) => r.completed).toList();
  }

  List<MapEntry<String, List<Reminder>>> get _groupedReminders {
    final filtered = _filteredReminders;
    final Map<String, List<Reminder>> groups = {};
    for (final r in filtered) {
      (groups[r.date] ??= []).add(r);
    }
    final entries = groups.entries.toList();
    entries.sort((a, b) => a.key.compareTo(b.key));
    return entries;
  }

  int get _activeCount =>
      _reminders.where((r) => !r.completed).length;
  int get _completedCount =>
      _reminders.where((r) => r.completed).length;

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  void _showAddModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (ctx) {
        return ReminderModal(
          onSave: (title, note, date, time, priority) {
            int? notificationId;
            if (time.isNotEmpty) {
              final dt = DateTime.tryParse('$date $time:00');
              if (dt != null && dt.isAfter(DateTime.now())) {
                notificationId = DateTime.now().millisecondsSinceEpoch;
                NotificationService().scheduleNotification(
                  id: notificationId,
                  title: '🔔 Waktunya: $title',
                  body: note.isNotEmpty ? note : 'Pengingat sudah tiba!',
                  scheduledDate: dt,
                );
              }
            }

            Navigator.of(ctx).pop();
            setState(() {
              _reminders.insert(
                0,
                Reminder(
                  id: _generateId(),
                  title: title,
                  note: note,
                  date: date,
                  time: time,
                  priority: priority,
                  notificationId: notificationId,
                ),
              );
            });
          },
          onClose: () => Navigator.of(ctx).pop(),
        );
      },
    );
  }

  void _showEditModal(Reminder reminder) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (ctx) {
        return ReminderModal(
          initialData: reminder,
          onSave: (title, note, date, time, priority) {
            Navigator.of(ctx).pop();
            setState(() {
              reminder.title = title;
              reminder.note = note;
              reminder.date = date;
              reminder.time = time;
              reminder.priority = priority;
            });
          },
          onClose: () => Navigator.of(ctx).pop(),
        );
      },
    );
  }

  Future<void> _confirmDelete(Reminder reminder) async {
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).dialogTheme.backgroundColor ?? Theme.of(ctx).colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFC0392B), size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Hapus Pengingat',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus pengingat ini? Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: colors.onSurfaceVariant,
            ),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFC0392B),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (reminder.notificationId != null) {
        NotificationService().cancelNotification(reminder.notificationId!);
      }
      setState(() {
        _reminders.remove(reminder);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            HeaderSection(
              onAddTap: _showAddModal,
              active: _activeCount,
              completed: _completedCount,
              total: _reminders.length,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                child: ReminderListSection(
                  filter: _filter,
                  onFilterChanged: (value) {
                    setState(() => _filter = value);
                  },
                  groupedReminders: _groupedReminders,
                  onAddReminder: _showAddModal,
                  onToggleStatus: (reminder) {
                    setState(() {
                      final wasActive = !reminder.completed;
                      reminder.completed = wasActive;

                      if (wasActive && reminder.notificationId != null) {
                        NotificationService()
                            .cancelNotification(reminder.notificationId!);
                      }
                    });
                  },
                  onDeleteReminder: _confirmDelete,
                  onEditReminder: _showEditModal,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddModal,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, size: 24),
      ),
    );
  }
}
