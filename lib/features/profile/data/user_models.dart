class UserInfo {
  final String email;
  final String displayName;
  final String role;
  final bool isChangePass;
  final List<String> nameRole;
  final List<String> displayRole;
  final String? organizationId;

  UserInfo({
    required this.email,
    required this.displayName,
    required this.role,
    required this.isChangePass,
    required this.nameRole,
    required this.displayRole,
    this.organizationId,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      role: json['role'] ?? '',
      isChangePass: json['isChangePass'] ?? false,
      nameRole: List<String>.from(json['nameRole'] ?? []),
      displayRole: List<String>.from(json['displayRole'] ?? []),
      organizationId: json['organizationId'],
    );
  }
}
