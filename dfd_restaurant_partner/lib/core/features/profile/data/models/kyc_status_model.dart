class KycStatusModel {
  final String status;

  KycStatusModel({required this.status});

  factory KycStatusModel.fromJson(Map<String, dynamic> json) {
    return KycStatusModel(
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
    };
  }
}
