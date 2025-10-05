import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/api_response.dart';
import '../data/forgot_password_repository.dart';
import '../data/forgot_password_models.dart';
import '../../auth/data/auth_models.dart';

class ForgotPasswordViewModel extends AsyncNotifier<void> {
  late final ForgotPasswordRepository _repository;

  @override
  Future<void> build() async {
    _repository = ForgotPasswordRepository(ref);
    return;
  }

  Future<void> sendOtp(String email) async {
    state = const AsyncLoading();
    try {
      final req = GetOtpRequest(email: email);
      await _repository.sendOtpRequest(req);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<ApiResponse<ResetPasswordResponse>> resetPassword({
    required String userName,
    required String otp,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    try {
      final req = ResetPasswordRequest(
        otpToken: otp,
        username: userName,
        newPassword: newPassword,
      );
      final response = await _repository.resetPassword(req);
      return response;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final forgotPasswordViewModelProvider =
    AsyncNotifierProvider<ForgotPasswordViewModel, void>(
      ForgotPasswordViewModel.new,
    );
