import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';

import '../models/otp_response_model.dart';
import '../models/auth_response_model.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // Send OTP to phone number
  Future<ApiResponse<OtpResponseModel>> sendOtp(String phoneNumber) async {
    return await _apiClient.post<OtpResponseModel>(
      '/auth/send-otp',
      body: {
        'phone_number': phoneNumber,
      },
      fromJson: (json) => OtpResponseModel.fromJson(json),
    );
  }

  // Verify OTP
  Future<ApiResponse<AuthResponseModel>> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    return await _apiClient.post<AuthResponseModel>(
      '/auth/verify-otp',
      body: {
        'phone_number': phoneNumber,
        'otp_code': otp,
      },
      fromJson: (json) => AuthResponseModel.fromJson(json),
    );
  }

  // Logout
  Future<ApiResponse<void>> logout() async {
    return await _apiClient.post<void>('/auth/logout');
  }

  // Set auth token
  void setAuthToken(String token) {
    _apiClient.setAuthToken(token);
  }

  // Clear auth token
  void clearAuthToken() {
    _apiClient.clearAuthToken();
  }
}
