import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  /// ==========================
  /// ANDROID CHANNEL - ORDER
  /// ==========================
  static const AndroidNotificationChannel orderChannel =
      AndroidNotificationChannel(
    'boicell_order_channel',
    'Boicell Order Notification',
    description: 'Notifikasi pesanan Boicell',
    importance: Importance.max,
    sound: RawResourceAndroidNotificationSound('notif_sound'),
  );

  /// ==========================
  /// ANDROID CHANNEL - FAVORITE
  /// ==========================
  static const AndroidNotificationChannel favoriteChannel =
      AndroidNotificationChannel(
    'favorite_reminder',
    'Favorite Reminder',
    description: 'Notifikasi produk favorit',
    importance: Importance.max,
    sound: RawResourceAndroidNotificationSound('notif_sound'),
  );

  /// ==========================
  /// INIT NOTIFICATION
  /// ==========================
  static Future<void> init() async {
    /// 🔔 Permission (Android 13+)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    /// ⏰ TIMEZONE
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings =
        InitializationSettings(android: androidInit);

    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        debugPrint(
          '🔔 NOTIFICATION CLICKED | payload=${response.payload}',
        );
      },
    );

    final androidPlugin = _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(orderChannel);
    await androidPlugin?.createNotificationChannel(favoriteChannel);

    /// 🔥 FOREGROUND FCM
    FirebaseMessaging.onMessage.listen((message) {
      _showLocal(
        title: message.notification?.title ?? 'Boicell',
        body: message.notification?.body ?? '',
      );
    });

    /// 🔥 NOTIFICATION CLICK (BACKGROUND / TERMINATED)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('📨 NOTIF OPENED: ${message.data}');
    });
  }

  /// ==========================
  /// 🔑 GET FCM TOKEN
  /// ==========================
  static Future<String?> getFcmToken() async {
    final token = await _fcm.getToken();
    debugPrint('🔥 GENERATED FCM TOKEN: $token');
    return token;
  }

  /// ==========================
  /// 🎉 ORDER SUCCESS
  /// ==========================
  static Future<void> showOrderSuccess() async {
    await _localNotif.show(
      _uniqueId(),
      'Pesanan Berhasil 🎉',
      'Terima kasih! Pesanan kamu sedang diproses.',
      _orderDetails(),
      payload: 'order_success',
    );
  }

  /// ==========================
  /// 🎉 RESERVATION SUCCESS
  /// ==========================
  static Future<void> showReservationSuccess({
    required String date,
    required String time,
  }) async {
    await _localNotif.show(
      _uniqueId(),
      'Reservasi Berhasil 🎉',
      'Servis dijadwalkan $date pukul $time',
      _orderDetails(),
      payload: 'reservation_success',
    );
  }

  /// ==========================
  /// 🔄 ORDER STATUS CHANGED
  /// ==========================
  static Future<void> showStatusChanged({
    required String productName,
    required String status,
  }) async {
    await _localNotif.show(
      _uniqueId(),
      'Status Pesanan Berubah 🔄',
      '$productName sekarang ${_mapStatus(status)}',
      _orderDetails(),
      payload: 'order_status_changed',
    );
  }

  /// ==========================
  /// ❤️ FAVORITE REMINDER (20:00)
  /// ==========================
  static Future<void> scheduleFavoriteReminder(
    int totalFavorite,
  ) async {
    if (totalFavorite == 0) return;

    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      20,
      0,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _localNotif.zonedSchedule(
      1001,
      'Favorit Kamu ❤️',
      'Kamu punya $totalFavorite produk di favorit',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'favorite_reminder',
          'Favorite Reminder',
          importance: Importance.max,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('notif_sound'),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'favorite_reminder',
    );
  }

  /// ==========================
  /// INTERNAL HELPERS
  /// ==========================
  static Future<void> _showLocal({
    required String title,
    required String body,
  }) async {
    await _localNotif.show(
      _uniqueId(),
      title,
      body,
      _orderDetails(),
    );
  }

  static NotificationDetails _orderDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'boicell_order_channel',
        'Boicell Order Notification',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound('notif_sound'),
      ),
    );
  }

  static int _uniqueId() =>
      DateTime.now().millisecondsSinceEpoch ~/ 1000;

  static String _mapStatus(String status) {
    switch (status) {
      case 'processing':
        return 'sedang diproses';
      case 'repairing':
        return 'sedang diperbaiki';
      case 'completed':
        return 'telah selesai ✅';
      case 'canceled':
        return 'dibatalkan ❌';
      default:
        return status;
    }
  }
}
