import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/profile_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_type_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/verification_status_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/onboarding_status.dart';
import 'package:equatable/equatable.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final ProfileModel profile;
  final String? message;
  final List<RestaurantTypeModel>? restaurantTypes;
  final List<MenuCategoryModel>? cuisines;
  final Map<String, String>? uploadedDocuments;
  final VerificationStatusModel? verificationStatus;
  final RestaurantModel? restaurantDetails;

  const ProfileLoaded(
    this.profile, {
    this.message,
    this.restaurantTypes,
    this.cuisines,
    this.uploadedDocuments,
    this.verificationStatus,
    this.restaurantDetails,
  });

  ProfileLoaded copyWith({
    ProfileModel? profile,
    String? message,
    List<RestaurantTypeModel>? restaurantTypes,
    List<MenuCategoryModel>? cuisines,
    Map<String, String>? uploadedDocuments,
    VerificationStatusModel? verificationStatus,
    RestaurantModel? restaurantDetails,
  }) {
    return ProfileLoaded(
      profile ?? this.profile,
      message: message ?? this.message,
      restaurantTypes: restaurantTypes ?? this.restaurantTypes,
      cuisines: cuisines ?? this.cuisines,
      uploadedDocuments: uploadedDocuments ?? this.uploadedDocuments,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      restaurantDetails: restaurantDetails ?? this.restaurantDetails,
    );
  }

  @override
  List<Object?> get props => [
        profile,
        message,
        restaurantTypes,
        cuisines,
        uploadedDocuments,
        verificationStatus,
        restaurantDetails,
      ];
}

class ProfileError extends ProfileState {
  final String message;
  final int? statusCode;

  const ProfileError(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class OnboardingStatusLoaded extends ProfileState {
  final OnboardingStatus status;
  const OnboardingStatusLoaded(this.status);

  @override
  List<Object?> get props => [status];
}
