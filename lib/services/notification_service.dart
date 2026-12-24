import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Layanan notifikasi lokal (F6 — pengingat jadwal kunjungan di perangkat,
/// tanpa push server). Aman dipanggil di Android, iOS, Web, dan Desktop.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      // Fallback jika zona waktu tidak ditemukan.
    }

    if (kIsWeb) {
      _initialized = true;
      return;
    }

    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _plugin.initialize(settings: settings);

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init warning: $e');
      _initialized = false;
    }
  }

  /// Menjadwalkan pengingat lokal di perangkat.
  /// Mengembalikan pesan status untuk ditampilkan kepada pengguna.
  Future<String> scheduleReminder({
    required int notificationId,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    await init();
    if (kIsWeb || !_initialized) {
      return 'Pengingat disimpan di aplikasi (notifikasi OS aktif penuh di perangkat Android/iOS).';
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'klinik_sehati_pengingat',
        'Pengingat Kunjungan',
        channelDescription:
            'Notifikasi lokal pengingat jadwal reservasi Klinik Sehati.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final target = scheduledAt.isAfter(DateTime.now().add(const Duration(seconds: 5)))
        ? scheduledAt
        : DateTime.now().add(const Duration(seconds: 10));

    try {
      await _plugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(target, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return 'Notifikasi lokal dijadwalkan di perangkat.';
    } catch (e) {
      debugPrint('scheduleReminder error: $e');
      return 'Pengingat tersimpan (jadwal OS tidak tersedia di perangkat ini).';
    }
  }

  /// Uji tampilkan notifikasi lokal langsung (memudahkan demo F6 di kelas).
  Future<String> showInstantTest({
    required int notificationId,
    required String title,
    required String body,
  }) async {
    await init();
    if (kIsWeb || !_initialized) {
      return 'Simulasi pengingat: "$title — $body" (di Android tampil sebagai notifikasi sistem).';
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'klinik_sehati_pengingat',
        'Pengingat Kunjungan',
        channelDescription:
            'Notifikasi lokal pengingat jadwal reservasi Klinik Sehati.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    try {
      await _plugin.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: details,
      );
      return 'Notifikasi uji dikirim ke perangkat.';
    } catch (e) {
      debugPrint('showInstantTest error: $e');
      return 'Simulasi pengingat: "$title — $body"';
    }
  }

  Future<void> cancel(int notificationId) async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(id: notificationId);
    } catch (e) {
      debugPrint('cancel notification error: $e');
    }
  }
}
