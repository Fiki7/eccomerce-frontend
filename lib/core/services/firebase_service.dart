// lib/core/services/firebase_service.dart
// ════════════════════════════════════════════════════════════════════════════
// FIREBASE SERVICE — FCM Push Notification + Firestore (opsional)
// ════════════════════════════════════════════════════════════════════════════
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_service.dart';

// ── Background handler (harus top-level function) ─────────────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('🔔 [BG] Notifikasi diterima: ${message.notification?.title}');
  await FirebaseService._showLocalNotification(message);
}

// ── Channel Android ────────────────────────────────────────────────────────
const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'adminpanel_high_importance',
  'AdminPanel Notifikasi',
  description: 'Notifikasi penting dari AdminPanel Pro',
  importance: Importance.high,
  playSound: true,
  enableVibration: true,
);

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  // Callback ketika notif di-tap (untuk navigasi)
  Function(Map<String, dynamic>)? onNotificationTap;

  // ── INIT ─────────────────────────────────────────────────────────────────
  Future<void> initialize() async {
    // 1. Setup local notifications
    await _setupLocalNotifications();

    // 2. Minta permission
    await _requestPermission();

    // 3. Ambil + simpan token
    await _initToken();

    // 4. Setup listener
    _setupListeners();

    debugPrint('✅ FirebaseService initialized, token: $_fcmToken');
  }

  // ── SETUP LOCAL NOTIFICATIONS ────────────────────────────────────────────
  Future<void> _setupLocalNotifications() async {
    // Android
    await _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotif.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        // User tap notifikasi lokal
        if (details.payload != null) {
          try {
            final data = jsonDecode(details.payload!) as Map<String, dynamic>;
            onNotificationTap?.call(data);
          } catch (_) {}
        }
      },
    );
  }

  // ── REQUEST PERMISSION ───────────────────────────────────────────────────
  Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      criticalAlert: false,
    );
    debugPrint('🔐 Permission status: ${settings.authorizationStatus.name}');
  }

  // ── INIT TOKEN ───────────────────────────────────────────────────────────
  Future<void> _initToken() async {
    try {
      _fcmToken = await _fcm.getToken();
      if (_fcmToken != null) {
        await _saveTokenLocally(_fcmToken!);
        await _sendTokenToServer(_fcmToken!);
      }

      // Dengarkan refresh token
      _fcm.onTokenRefresh.listen((newToken) async {
        _fcmToken = newToken;
        await _saveTokenLocally(newToken);
        await _sendTokenToServer(newToken);
        debugPrint('🔄 FCM Token diperbarui: $newToken');
      });
    } catch (e) {
      debugPrint('❌ Gagal ambil FCM token: $e');
    }
  }

  // ── SETUP LISTENERS ──────────────────────────────────────────────────────
  void _setupListeners() {
    // Foreground: app aktif, tampilkan local notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('🔔 [FG] ${message.notification?.title}');
      _showLocalNotification(message);
    });

    // Background → tap notifikasi
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('👆 Notif di-tap dari background: ${message.data}');
      onNotificationTap?.call(message.data);
    });

    // Terminated → tap notifikasi
    _fcm.getInitialMessage().then((message) {
      if (message != null) {
        debugPrint('🚀 App dibuka dari notif: ${message.data}');
        Future.delayed(const Duration(seconds: 1), () {
          onNotificationTap?.call(message.data);
        });
      }
    });

    // Background handler (top-level)
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  // ── SHOW LOCAL NOTIFICATION ──────────────────────────────────────────────
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final localNotif = FlutterLocalNotificationsPlugin();
    final notification = message.notification;
    if (notification == null) return;

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(
        notification.body ?? '',
        contentTitle: notification.title,
      ),
    );

    await localNotif.show(
      message.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  // ── SAVE TOKEN LOCALLY ───────────────────────────────────────────────────
  Future<void> _saveTokenLocally(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token', token);
  }

  // ── SEND TOKEN TO LARAVEL SERVER ─────────────────────────────────────────
  Future<void> _sendTokenToServer(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('auth_token');
      if (authToken == null) return; // Belum login

      await ApiService.instance.post(
        '/device-tokens',
        data: {
          'token': token,
          'platform':
              defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
          'device_name': 'Flutter App',
        },
      );
      debugPrint('✅ FCM token berhasil dikirim ke server');
    } catch (e) {
      debugPrint('⚠️ Gagal kirim token ke server: $e');
    }
  }

  // ── SUBSCRIBE / UNSUBSCRIBE TOPIC ────────────────────────────────────────
  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
    debugPrint('✅ Subscribed ke topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
    debugPrint('✅ Unsubscribed dari topic: $topic');
  }

  // Topic standar AdminPanel
  Future<void> subscribeAdminTopics(String role) async {
    await subscribeToTopic('all_users');
    if (role == 'super_admin' || role == 'admin') {
      await subscribeToTopic('admin_alerts');
      await subscribeToTopic('new_orders');
      await subscribeToTopic('low_stock');
      await subscribeToTopic('new_reviews');
    }
    if (role == 'super_admin') {
      await subscribeToTopic('super_admin_only');
      await subscribeToTopic('system_alerts');
    }
  }

  Future<void> unsubscribeAllTopics() async {
    for (final topic in [
      'all_users',
      'admin_alerts',
      'new_orders',
      'low_stock',
      'new_reviews',
      'super_admin_only',
      'system_alerts'
    ]) {
      await unsubscribeFromTopic(topic);
    }
  }

  // ── DELETE TOKEN (saat logout) ────────────────────────────────────────────
  Future<void> deleteToken() async {
    try {
      await _fcm.deleteToken();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('fcm_token');
      _fcmToken = null;
      debugPrint('✅ FCM token dihapus');
    } catch (e) {
      debugPrint('⚠️ Gagal hapus token: $e');
    }
  }

  // ── HELPER: Navigasi dari data notif ─────────────────────────────────────
  static String? getRouteFromNotification(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    final id = data['id'] as String?;

    switch (type) {
      case 'new_order':
        return id != null ? '/orders/$id' : '/orders';
      case 'payment_confirmed':
        return id != null ? '/orders/$id' : '/finance';
      case 'low_stock':
        return id != null ? '/products/$id' : '/inventory';
      case 'new_review':
        return id != null ? '/reviews/$id' : '/reviews';
      case 'new_customer':
        return id != null ? '/customers/$id' : '/customers';
      case 'shipping_update':
        return id != null ? '/shipping/$id' : '/shipping';
      case 'system_alert':
        return '/notifications';
      default:
        return '/notifications';
    }
  }
}
