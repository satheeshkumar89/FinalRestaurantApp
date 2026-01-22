import 'package:http/http.dart' as http;
import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/address_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/document_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/kyc_status_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/profile_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_type_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/verification_status_model.dart';
import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/onboarding_status.dart';
import 'package:image_picker/image_picker.dart';

class ProfileRepository {
  final ApiClient _apiClient;

  ProfileRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<ApiResponse<ProfileModel>> getOwnerDetails() async {
    return await _apiClient.get<ProfileModel>(
      '/owner/details',
      fromJson: (json) => ProfileModel.fromJson(json),
    );
  }

  Future<ApiResponse<ProfileModel>> updateOwnerDetails({
    required String fullName,
    required String email,
  }) async {
    return await _apiClient.put<ProfileModel>(
      '/owner/details',
      body: {
        'full_name': fullName,
        'email': email,
      },
      fromJson: (json) => ProfileModel.fromJson(json),
    );
  }

  Future<ApiResponse<ProfileModel>> saveOwnerDetails({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    return await _apiClient.post<ProfileModel>(
      '/owner/details',
      body: {
        'full_name': fullName,
        'email': email,
        'phone_number': phoneNumber,
      },
      fromJson: (json) => ProfileModel.fromJson(json),
    );
  }

  Future<ApiResponse<List<RestaurantTypeModel>>> getRestaurantTypes() async {
    return await _apiClient.get<List<RestaurantTypeModel>>(
      '/restaurant/types',
      fromJson: (json) {
        final typesList = json['types'] as List? ?? [];
        return typesList.map((e) => RestaurantTypeModel.fromJson(e)).toList();
      },
    );
  }

  Future<ApiResponse<RestaurantModel>> saveRestaurantDetails({
    required String restaurantName,
    required String restaurantType,
    required String fssaiLicenseNumber,
    required String openingTime,
    required String closingTime,
  }) async {
    return await _apiClient.post<RestaurantModel>(
      '/restaurant/create',
      body: {
        'restaurant_name': restaurantName,
        'restaurant_type': restaurantType,
        'fssai_license_number': fssaiLicenseNumber,
        'opening_time': openingTime,
        'closing_time': closingTime,
      },
      fromJson: (json) => RestaurantModel.fromJson(json),
    );
  }

  Future<ApiResponse<RestaurantModel>> getRestaurantDetails() async {
    return await _apiClient.get<RestaurantModel>(
      '/restaurant/details',
      fromJson: (json) => RestaurantModel.fromJson(json),
    );
  }

  Future<ApiResponse<List<MenuCategoryModel>>> getCuisines() async {
    return await _apiClient.get<List<MenuCategoryModel>>(
      '/menu/categories',
      fromJson: (json) {
        // Handle both direct list or object with categories key
        if (json is List) {
          return json.map((e) => MenuCategoryModel.fromJson(e)).toList();
        } else if (json is Map<String, dynamic> &&
            json.containsKey('categories')) {
          final list = json['categories'] as List? ?? [];
          return list.map((e) => MenuCategoryModel.fromJson(e)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<void>> saveCuisines({
    required List<int> cuisineIds,
  }) async {
    return await _apiClient.post<void>(
      '/restaurant/cuisines',
      body: {
        'cuisine_ids': cuisineIds,
      },
    );
  }

  Future<ApiResponse<AddressModel>> saveAddressDetails({
    required double latitude,
    required double longitude,
    required String addressLine1,
    required String addressLine2,
    required String city,
    required String state,
    required String pincode,
    required String landmark,
  }) async {
    return await _apiClient.post<AddressModel>(
      '/restaurant/address',
      body: {
        'latitude': latitude,
        'longitude': longitude,
        'address_line_1': addressLine1,
        'address_line_2': addressLine2,
        'city': city,
        'state': state,
        'pincode': pincode,
        'landmark': landmark,
      },
      fromJson: (json) => AddressModel.fromJson(json),
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> getPresignedUrl({
    required String documentType,
    required String filename,
    required String contentType,
  }) async {
    return await _apiClient.post<Map<String, dynamic>>(
      '/restaurant/documents/presigned-url',
      queryParameters: {
        'document_type': documentType,
        'filename': filename,
        'content_type': contentType,
      },
      body: {}, // Empty body for POST
    );
  }

  Future<ApiResponse<DocumentModel>> confirmDocumentUpload({
    required String documentType,
    required String fileKey,
    required String filename,
  }) async {
    return await _apiClient.post<DocumentModel>(
      '/restaurant/documents/confirm-upload',
      queryParameters: {
        'document_type': documentType,
        'file_key': fileKey,
        'filename': filename,
      },
      body: {}, // Empty body for POST
      fromJson: (json) => DocumentModel.fromJson(json),
    );
  }

  // Helper to upload file to S3 using the presigned URL
  Future<void> uploadFileToS3(
      String url, XFile file, String contentType) async {
    final bytes = await file.readAsBytes();

    final response = await http.put(
      Uri.parse(url),
      headers: {
        'Content-Type': contentType,
        'Content-Length': bytes.length.toString(),
      },
      body: bytes,
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to upload file to S3: ${response.statusCode} ${response.body}');
    }
  }

  Future<ApiResponse<KycStatusModel>> submitKyc() async {
    return await _apiClient.post<KycStatusModel>(
      '/restaurant/submit-kyc',
      body: {},
      fromJson: (json) => KycStatusModel.fromJson(json),
    );
  }

  Future<ApiResponse<VerificationStatusModel>> getVerificationStatus() async {
    return await _apiClient.get<VerificationStatusModel>(
      '/restaurant/verification-status',
      fromJson: (json) => VerificationStatusModel.fromJson(json),
    );
  }

  Future<ApiResponse<VerificationStatusModel>>
      refreshVerificationStatus() async {
    return await _apiClient.get<VerificationStatusModel>(
      '/restaurant/refresh-status',
      fromJson: (json) => VerificationStatusModel.fromJson(json),
    );
  }

  Future<ApiResponse<void>> updateRestaurantStatus({
    required bool isOpen,
  }) async {
    return await _apiClient.put<void>(
      '/restaurant/status',
      queryParameters: {
        'is_open': isOpen.toString(),
      },
    );
  }

  Future<ApiResponse<OnboardingStatus>> getOnboardingStatus() async {
    return await _apiClient.get<OnboardingStatus>(
      '/restaurant/onboarding-status',
      fromJson: (json) => OnboardingStatus.fromJson(json),
    );
  }
}
