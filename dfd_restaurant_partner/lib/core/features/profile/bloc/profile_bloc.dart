import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/profile_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_type_model.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/repositories/profile_repository.dart';
import 'package:dfd_restaurant_partner/core/network/api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileBloc({required ProfileRepository profileRepository})
      : _profileRepository = profileRepository,
        super(const ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<SaveOwnerDetails>(_onSaveOwnerDetails);
    on<LoadRestaurantTypes>(_onLoadRestaurantTypes);
    on<SaveRestaurantDetails>(_onSaveRestaurantDetails);
    on<LoadCuisines>(_onLoadCuisines);
    on<SaveAddressDetails>(_onSaveAddressDetails);
    on<UploadDocument>(_onUploadDocument);

    on<SubmitKyc>(_onSubmitKyc);
    on<LoadVerificationStatus>(_onLoadVerificationStatus);
    on<RefreshVerificationStatus>(_onRefreshVerificationStatus);
    on<LoadRestaurantDetails>(_onLoadRestaurantDetails);
    on<SaveCuisines>(_onSaveCuisines);
    on<UpdateRestaurantStatus>(_onUpdateRestaurantStatus);
    on<CheckOnboardingStatus>(_onCheckOnboardingStatus);
  }

  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.getOwnerDetails();

      if (response.success && response.data != null) {
        emit(ProfileLoaded(response.data!));
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.updateOwnerDetails(
        fullName: event.fullName,
        email: event.email,
      );

      if (response.success && response.data != null) {
        emit(ProfileLoaded(response.data!, message: response.message));
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onSaveOwnerDetails(
    SaveOwnerDetails event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.saveOwnerDetails(
        fullName: event.fullName,
        email: event.email,
        phoneNumber: event.phoneNumber,
      );

      if (response.success && response.data != null) {
        emit(ProfileLoaded(response.data!, message: response.message));
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onLoadRestaurantTypes(
    LoadRestaurantTypes event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileLoaded &&
        (state as ProfileLoaded).restaurantTypes != null) {
      return;
    }

    try {
      final response = await _profileRepository.getRestaurantTypes();

      if (response.success && response.data != null) {
        if (state is ProfileLoaded) {
          emit((state as ProfileLoaded)
              .copyWith(restaurantTypes: response.data));
        } else {
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              restaurantTypes: response.data,
            ));
          } else {
            emit(ProfileError(profileResponse.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onSaveRestaurantDetails(
    SaveRestaurantDetails event,
    Emitter<ProfileState> emit,
  ) async {
    ProfileModel? currentProfile;
    List<RestaurantTypeModel>? currentTypes;

    if (state is ProfileLoaded) {
      currentProfile = (state as ProfileLoaded).profile;
      currentTypes = (state as ProfileLoaded).restaurantTypes;
    }

    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.saveRestaurantDetails(
        restaurantName: event.restaurantName,
        restaurantType: event.restaurantType,
        fssaiLicenseNumber: event.fssaiLicenseNumber,
        openingTime: event.openingTime,
        closingTime: event.closingTime,
      );

      if (response.success && response.data != null) {
        if (currentProfile != null) {
          emit(ProfileLoaded(
            currentProfile,
            message: response.message,
            restaurantTypes: currentTypes,
          ));
        } else {
          // If profile is missing, try to fetch it or just emit success if possible
          // For now, assume profile exists as per flow
          // If not, we might need to fetch it.
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              message: response.message,
              restaurantTypes: currentTypes,
            ));
          } else {
            emit(ProfileError(response.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onLoadCuisines(
    LoadCuisines event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileLoaded && (state as ProfileLoaded).cuisines != null) {
      return;
    }

    try {
      final response = await _profileRepository.getCuisines();

      if (response.success && response.data != null) {
        if (state is ProfileLoaded) {
          emit((state as ProfileLoaded).copyWith(cuisines: response.data));
        } else {
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              cuisines: response.data,
            ));
          } else {
            emit(ProfileError(profileResponse.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onSaveCuisines(
    SaveCuisines event,
    Emitter<ProfileState> emit,
  ) async {
    ProfileModel? currentProfile;
    List<RestaurantTypeModel>? currentTypes;
    List<MenuCategoryModel>? currentCuisines;

    if (state is ProfileLoaded) {
      currentProfile = (state as ProfileLoaded).profile;
      currentTypes = (state as ProfileLoaded).restaurantTypes;
      currentCuisines = (state as ProfileLoaded).cuisines;
    }

    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.saveCuisines(
        cuisineIds: event.cuisineIds,
      );

      if (response.success) {
        if (currentProfile != null) {
          emit(ProfileLoaded(
            currentProfile,
            message: response.message,
            restaurantTypes: currentTypes,
            cuisines: currentCuisines,
          ));
        } else {
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              message: response.message,
              restaurantTypes: currentTypes,
              cuisines: currentCuisines,
            ));
          } else {
            emit(ProfileError(response.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onSaveAddressDetails(
    SaveAddressDetails event,
    Emitter<ProfileState> emit,
  ) async {
    ProfileModel? currentProfile;
    List<RestaurantTypeModel>? currentTypes;
    List<MenuCategoryModel>? currentCuisines;

    if (state is ProfileLoaded) {
      currentProfile = (state as ProfileLoaded).profile;
      currentTypes = (state as ProfileLoaded).restaurantTypes;
      currentCuisines = (state as ProfileLoaded).cuisines;
    }

    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.saveAddressDetails(
        latitude: event.latitude,
        longitude: event.longitude,
        addressLine1: event.addressLine1,
        addressLine2: event.addressLine2,
        city: event.city,
        state: event.state,
        pincode: event.pincode,
        landmark: event.landmark,
      );

      if (response.success && response.data != null) {
        if (currentProfile != null) {
          emit(ProfileLoaded(
            currentProfile,
            message: response.message,
            restaurantTypes: currentTypes,
            cuisines: currentCuisines,
          ));
        } else {
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              message: response.message,
              restaurantTypes: currentTypes,
              cuisines: currentCuisines,
            ));
          } else {
            emit(ProfileError(response.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onUploadDocument(
    UploadDocument event,
    Emitter<ProfileState> emit,
  ) async {
    ProfileModel? currentProfile;
    List<RestaurantTypeModel>? currentTypes;
    List<MenuCategoryModel>? currentCuisines;
    Map<String, String>? currentDocs;

    if (state is ProfileLoaded) {
      currentProfile = (state as ProfileLoaded).profile;
      currentTypes = (state as ProfileLoaded).restaurantTypes;
      currentCuisines = (state as ProfileLoaded).cuisines;
      currentDocs = (state as ProfileLoaded).uploadedDocuments;
    }

    emit(const ProfileLoading());

    try {
      final contentType = _getContentType(event.file.name);

      // 1. Get Presigned URL
      final presignedResponse = await _profileRepository.getPresignedUrl(
        documentType: event.documentType,
        filename: event.file.name,
        contentType: contentType,
      );

      if (!presignedResponse.success || presignedResponse.data == null) {
        emit(ProfileError(presignedResponse.message));
        return;
      }

      final uploadUrl = presignedResponse.data!['upload_url'];
      final fileKey = presignedResponse.data!['file_key'];

      // 2. Upload to S3
      await _profileRepository.uploadFileToS3(
          uploadUrl, event.file, contentType);

      // 3. Confirm Upload
      final response = await _profileRepository.confirmDocumentUpload(
        documentType: event.documentType,
        fileKey: fileKey,
        filename: event.file.name,
      );

      if (response.success && response.data != null) {
        final newDocs = Map<String, String>.from(currentDocs ?? {});
        newDocs[response.data!.documentType] = response.data!.fileUrl;

        if (currentProfile != null) {
          emit(ProfileLoaded(
            currentProfile,
            message: response.message,
            restaurantTypes: currentTypes,
            cuisines: currentCuisines,
            uploadedDocuments: newDocs,
          ));
        } else {
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              message: response.message,
              restaurantTypes: currentTypes,
              cuisines: currentCuisines,
              uploadedDocuments: newDocs,
            ));
          } else {
            emit(ProfileError(response.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onSubmitKyc(
    SubmitKyc event,
    Emitter<ProfileState> emit,
  ) async {
    ProfileModel? currentProfile;
    List<RestaurantTypeModel>? currentTypes;
    List<MenuCategoryModel>? currentCuisines;
    Map<String, String>? currentDocs;

    if (state is ProfileLoaded) {
      currentProfile = (state as ProfileLoaded).profile;
      currentTypes = (state as ProfileLoaded).restaurantTypes;
      currentCuisines = (state as ProfileLoaded).cuisines;
      currentDocs = (state as ProfileLoaded).uploadedDocuments;
    }

    emit(const ProfileLoading());

    try {
      final response = await _profileRepository.submitKyc();

      if (response.success) {
        if (currentProfile != null) {
          emit(ProfileLoaded(
            currentProfile,
            message: response.message,
            restaurantTypes: currentTypes,
            cuisines: currentCuisines,
            uploadedDocuments: currentDocs,
          ));
        } else {
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              message: response.message,
              restaurantTypes: currentTypes,
              cuisines: currentCuisines,
              uploadedDocuments: currentDocs,
            ));
          } else {
            emit(ProfileError(response.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onLoadVerificationStatus(
    LoadVerificationStatus event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final response = await _profileRepository.getVerificationStatus();

      if (response.success && response.data != null) {
        if (state is ProfileLoaded) {
          emit((state as ProfileLoaded)
              .copyWith(verificationStatus: response.data));
        } else {
          // If profile is not loaded, fetch it first
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              verificationStatus: response.data,
            ));
          } else {
            emit(ProfileError(profileResponse.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshVerificationStatus(
    RefreshVerificationStatus event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final response = await _profileRepository.refreshVerificationStatus();

      if (response.success && response.data != null) {
        if (state is ProfileLoaded) {
          emit((state as ProfileLoaded).copyWith(
            verificationStatus: response.data,
            message: response.message,
          ));
        } else {
          // If profile is not loaded, fetch it first
          final profileResponse = await _profileRepository.getOwnerDetails();
          if (profileResponse.success && profileResponse.data != null) {
            emit(ProfileLoaded(
              profileResponse.data!,
              verificationStatus: response.data,
              message: response.message,
            ));
          } else {
            emit(ProfileError(profileResponse.message));
          }
        }
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onLoadRestaurantDetails(
    LoadRestaurantDetails event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final response = await _profileRepository.getRestaurantDetails();

      if (response.success && response.data != null) {
        if (state is ProfileLoaded) {
          emit((state as ProfileLoaded)
              .copyWith(restaurantDetails: response.data));
        }
      } else {
        emit(ProfileError(response.message,
            statusCode: 404)); // Assuming 404 if not found
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateRestaurantStatus(
    UpdateRestaurantStatus event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final response = await _profileRepository.updateRestaurantStatus(
        isOpen: event.isOpen,
      );

      if (response.success) {
        if (state is ProfileLoaded) {
          emit((state as ProfileLoaded).copyWith(
            message: response.message,
          ));
        }
        // Optionally refresh status if needed
        add(const RefreshVerificationStatus());
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onCheckOnboardingStatus(
    CheckOnboardingStatus event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    try {
      final response = await _profileRepository.getOnboardingStatus();
      if (response.success && response.data != null) {
        emit(OnboardingStatusLoaded(response.data!));
      } else {
        emit(ProfileError(response.message));
      }
    } on ApiException catch (e) {
      emit(ProfileError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(ProfileError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  String _getContentType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }
}
