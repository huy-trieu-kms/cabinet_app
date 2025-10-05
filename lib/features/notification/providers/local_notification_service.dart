import 'dart:io';
import 'package:cabinet_app/core/logging/logging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  // Track shown notification ids to prevent duplicate popups
  static final Set<String> _shownIds = {};
  LocalNotificationService._();
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static int _nextId = 1;

  static const _androidInit = AndroidInitializationSettings(
    '@mipmap/ic_launcher',
  );
  static const _iosInit = DarwinInitializationSettings(
    // we’ll request explicitly below so we control timing
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'cabinet_channel',
    'Cabinet Notifications',
    description: 'Notifications for meeting updates and alerts',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  static Future<void> initialize() async {
    if (_initialized) return;

    final settings = const InitializationSettings(
      android: _androidInit,
      iOS: _iosInit,
      macOS: _iosInit,
    );

    await _plugin.initialize(settings);

    // Android: create channel
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // Ask for permission once at startup
    await requestPermissions();

    _initialized = true;
  }

  static Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      // Android 13+ runtime permission
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else if (Platform.isIOS || Platform.isMacOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      await _plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    int? id,
    String? notiId, // notification id for deduplication
  }) async {
    await initialize(); // safe if called multiple times

    final android = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'ticker',
      styleInformation: const BigTextStyleInformation(''),
      enableVibration: true,
      playSound: true,
    );

    // Foreground presentation on iOS/macOS
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: android, iOS: ios, macOS: ios);
    // Deduplicate by notiId if provided
    if (notiId != null && _shownIds.contains(notiId)) {
      logger.info(
        '[LocalNotificationService] duplicate notification ignored: $notiId',
      );
      return;
    }
    if (notiId != null) {
      _shownIds.add(notiId);
    }
    final nid = id ?? _nextId++; // don’t overwrite previous notifications
    await _plugin.show(nid, title, body, details, payload: payload);
  }

  static Future<void> cancelAll() => _plugin.cancelAll();
}
