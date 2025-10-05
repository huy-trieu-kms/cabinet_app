class NotificationModel {
  final String userId;
  final String key;
  final String content;
  final String type; // 'system' | 'meet' | 'noticeBoard'
  final bool isNew;
  final String id;
  final DateTime createdDate;

  NotificationModel({
    required this.userId,
    required this.key,
    required this.content,
    required this.type,
    required this.isNew,
    required this.id,
    required this.createdDate,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Handle createdDate as ISO string, millis, or null
    final rawDate = json['createdDate'];
    DateTime created;
    if (rawDate is String) {
      created = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate is int) {
      // in case backend sends epoch millis
      created = DateTime.fromMillisecondsSinceEpoch(rawDate);
    } else {
      created = DateTime.now();
    }

    return NotificationModel(
      userId: json['userId'] as String? ?? '',
      key: json['key'] as String? ?? '',
      content: json['content'] as String? ?? '',
      type: json['type'] as String? ?? 'system',
      isNew: (json['isNew'] as bool?) ?? false,
      id: json['id'] as String? ?? '',
      createdDate: created,
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'key': key,
    'content': content,
    'type': type,
    'isNew': isNew,
    'id': id,
    'createdDate': createdDate.toIso8601String(),
  };
}

// ignore: constant_identifier_names
enum DeviceType { Android, IOs }

class RegisterFirebaseToken {
  String deviceToken;
  DeviceType type;

  RegisterFirebaseToken({required this.deviceToken, required this.type});

  Map<String, dynamic> toJson() => {
    'deviceToken': deviceToken,
    'type': type.name,
  };
}
