import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/change_password_repository.dart';
import '../data/change_password_models.dart';

final changePasswordProvider =
    NotifierProvider<ChangePasswordNotifier, ChangePasswordState>(
      ChangePasswordNotifier.new,
    );

class ChangePasswordState {
  final bool loading;
  final String? error;
  final bool success;

  ChangePasswordState({this.loading = false, this.error, this.success = false});

  ChangePasswordState copyWith({bool? loading, String? error, bool? success}) {
    return ChangePasswordState(
      loading: loading ?? this.loading,
      error: error,
      success: success ?? this.success,
    );
  }
}

class ChangePasswordNotifier extends Notifier<ChangePasswordState> {
  late final ChangePasswordRepository _repository;

  @override
  ChangePasswordState build() {
    _repository = ChangePasswordRepository(ref);
    return ChangePasswordState();
  }

  Future<void> getOtp({required String username}) async {
    state = state.copyWith(loading: true, error: null, success: false);
    try {
      final response = await _repository.getOtpResetPwd(username);
      if (response.isSuccessful == true) {
        state = state.copyWith(loading: false, success: true);
      } else {
        state = state.copyWith(
          loading: false,
          error: response.message ?? 'Gửi OTP thất bại',
        );
      }
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> resetPassword({
    required String username,
    required String oldPassword,
    required String newPassword,
    required String otpToken,
  }) async {
    state = state.copyWith(loading: true, error: null, success: false);
    try {
      final req = ForgotPasswordRequest(
        otpToken: otpToken,
        username: username,
        newPassword: newPassword,
        oldPassword: oldPassword,
      );
      final response = await _repository.resetPassword(req);
      if (response.isSuccessful == true) {
        state = state.copyWith(loading: false, success: true);
      } else {
        state = state.copyWith(
          loading: false,
          error: response.message ?? 'Đổi mật khẩu thất bại',
        );
      }
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}
