import 'package:equatable/equatable.dart';

class VerificationStatusModel extends Equatable {
  final String status;
  final String? verificationNotes;
  final String? updatedAt;

  const VerificationStatusModel({
    required this.status,
    this.verificationNotes,
    this.updatedAt,
  });

  factory VerificationStatusModel.fromJson(Map<String, dynamic> json) {
    return VerificationStatusModel(
      status: json['status'] ?? '',
      verificationNotes: json['verification_notes'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'verification_notes': verificationNotes,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => [status, verificationNotes, updatedAt];
}
