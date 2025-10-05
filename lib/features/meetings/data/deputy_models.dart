class Deputy {
  final String daiBieuId;
  final String hoVaTen;
  final String email;
  final String phoneNumber;
  final String donVi;

  Deputy({
    required this.daiBieuId,
    required this.hoVaTen,
    required this.email,
    required this.phoneNumber,
    required this.donVi,
  });

  factory Deputy.fromJson(Map<String, dynamic> json) {
    return Deputy(
      daiBieuId: json['daiBieuId'] as String,
      hoVaTen: json['hoVaTen'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String,
      donVi: json['donVi'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'daiBieuId': daiBieuId,
      'hoVaTen': hoVaTen,
      'email': email,
      'phoneNumber': phoneNumber,
      'donVi': donVi,
    };
  }
}

class DeputyDetail {
  final String odataContext;
  final String userId;
  final String typeUser;
  final String email;
  final String hoVaTen;
  final String phoneNumber;
  final bool isQuanTriDonVi;
  final String organizationId;
  final String id;
  final DateTime createdDate;

  DeputyDetail({
    required this.odataContext,
    required this.userId,
    required this.typeUser,
    required this.email,
    required this.hoVaTen,
    required this.phoneNumber,
    required this.isQuanTriDonVi,
    required this.organizationId,
    required this.id,
    required this.createdDate,
  });

  factory DeputyDetail.fromJson(Map<String, dynamic> json) {
    return DeputyDetail(
      odataContext: json['@odata.context'] as String,
      userId: json['userId'] as String,
      typeUser: json['typeUser'] as String,
      email: json['email'] as String,
      hoVaTen: json['hoVaTen'] as String,
      phoneNumber: json['phoneNumber'] as String,
      isQuanTriDonVi: json['isQuanTriDonVi'] as bool,
      organizationId: json['organizationId'] as String,
      id: json['id'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '@odata.context': odataContext,
      'userId': userId,
      'typeUser': typeUser,
      'email': email,
      'hoVaTen': hoVaTen,
      'phoneNumber': phoneNumber,
      'isQuanTriDonVi': isQuanTriDonVi,
      'organizationId': organizationId,
      'id': id,
      'createdDate': createdDate.toIso8601String(),
    };
  }
}
