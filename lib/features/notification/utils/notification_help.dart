import 'package:flutter/cupertino.dart';

enum NotificationType { meet, system, noticeBoard }

class NotificationTheme {
  static const radius = 14.0;
  static const hGap = 12.0;
  static const vGap = 8.0;

  static const titleStyle = TextStyle(
    fontSize: 16,
    height: 1.2,
    color: CupertinoColors.label,
    fontWeight: FontWeight.w500,
  );

  static const metaStyle = TextStyle(
    fontSize: 12.5,
    color: CupertinoColors.secondaryLabel,
  );

  static IconData icon(NotificationType t) {
    switch (t) {
      case NotificationType.meet:
        return CupertinoIcons.calendar_badge_plus;
      case NotificationType.system:
        return CupertinoIcons.gear_alt;
      case NotificationType.noticeBoard:
        return CupertinoIcons.doc_text;
    }
  }

  static Color tint(NotificationType t) {
    switch (t) {
      case NotificationType.meet:
        return CupertinoColors.systemBlue;
      case NotificationType.system:
        return CupertinoColors.systemGrey;
      case NotificationType.noticeBoard:
        return CupertinoColors.systemOrange;
    }
  }
}

String friendlyDateTime(DateTime dt) {
  final now = DateTime.now();
  final d = DateTime(dt.year, dt.month, dt.day);
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final twoDays = today.subtract(const Duration(days: 2));
  String hhmm =
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  if (d == today) return 'Hôm nay • $hhmm';
  if (d == yesterday) return 'Hôm qua • $hhmm';
  if (d.isAfter(twoDays)) return '2 ngày trước • $hhmm';
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} • $hhmm';
}
