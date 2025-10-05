class ResetPasswordRequest {
  final String otpToken;
  final String username;
  final String newPassword;

  ResetPasswordRequest({
    required this.otpToken,
    required this.username,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'otpToken': otpToken,
      'username': username,
      'newPassword': newPassword,
    };
  }
}

class ResetPasswordResponse {
  final String message;

  ResetPasswordResponse({required this.message});

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponse(message: json['message'] as String);
  }
}
