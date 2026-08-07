import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pengingatsederhana/models/reminder.dart';
import 'package:pengingatsederhana/services/notification_service.dart';
import 'package:pengingatsederhana/widgets/about_section.dart';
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

  late final List<Reminder> _reminders;

  /// Tanggal relatif dari hari ini, mis. [dayOffset] = 1 → besok.
  String _relativeDate(int dayOffset) {
    final dt = DateTime.now().add(Duration(days: dayOffset));
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  /// Waktu beberapa jam dari sekarang (agar pengingat hari ini selalu
  /// berada di masa depan saat aplikasi dibuka).
  String _timeAfter(int hours) {
    final dt = DateTime.now().add(Duration(hours: hours));
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _reminders = [
      Reminder(
        id: '1',
        title: 'Rapat tim mingguan',
        note: 'Persiapkan slide presentasi Q3 dan review target',
        date: _relativeDate(0),
        time: _timeAfter(2),
        priority: ReminderPriority.tinggi,
      ),
      Reminder(
        id: '2',
        title: 'Beli bahan makanan',
        note: 'Sayur, buah, telur, dan bahan masak malam',
        date: _relativeDate(0),
        time: _timeAfter(4),
        priority: ReminderPriority.sedang,
      ),
      Reminder(
        id: '3',
        title: 'Bayar tagihan listrik',
        note: 'Jatuh tempo akhir bulan ini',
        date: _relativeDate(1),
        time: '12:00',
        priority: ReminderPriority.tinggi,
      ),
      Reminder(
        id: '4',
        title: 'Olahraga pagi',
        note: 'Lari 30 menit di taman kota',
        date: _relativeDate(1),
        time: '06:00',
        priority: ReminderPriority.rendah,
        completed: true,
      ),
      Reminder(
        id: '5',
        title: 'Review dokumen proyek',
        note: 'Periksa kembali sebelum dikirim ke klien',
        date: _relativeDate(2),
        time: '14:00',
        priority: ReminderPriority.sedang,
      ),
      Reminder(
        id: '6',
        title: 'Hubungi dokter gigi',
        note: 'Jadwalkan pemeriksaan rutin',
        date: _relativeDate(3),
        time: '09:00',
        priority: ReminderPriority.rendah,
      ),
    ];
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
        // Hanya tandai selesai jika sudah lewat lebih dari 5 menit
        // agar notifikasi sempat muncul
        if (now.difference(reminder.dateTime).inMinutes >= 5) {
          reminder.completed = true;
          if (reminder.notificationId != null) {
            NotificationService().cancelNotification(reminder.notificationId!);
          }
          changed = true;
        }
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

  /// Jadwalkan notifikasi dari modal & tampilkan panduan bila izin mati.
  void _scheduleFromModal(DateTime dt, String title, String note) {
    final notificationId = dt.millisecondsSinceEpoch;
    NotificationService()
        .scheduleNotification(
          id: notificationId,
          title: '🔔 Waktunya: $title',
          body: note.isNotEmpty ? note : 'Pengingat sudah tiba!',
          scheduledDate: dt,
        )
        .then((enabled) {
      if (!enabled && mounted) {
        _showPermissionHelp();
      }
    });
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
                notificationId = dt.millisecondsSinceEpoch;
                _scheduleFromModal(dt, title, note);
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
            // Batalkan notifikasi lama jika ada
            if (reminder.notificationId != null) {
              NotificationService().cancelNotification(reminder.notificationId!);
            }

            // Jadwalkan notifikasi baru jika waktu berubah.
            // Jika tidak ada waktu, set null karena notifikasi lama sudah
            // dibatalkan di atas.
            int? newNotificationId;
            if (time.isNotEmpty) {
              final dt = DateTime.tryParse('$date $time:00');
              if (dt != null && dt.isAfter(DateTime.now())) {
                newNotificationId = dt.millisecondsSinceEpoch;
                _scheduleFromModal(dt, title, note);
              }
            }

            Navigator.of(ctx).pop();
            setState(() {
              reminder.title = title;
              reminder.note = note;
              reminder.date = date;
              reminder.time = time;
              reminder.priority = priority;
              reminder.notificationId = newNotificationId;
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

  /// Tombol "Uji Notifikasi": langsung kirim notifikasi agar pengguna bisa
  /// memverifikasi tampilan & suara notifikasi.
  Future<void> _testNotification() async {
    final messenger = ScaffoldMessenger.of(context);

    final enabled = await NotificationService().showInstantNotification(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      title: '🔔 Uji Notifikasi',
      body: 'Jika kamu melihat & mendengar ini, notifikasi sudah berfungsi!',
    );

    if (!mounted) return;

    if (enabled) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Notifikasi uji dikirim. Cek layar & suara HP-mu!'),
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      _showPermissionHelp();
    }
  }

  /// Dialog panduan mengaktifkan izin notifikasi di pengaturan HP.
  void _showPermissionHelp() {
    final colors = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).dialogTheme.backgroundColor ?? Theme.of(ctx).colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.notifications_off_outlined,
                color: Color(0xFFD97706), size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Aktifkan Izin Notifikasi',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Agar pengingat muncul dan berbunyi, aktifkan izin berikut di HP-mu:',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            _PermissionStep(
              number: 1,
              text: 'Pengaturan → Aplikasi → Pengingat → Notifikasi → Izinkan notifikasi.',
            ),
            _PermissionStep(
              number: 2,
              text: 'Jika ada pilihan "Alarms & reminders", aktifkan agar notifikasi muncul tepat waktu (Android 12+).',
            ),
            _PermissionStep(
              number: 3,
              text: 'Matikan "Optimasi baterai" atau aktifkan "Autostart" (penting untuk HP Xiaomi, Oppo, Vivo, Samsung).',
            ),
            _PermissionStep(
              number: 4,
              text: 'Pastikan mode "Jangan Ganggu" (DND) mati dan volume tidak senyap.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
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
              onTestTap: _testNotification,
              active: _activeCount,
              completed: _completedCount,
              total: _reminders.length,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AboutSection(),
                    const SizedBox(height: 24),
                    ReminderListSection(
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
                  ],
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

class _PermissionStep extends StatelessWidget {
  const _PermissionStep({
    required this.number,
    required this.text,
  });

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: TextStyle(
                color: colors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
