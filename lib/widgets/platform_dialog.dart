import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onOk,
    VoidCallback? onCancel,
    String okText = 'OK',
    String cancelText = 'Cancel',
  }) {
    return showDialog(
      context: context,
      builder: (ctx) {
        return CupertinoAlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                if (onCancel != null) onCancel();
              },
              child: Text(cancelText),
            ),
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                onOk();
              },
              child: Text(okText),
            ),
          ],
        );
      },
    );
  }
}
