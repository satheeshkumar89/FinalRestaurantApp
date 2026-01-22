import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/address_model.dart';

class RestaurantModel {
  final int id;
  final String restaurantName;
  final String restaurantType;
  final String fssaiLicenseNumber;
  final String openingTime;
  final String closingTime;
  final bool isActive;
  final bool isOpen;
  final String averageRating;
  final String verificationStatus;
  final String createdAt;

  final AddressModel? address;
  final List<MenuCategoryModel>? cuisines;
  final Map<String, String>? documents;

  RestaurantModel({
    required this.id,
    required this.restaurantName,
    required this.restaurantType,
    required this.fssaiLicenseNumber,
    required this.openingTime,
    required this.closingTime,
    required this.isActive,
    required this.isOpen,
    required this.averageRating,
    required this.verificationStatus,
    required this.createdAt,
    this.address,
    this.cuisines,
    this.documents,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] ?? 0,
      restaurantName: json['restaurant_name'] ?? '',
      restaurantType: json['restaurant_type'] ?? '',
      fssaiLicenseNumber: json['fssai_license_number'] ?? '',
      openingTime: json['opening_time'] ?? '',
      closingTime: json['closing_time'] ?? '',
      isActive: json['is_active'] ?? false,
      isOpen: json['is_open'] ?? false,
      averageRating: json['average_rating']?.toString() ?? '0.0',
      verificationStatus: json['verification_status'] ?? '',
      createdAt: json['created_at'] ?? '',
      address: json['address'] != null
          ? AddressModel.fromJson(json['address'])
          : null,
      cuisines: json['cuisines'] != null
          ? (json['cuisines'] as List)
              .map((e) => MenuCategoryModel.fromJson(e))
              .toList()
          : null,
      documents: json['documents'] != null
          ? Map<String, String>.from(json['documents'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_name': restaurantName,
      'restaurant_type': restaurantType,
      'fssai_license_number': fssaiLicenseNumber,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'is_active': isActive,
      'is_open': isOpen,
      'average_rating': averageRating,
      'verification_status': verificationStatus,
      'created_at': createdAt,
      'address': address?.toJson(),
      'cuisines': cuisines?.map((e) => e.toJson()).toList(),
      'documents': documents,
    };
  }
}
