import 'package:flutter_riverpod/flutter_riverpod.dart';

class ErrorProvider extends Notifier<String?> {
  @override
  String? build() => null;

  void setError(String? message) {
    state = message;
  }

  void clearError() {
    state = null;
  }
}

final errorProvider = NotifierProvider<ErrorProvider, String?>(
  ErrorProvider.new,
);
