class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() {
    return {'username': username, 'password': password};
  }
}

class LoginResponse {
  final String username;
  final String displayName;
  final String token;

  LoginResponse({
    required this.username,
    required this.displayName,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      token: json['token'] as String,
    );
  }
}

class GetOtpRequest {
  final String email;

  GetOtpRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }
}

class UpdatePasswordRequest {
  final String oldPassword;
  final String username;
  final String newPassword;
  final String otp;

  UpdatePasswordRequest({
    required this.oldPassword,
    required this.username,
    required this.newPassword,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'oldPassword': oldPassword,
      'username': username,
      'newPassword': newPassword,
      'otp': otp,
    };
  }
}
