import 'package:equatable/equatable.dart';
import '../data/models/otp_response_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Initial state
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Loading state
class AuthLoading extends AuthState {
  const AuthLoading();
}

// OTP sent successfully
class OtpSent extends AuthState {
  final OtpResponseModel otpResponse;
  final String message;

  const OtpSent({
    required this.otpResponse,
    required this.message,
  });

  @override
  List<Object?> get props => [otpResponse, message];
}

// OTP verified and authenticated
class Authenticated extends AuthState {
  final String message;
  final bool isNewUser;

  const Authenticated({
    required this.message,
    this.isNewUser = false,
  });

  @override
  List<Object?> get props => [message, isNewUser];
}

// Not authenticated
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

// Error state
class AuthError extends AuthState {
  final String message;
  final int? statusCode;

  const AuthError({
    required this.message,
    this.statusCode,
  });

  @override
  List<Object?> get props => [message, statusCode];
}

// Logout success
class LogoutSuccess extends AuthState {
  final String message;

  const LogoutSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
