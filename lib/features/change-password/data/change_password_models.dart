import '../../forgot-password/data/forgot_password_models.dart';

class ForgotPasswordRequest extends ResetPasswordRequest {
  final String oldPassword;

  ForgotPasswordRequest({
    required super.otpToken,
    required super.username,
    required super.newPassword,
    required this.oldPassword,
  });

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['oldPassword'] = oldPassword;
    return json;
  }
}
