import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum NotificationType { meet, system, noticeBoard }

class NotificationItem extends StatelessWidget {
  final String content;
  final DateTime createdDate;
  final NotificationType type;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const NotificationItem({
    super.key,
    required this.content,
    required this.createdDate,
    required this.type,
    this.onTap,
    this.onLongPress,
  });

  Color get _backgroundColor {
    switch (type) {
      case NotificationType.meet:
        return CupertinoColors.systemBlue.withOpacity(0.08);
      case NotificationType.system:
        return CupertinoColors.systemGrey5;
      case NotificationType.noticeBoard:
        return CupertinoColors.systemYellow.withOpacity(0.08);
    }
  }

  IconData get _icon {
    switch (type) {
      case NotificationType.meet:
        return CupertinoIcons.person_2;
      case NotificationType.system:
        return CupertinoIcons.gear;
      case NotificationType.noticeBoard:
        return CupertinoIcons.news;
    }
  }

  String get _typeLabel {
    switch (type) {
      case NotificationType.meet:
        return 'Cuộc họp';
      case NotificationType.system:
        return 'Hệ thống';
      case NotificationType.noticeBoard:
        return 'Bảng tin';
    }
  }

  String get _friendlyDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(createdDate.year, createdDate.month, createdDate.day);
    if (date == today) {
      return 'Hôm nay';
    } else if (date == today.subtract(const Duration(days: 1))) {
      return 'Hôm qua';
    } else {
      return '${createdDate.day}/${createdDate.month}/${createdDate.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: CupertinoColors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _icon,
                    size: 20,
                    color: CupertinoColors.activeBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            _typeLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CupertinoColors.activeBlue,
                            ),
                          ),
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12,
                              color: CupertinoColors.secondaryLabel,
                            ),
                          ),
                          Text(
                            _friendlyDate,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CupertinoColors.secondaryLabel,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
