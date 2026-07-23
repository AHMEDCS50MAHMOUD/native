// lib/core/services/notification_service.dart
// NATIV — Push Notifications بـ Firebase Cloud Messaging
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// ─── Background handler (لازم يكون top-level function) ────────
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] Background message: ${message.messageId}');
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _fcm   = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  // Android notification channel
  static const _channel = AndroidNotificationChannel(
    'nativ_orders',
    'NATIV Orders',
    description: 'إشعارات الطلبات الجديدة',
    importance: Importance.max,
    playSound:  true,
  );

  // ─── Initialize ─────────────────────────────────────────────
  Future<void> initialize() async {
    // 1. طلب إذن الإشعارات
    await _fcm.requestPermission(
      alert:      true,
      badge:      true,
      sound:      true,
      provisional: false,
    );

    // 2. إعداد Local Notifications للـ Foreground
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit     = DarwinInitializationSettings();
    await _local.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        debugPrint('[Notification] Tapped: ${details.payload}');
      },
    );

    // 3. إنشاء الـ Channel على Android
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // 4. Background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 5. Foreground handler — لما التطبيق مفتوح
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 6. لما الإشعار يفتح التطبيق من Background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpened);

    // 7. اشترك في topic الأدمن
    await subscribeAdmin();

    debugPrint('[FCM] Initialized ✅');
  }

  // ─── Subscribe / Unsubscribe ─────────────────────────────────
  Future<void> subscribeAdmin() async {
    await _fcm.subscribeToTopic('nativ_admin');
    debugPrint('[FCM] Subscribed to nativ_admin');
  }

  Future<void> unsubscribeAdmin() async {
    await _fcm.unsubscribeFromTopic('nativ_admin');
    debugPrint('[FCM] Unsubscribed from nativ_admin');
  }

  // ─── Get FCM Token ───────────────────────────────────────────
  Future<String?> getToken() async {
    final token = await _fcm.getToken();
    debugPrint('[FCM] Token: $token');
    return token;
  }

  // ─── Foreground message handler ──────────────────────────────
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('[FCM] Foreground: ${message.notification?.title}');
    final notification = message.notification;
    if (notification == null) return;

    _local.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance:         Importance.max,
          priority:           Priority.high,
          icon:               '@mipmap/ic_launcher',
          color:              const Color(0xFFC9A84C), // NATIV Gold
          styleInformation: BigTextStyleInformation(notification.body ?? ''),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['orderId'],
    );
  }

  void _handleMessageOpened(RemoteMessage message) {
    debugPrint('[FCM] Opened from notification: ${message.data}');
    // هنا ممكن تروح لشاشة الطلبات في الأدمن
  }

  // ─── Send local test notification ────────────────────────────
  Future<void> showTestNotification() async {
    await _local.show(id: 0,
      title: '🛍️ طلب جديد — NATIV',
      body: 'وردك طلب جديد من محمد أحمد — 650 جنيه',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id, _channel.name,
          importance: Importance.max,
          priority:   Priority.high,
          color:      const Color(0xFFC9A84C),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }
}