class OnboardingStatus {
  final bool ownerDetailsCompleted;
  final bool restaurantDetailsCompleted;
  final bool addressDetailsCompleted;
  final bool cuisineSelectionCompleted;
  final bool documentUploadCompleted;
  final String nextStep;
  final String verificationStatus;

  OnboardingStatus({
    required this.ownerDetailsCompleted,
    required this.restaurantDetailsCompleted,
    required this.addressDetailsCompleted,
    required this.cuisineSelectionCompleted,
    required this.documentUploadCompleted,
    required this.nextStep,
    required this.verificationStatus,
  });

  factory OnboardingStatus.fromJson(Map<String, dynamic> json) {
    return OnboardingStatus(
      ownerDetailsCompleted: json['owner_details_completed'] ?? false,
      restaurantDetailsCompleted: json['restaurant_details_completed'] ?? false,
      addressDetailsCompleted: json['address_details_completed'] ?? false,
      cuisineSelectionCompleted: json['cuisine_selection_completed'] ?? false,
      documentUploadCompleted: json['document_upload_completed'] ?? false,
      nextStep: json['next_step'] ?? 'owner_details',
      verificationStatus: json['verification_status'] ?? 'pending',
    );
  }
}
