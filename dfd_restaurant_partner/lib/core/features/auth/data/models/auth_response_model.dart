class AuthResponseModel {
  final String accessToken;
  final String tokenType;
  final OwnerModel owner;

  AuthResponseModel({
    required this.accessToken,
    required this.tokenType,
    required this.owner,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? '',
      owner: OwnerModel.fromJson(json['owner'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'owner': owner.toJson(),
    };
  }
}

class OwnerModel {
  final int id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final bool isActive;
  final String createdAt;

  OwnerModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.isActive,
    required this.createdAt,
  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      isActive: json['is_active'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}
