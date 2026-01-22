class OtpResponseModel {
  final String phoneNumber;
  final String expiresIn;
  final String? otp; // Only in development
  final String? note;

  OtpResponseModel({
    required this.phoneNumber,
    required this.expiresIn,
    this.otp,
    this.note,
  });

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) {
    return OtpResponseModel(
      phoneNumber: json['phone_number'] ?? '',
      expiresIn: json['expires_in'] ?? '',
      otp: json['otp'],
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone_number': phoneNumber,
      'expires_in': expiresIn,
      if (otp != null) 'otp': otp,
      if (note != null) 'note': note,
    };
  }
}
