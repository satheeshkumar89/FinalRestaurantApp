import 'package:dfd_restaurant_partner/core/network/api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/auth_repository.dart';
import '../../../services/token_storage.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../notifications/data/repositories/notification_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;
  final NotificationRepository _notificationRepository;

  AuthBloc({
    required AuthRepository authRepository,
    required TokenStorage tokenStorage,
    required NotificationRepository notificationRepository,
  })  : _authRepository = authRepository,
        _tokenStorage = tokenStorage,
        _notificationRepository = notificationRepository,
        super(const AuthInitial()) {
    // Handle send OTP event
    on<SendOtpRequested>(_onSendOtpRequested);

    // Handle verify OTP event
    on<VerifyOtpRequested>(_onVerifyOtpRequested);

    // Handle logout event
    on<LogoutRequested>(_onLogoutRequested);

    // Handle check auth status event
    on<CheckAuthStatus>(_onCheckAuthStatus);

    // Handle reset auth state event
    on<ResetAuthState>(_onResetAuthState);
  }

  // Send OTP handler
  Future<void> _onSendOtpRequested(
    SendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final response = await _authRepository.sendOtp(event.phoneNumber);

      if (response.success && response.data != null) {
        emit(OtpSent(
          otpResponse: response.data!,
          message: response.message,
        ));
      } else {
        emit(AuthError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(AuthError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(AuthError(message: 'An unexpected error occurred: ${e.toString()}'));
    }
  }

  // Verify OTP handler
  Future<void> _onVerifyOtpRequested(
    VerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final response = await _authRepository.verifyOtp(
        phoneNumber: event.phoneNumber,
        otp: event.otp,
      );

      if (response.success && response.data != null) {
        // Save access token and owner info to local storage
        await _tokenStorage.saveToken(response.data!.accessToken);
        await _tokenStorage.saveOwnerInfo(
          id: response.data!.owner.id,
          name: response.data!.owner.fullName,
        );

        // Set token in API client
        _authRepository.setAuthToken(response.data!.accessToken);

        // Register FCM Token
        final fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          await _notificationRepository.registerDeviceToken(fcmToken);
        }

        // Check if user is new (assuming empty name means new user)
        final isNewUser = response.data!.owner.fullName.isEmpty;

        emit(Authenticated(
          message: response.message,
          isNewUser: isNewUser,
        ));
      } else {
        emit(AuthError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(AuthError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(AuthError(message: 'An unexpected error occurred: ${e.toString()}'));
    }
  }

  // Logout handler
  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final response = await _authRepository.logout();
      await _tokenStorage.clearAll();
      _authRepository.clearAuthToken();
      emit(LogoutSuccess(message: response.message));
      emit(const Unauthenticated());
    } on ApiException catch (e) {
      // Even if logout fails on server, clear local state
      emit(AuthError(
        message: e.message,
        statusCode: e.statusCode,
      ));
      emit(const Unauthenticated());
    } catch (e) {
      await _tokenStorage.clearAll();
      _authRepository.clearAuthToken();
      emit(const Unauthenticated());
    }
  }

  // Check auth status handler
  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    final token = await _tokenStorage.getToken();
    if (token != null) {
      _authRepository.setAuthToken(token);

      // Register FCM Token on resume/check
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await _notificationRepository.registerDeviceToken(fcmToken);
      }

      emit(const Authenticated(message: 'Welcome back!'));
    } else {
      emit(const Unauthenticated());
    }
  }

  // Reset auth state handler
  Future<void> _onResetAuthState(
    ResetAuthState event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInitial());
  }
}
