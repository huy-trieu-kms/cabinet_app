import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class ToastUtils {
  static void showSuccess(BuildContext context, String message) {
    toastification.show(
      context: context,
      description: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
      ),
      type: ToastificationType.success,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: const Duration(seconds: 2),
    );
  }

  static void showError(BuildContext context, String message) {
    toastification.show(
      context: context,
      description: Text(message),
      type: ToastificationType.error,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: const Duration(seconds: 2),
    );
  }

  static void showInfo(BuildContext context, String message) {
    toastification.show(
      context: context,
      description: Text(message, style: TextStyle(color: Colors.white)),
      type: ToastificationType.info,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: const Duration(seconds: 2),
    );
  }
}
