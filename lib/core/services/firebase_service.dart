import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/notification/data/notification_model.dart';
import '../../features/notification/providers/notification_provider.dart';

class FirebaseService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static FirebaseMessaging get messaging => _messaging;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> registerAndSendFirebaseToken(Ref ref) async {
    String? fcmToken;
    await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    DeviceType deviceType = Platform.isIOS
        ? DeviceType.IOs
        : DeviceType.Android;
    if (Platform.isIOS) {
      final apnsToken = await _messaging.getAPNSToken();
      if (apnsToken == null || apnsToken.isEmpty) {
        fcmToken = await _messaging.getToken();
      } else {
        fcmToken = apnsToken;
      }
    } else {
      fcmToken = await _messaging.getToken();
    }
    if (fcmToken != null && fcmToken.isNotEmpty) {
      final notificationRepo = ref.read(notificationRepositoryProvider);
      final req = RegisterFirebaseToken(
        deviceToken: fcmToken,
        type: deviceType,
      );
      await notificationRepo.registerFirebaseToken(req);
    } else {
      throw Exception('Failed to get FCM token');
    }
  }

  static Future<void> showLocalNotification(String? title, String? body) async {
    const androidDetails = AndroidNotificationDetails(
      'cabinet_channel',
      'Cabinet Notifications',
      channelDescription: 'Notifications for meeting updates and alerts',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _localNotifications.show(0, title, body, details);
  }

  /// Initializes Firebase Messaging and local notifications
  static Future<void> initialize(BuildContext context) async {
    if (_initialized) return;
    // Request permissions for iOS
    if (Platform.isIOS) {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
    }
    // Init local notifications
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _localNotifications.initialize(settings);

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification != null) {
        showLocalNotification(notification.title, notification.body);
      }
    });

    // Listen for background/tapped messages
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      // Handle navigation or logic when notification is tapped
      // Example: Navigator.of(context).pushNamed('/notifications');
    });

    _initialized = true;
  }
}
