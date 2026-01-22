import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {
  const LoadProfile();
}

class UpdateProfile extends ProfileEvent {
  final String fullName;
  final String email;

  const UpdateProfile({
    required this.fullName,
    required this.email,
  });

  @override
  List<Object?> get props => [fullName, email];
}

class SaveOwnerDetails extends ProfileEvent {
  final String fullName;
  final String email;
  final String phoneNumber;

  const SaveOwnerDetails({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [fullName, email, phoneNumber];
}

class LoadRestaurantTypes extends ProfileEvent {
  const LoadRestaurantTypes();
}

class LoadRestaurantDetails extends ProfileEvent {
  const LoadRestaurantDetails();
}

class SaveRestaurantDetails extends ProfileEvent {
  final String restaurantName;
  final String restaurantType;
  final String fssaiLicenseNumber;
  final String openingTime;
  final String closingTime;

  const SaveRestaurantDetails({
    required this.restaurantName,
    required this.restaurantType,
    required this.fssaiLicenseNumber,
    required this.openingTime,
    required this.closingTime,
  });

  @override
  List<Object?> get props => [
        restaurantName,
        restaurantType,
        fssaiLicenseNumber,
        openingTime,
        closingTime,
      ];
}

class LoadCuisines extends ProfileEvent {
  const LoadCuisines();
}

class SaveAddressDetails extends ProfileEvent {
  final double latitude;
  final double longitude;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String landmark;

  const SaveAddressDetails({
    required this.latitude,
    required this.longitude,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    required this.landmark,
  });

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        addressLine1,
        addressLine2,
        city,
        state,
        pincode,
        landmark,
      ];
}

class UploadDocument extends ProfileEvent {
  final XFile file;
  final String documentType;

  const UploadDocument({
    required this.file,
    required this.documentType,
  });

  @override
  List<Object?> get props => [file, documentType];
}

class SubmitKyc extends ProfileEvent {
  const SubmitKyc();
}

class LoadVerificationStatus extends ProfileEvent {
  const LoadVerificationStatus();
}

class RefreshVerificationStatus extends ProfileEvent {
  const RefreshVerificationStatus();
}

class SaveCuisines extends ProfileEvent {
  final List<int> cuisineIds;

  const SaveCuisines({required this.cuisineIds});

  @override
  List<Object?> get props => [cuisineIds];
}

class UpdateRestaurantStatus extends ProfileEvent {
  final bool isOpen;

  const UpdateRestaurantStatus({required this.isOpen});

  @override
  List<Object?> get props => [isOpen];
}

class CheckOnboardingStatus extends ProfileEvent {}
