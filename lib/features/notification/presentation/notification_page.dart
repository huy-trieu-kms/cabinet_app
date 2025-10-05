import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../widgets/secondary_scaffold.dart';
import '../../notification/providers/local_notification_service.dart';
import 'widgets/notification_list.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  Future<void> _requestPermission(BuildContext context) async {
    // Ask on demand (works for iOS/macOS/Android 13+)
    if (Platform.isAndroid) {
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã yêu cầu quyền thông báo (Android).'),
          ),
        );
      }
    } else {
      final ios = FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      final grantedIos = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      final granted = (grantedIos ?? false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              granted
                  ? 'Đã cấp quyền thông báo.'
                  : 'Chưa cấp quyền, hãy bật trong Cài đặt > Notifications.',
            ),
          ),
        );
      }
    }
  }

  void _sendTestNoti(BuildContext context) {
    LocalNotificationService.showNotification(
      title: '🔔 Thông báo thử',
      body:
          'Nếu bạn thấy thông báo này, local notifications đã hoạt động (foreground).',
      payload: '{"screen":"notifications"}',
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã gửi thông báo thử.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SecondaryScaffold(
      title: 'Thông báo',
      onBack: () => context.pop(),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _requestPermission(context),
                    icon: const Icon(Icons.verified_user_outlined),
                    label: const Text('Yêu cầu quyền'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _sendTestNoti(context),
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Gửi thông báo thử'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          const Expanded(child: NotificationList()),
        ],
      ),
    );
  }
}
