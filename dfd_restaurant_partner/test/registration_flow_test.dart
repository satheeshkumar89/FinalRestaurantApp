import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/address_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/document_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/kyc_status_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/onboarding_status.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/profile_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_type_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/verification_status_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/repositories/profile_repository.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

// Manual Mock for ProfileRepository
class MockProfileRepository implements ProfileRepository {
  @override
  Future<ApiResponse<ProfileModel>> getOwnerDetails() async {
    return ApiResponse(
      success: true,
      message: 'Success',
      data: ProfileModel(
        id: 1,
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '+919999999999',
        isActive: true,
        createdAt: '2023-01-01',
      ),
    );
  }

  @override
  Future<ApiResponse<ProfileModel>> saveOwnerDetails({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    return ApiResponse(
      success: true,
      message: 'Owner details saved',
      data: ProfileModel(
        id: 1,
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        isActive: true,
        createdAt: '2023-01-01',
      ),
    );
  }

  @override
  Future<ApiResponse<RestaurantModel>> saveRestaurantDetails({
    required String restaurantName,
    required String restaurantType,
    required String fssaiLicenseNumber,
    required String openingTime,
    required String closingTime,
  }) async {
    return ApiResponse(
      success: true,
      message: 'Restaurant details saved',
      data: RestaurantModel(
        id: 1,
        restaurantName: restaurantName,
        restaurantType: restaurantType,
        fssaiLicenseNumber: fssaiLicenseNumber,
        openingTime: openingTime,
        closingTime: closingTime,
        isActive: true,
        isOpen: false,
        averageRating: '0.0',
        verificationStatus: 'pending',
        createdAt: '2023-01-01',
      ),
    );
  }

  @override
  Future<ApiResponse<void>> saveCuisines(
      {required List<int> cuisineIds}) async {
    return ApiResponse(success: true, message: 'Cuisines saved', data: null);
  }

  @override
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
    return ApiResponse(
      success: true,
      message: 'Address saved',
      data: AddressModel(
        id: 1,
        latitude: latitude.toString(),
        longitude: longitude.toString(),
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        state: state,
        pincode: pincode,
        landmark: landmark,
      ),
    );
  }

  @override
  Future<ApiResponse<KycStatusModel>> submitKyc() async {
    return ApiResponse(
      success: true,
      message: 'KYC Submitted',
      data: KycStatusModel(status: 'submitted'),
    );
  }

  @override
  Future<ApiResponse<void>> updateRestaurantStatus(
      {required bool isOpen}) async {
    return ApiResponse(success: true, message: 'Status updated', data: null);
  }

  // Implement other methods with dummy returns or throws if not used in test
  @override
  Future<ApiResponse<List<MenuCategoryModel>>> getCuisines() async =>
      ApiResponse(success: true, message: 'Success', data: []);
  @override
  Future<ApiResponse<RestaurantModel>> getRestaurantDetails() async =>
      ApiResponse(success: true, message: 'Success', data: null);
  @override
  Future<ApiResponse<List<RestaurantTypeModel>>> getRestaurantTypes() async =>
      ApiResponse(success: true, message: 'Success', data: []);
  @override
  Future<ApiResponse<VerificationStatusModel>> getVerificationStatus() async =>
      ApiResponse(success: true, message: 'Success', data: null);
  @override
  Future<ApiResponse<VerificationStatusModel>>
      refreshVerificationStatus() async =>
          ApiResponse(success: true, message: 'Success', data: null);
  @override
  Future<ApiResponse<ProfileModel>> updateOwnerDetails(
          {required String fullName, required String email}) async =>
      ApiResponse(success: true, message: 'Success', data: null);
  @override
  Future<ApiResponse<Map<String, dynamic>>> getPresignedUrl({
    required String documentType,
    required String filename,
    required String contentType,
  }) async {
    return ApiResponse(
      success: true,
      message: 'Presigned URL generated',
      data: {
        'upload_url': 'https://mock-s3-url.com',
        'file_key': 'mock_file_key',
      },
    );
  }

  @override
  Future<ApiResponse<DocumentModel>> confirmDocumentUpload({
    required String documentType,
    required String fileKey,
    required String filename,
  }) async {
    return ApiResponse(
      success: true,
      message: 'Document confirmed',
      data: DocumentModel(
        documentType: documentType,
        fileUrl: 'https://mock-s3-url.com/$fileKey',
      ),
    );
  }

  @override
  Future<void> uploadFileToS3(
      String url, XFile file, String contentType) async {
    // Mock upload
    return;
  }

  @override
  Future<ApiResponse<OnboardingStatus>> getOnboardingStatus() async {
    return ApiResponse(
      success: true,
      message: 'Success',
      data: OnboardingStatus(
        ownerDetailsCompleted: true,
        restaurantDetailsCompleted: true,
        addressDetailsCompleted: true,
        cuisineSelectionCompleted: true,
        documentUploadCompleted: false,
        nextStep: 'document_upload',
        verificationStatus: 'pending',
      ),
    );
  }
}

void main() {
  group('Registration Flow Tests', () {
    late ProfileBloc profileBloc;
    late MockProfileRepository mockRepository;

    setUp(() {
      mockRepository = MockProfileRepository();
      profileBloc = ProfileBloc(profileRepository: mockRepository);
    });

    tearDown(() {
      profileBloc.close();
    });

    test('Full Registration Flow', () async {
      // 1. Save Owner Details
      profileBloc.add(const SaveOwnerDetails(
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '+919999999999',
      ));

      await expectLater(
        profileBloc.stream,
        emitsInOrder([
          isA<ProfileLoading>(),
          isA<ProfileLoaded>(),
        ]),
      );

      // 2. Save Restaurant Details
      profileBloc.add(const SaveRestaurantDetails(
        restaurantName: 'Test Resto',
        restaurantType: 'restaurant',
        fssaiLicenseNumber: '12345678901234',
        openingTime: '09:00',
        closingTime: '22:00',
      ));

      await expectLater(
        profileBloc.stream,
        emitsInOrder([
          isA<ProfileLoading>(),
          isA<ProfileLoaded>(),
        ]),
      );

      // 3. Save Cuisines
      profileBloc.add(const SaveCuisines(cuisineIds: [1, 2]));

      await expectLater(
        profileBloc.stream,
        emitsInOrder([
          isA<ProfileLoading>(),
          isA<ProfileLoaded>(),
        ]),
      );

      // 4. Save Address
      profileBloc.add(const SaveAddressDetails(
        latitude: 12.0,
        longitude: 80.0,
        addressLine1: '123 St',
        addressLine2: '',
        city: 'City',
        state: 'State',
        pincode: '600000',
        landmark: '',
      ));

      await expectLater(
        profileBloc.stream,
        emitsInOrder([
          isA<ProfileLoading>(),
          isA<ProfileLoaded>(),
        ]),
      );

      // 5. Submit KYC
      profileBloc.add(const SubmitKyc());

      await expectLater(
        profileBloc.stream,
        emitsInOrder([
          isA<ProfileLoading>(),
          isA<ProfileLoaded>(),
        ]),
      );

      // 6. Go Live (Update Status)
      profileBloc.add(const UpdateRestaurantStatus(isOpen: true));

      await expectLater(
        profileBloc.stream,
        emitsInOrder([
          // Note: UpdateRestaurantStatus might not emit Loading if not explicitly handled or if it's quick,
          // but based on code it likely emits nothing or updates message in Loaded state.
          // Let's check the implementation. It does NOT emit loading. It emits Loaded with new message.
          isA<ProfileLoaded>(),
        ]),
      );
    });
  });
}
