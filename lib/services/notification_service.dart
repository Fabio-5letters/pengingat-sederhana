import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static final NotificationService _instance =
      NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // ID channel baru (v3) supaya konfigurasi suara diterapkan sepenuhnya
  // pada instalasi lama yang sudah punya channel v2.
  final String _channelId = 'reminder_alarm_channel_v3';
  final String _channelName = 'Alarm Pengingat';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      // 1. Siapkan database zona waktu & setel zona waktu perangkat.
      tz_data.initializeTimeZones();
      await _setLocalTimezone();

      // 2. Inisialisasi plugin notifikasi.
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _plugin.initialize(settings: settings);

      // 3. Buat channel notifikasi dengan suara & getaran.
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      final androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Channel untuk notifikasi alarm pengingat',
        importance: Importance.max,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('alarm_bell'),
        enableVibration: true,
      );
      await androidPlugin?.createNotificationChannel(androidChannel);

      // 4. Minta izin notifikasi (Android 13+) saat startup.
      // Catatan: izin exact alarm TIDAK diminta di sini agar aplikasi tidak
      // tiba-tiba membuka pengaturan sistem saat baru dibuka. Izin itu hanya
      // diminta saat pengguna menyimpan pengingat (lihat scheduleNotification).
      await androidPlugin?.requestNotificationsPermission();
    } catch (e) {
      // Jangan biarkan startup gagal karena masalah notifikasi.
      debugPrint('NotificationService.initialize error: $e');
    }
  }

  /// Setel zona waktu lokal agar jadwal notifikasi sesuai jam perangkat.
  Future<void> _setLocalTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Gagal membaca zona waktu, fallback ke UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }
  }

  /// Minta izin notifikasi (Android 13+) dan kembalikan status akhirnya.
  Future<bool> requestPermissions() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    return areNotificationsEnabled();
  }

  /// Minta izin exact alarm HANYA jika belum diizinkan, supaya pengguna tidak
  /// dilempar ke pengaturan sistem setiap kali menyimpan pengingat.
  Future<void> _requestExactAlarmsIfNeeded() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    try {
      final canSchedule = await androidPlugin?.canScheduleExactNotifications();
      if (canSchedule == false) {
        await androidPlugin?.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint('requestExactAlarms error: $e');
    }
  }

  /// Cek apakah notifikasi diizinkan oleh sistem (Android 13+).
  ///
  /// Catatan: di luar Android, kembalikan true (platform lain tidak memiliki
  /// konsep izin notifikasi per-app seperti Android 13+).
  Future<bool> areNotificationsEnabled() async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final enabled = await androidPlugin?.areNotificationsEnabled();
      return enabled ?? true;
    } catch (e) {
      debugPrint('areNotificationsEnabled error: $e');
      return true;
    }
  }

  NotificationDetails _buildNotificationDetails() {
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Channel untuk notifikasi alarm pengingat',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('alarm_bell'),
      enableVibration: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  /// Jadwalkan notifikasi satu kali pada [scheduledDate].
  ///
  /// Mengembalikan false bila izin notifikasi tidak aktif (tapi penjadwalan
  /// tetap dilakukan — notifikasi akan muncul setelah izin diaktifkan).
  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    try {
      final enabled = await requestPermissions();
      await _requestExactAlarmsIfNeeded();

      final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
      final details = _buildNotificationDetails();

      try {
        // Prioritas: alarm presisi (tepat waktu). Butuh izin exact alarm.
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      } on Exception {
        // Fallback: alarm biasa (bisa sedikit tertunda oleh sistem, tapi tetap
        // muncul) jika izin exact alarm belum diizinkan.
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexact,
        );
      }
      return enabled;
    } catch (e) {
      debugPrint('scheduleNotification error: $e');
      return false;
    }
  }

  /// Tampilkan notifikasi langsung — dipakai untuk tombol "Uji Notifikasi"
  /// agar pengguna bisa memverifikasi suara & tampilan notifikasi.
  Future<bool> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      final enabled = await requestPermissions();

      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _buildNotificationDetails(),
      );
      return enabled;
    } catch (e) {
      debugPrint('showInstantNotification error: $e');
      return false;
    }
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}
