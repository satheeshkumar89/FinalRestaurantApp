import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_response.dart';
import 'api_exception.dart';

class ApiClient {
  final String baseUrl;
  final http.Client _client;
  String? _authToken;
  void Function()? onUnauthenticated;
  bool _isRedirecting = false;

  bool get isAuthenticated => _authToken != null;

  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.onUnauthenticated,
  }) : _client = client ?? http.Client();

  // Set authentication token
  void setAuthToken(String token) {
    _authToken = token;
    _isRedirecting = false; // Reset on new token
  }

  // Clear authentication token
  void clearAuthToken() {
    _authToken = null;
    _isRedirecting = false; // Reset on clear
  }

  // Get default headers
  Map<String, String> _getHeaders({Map<String, String>? additionalHeaders}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
      print('🔑 Auth Token attached: ${_authToken!.substring(0, 10)}...');
    } else {
      print('⚠️ No Auth Token available in ApiClient');
    }

    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  // Generic GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParameters,
      );

      print('🚀 GET Request: $uri');
      print('📋 Headers: ${_getHeaders(additionalHeaders: headers)}');

      final response = await _client.get(
        uri,
        headers: _getHeaders(additionalHeaders: headers),
      );

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      print('❌ GET Request Failed: $e');
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  // Generic POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParameters,
      );

      print('🚀 POST Request: $uri');
      print('📋 Headers: ${_getHeaders(additionalHeaders: headers)}');
      if (body != null) print('📦 Body: ${jsonEncode(body)}');

      final response = await _client.post(
        uri,
        headers: _getHeaders(additionalHeaders: headers),
        body: body != null ? jsonEncode(body) : null,
      );

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      print('❌ POST Request Failed: $e');
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  // Generic PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParameters,
      );

      print('🚀 PUT Request: $uri');
      print('📋 Headers: ${_getHeaders(additionalHeaders: headers)}');
      if (body != null) print('📦 Body: ${jsonEncode(body)}');

      final response = await _client.put(
        uri,
        headers: _getHeaders(additionalHeaders: headers),
        body: body != null ? jsonEncode(body) : null,
      );

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      print('❌ PUT Request Failed: $e');
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  // Generic DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');

      print('🚀 DELETE Request: $uri');
      print('📋 Headers: ${_getHeaders(additionalHeaders: headers)}');

      final response = await _client.delete(
        uri,
        headers: _getHeaders(additionalHeaders: headers),
      );

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      print('❌ DELETE Request Failed: $e');
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  // Handle API response
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic)? fromJson,
  ) {
    final statusCode = response.statusCode;
    final body = response.body;

    print("📥 API Response [$statusCode] => ${response.request?.url}");
    print("📄 Raw Body: $body");

    // Parse JSON response
    dynamic jsonResponse;
    try {
      jsonResponse = jsonDecode(body);
    } catch (e) {
      print("❌ Failed to parse JSON response: $e");
      throw ApiException(
        message: 'Failed to parse response',
        statusCode: statusCode,
      );
    }

    // Handle successful responses (200-299)
    if (statusCode >= 200 && statusCode < 300) {
      print("✅ API SUCCESS [$statusCode] => ${response.request?.url}");
      print("🔵 Response Body: $jsonResponse");

      // Check if response follows the standard wrapper format
      if (jsonResponse is Map<String, dynamic> &&
          jsonResponse.containsKey('success')) {
        return ApiResponse<T>.fromJson(
          jsonResponse,
          fromJson,
        );
      }

      // If not wrapped, treat the entire response as data
      // and assume success since status code is 2xx
      return ApiResponse<T>(
        success: true,
        message: 'Success',
        data: fromJson != null ? fromJson(jsonResponse) : jsonResponse as T?,
      );
    }

    // Handle error responses
    print("❌ API ERROR [$statusCode] => ${response.request?.url}");
    print("🔴 Error Body: $jsonResponse");

    // Clear session and move to login if unauthenticated
    if (statusCode == 401 || statusCode == 403) {
      if (!_isRedirecting && onUnauthenticated != null) {
        _isRedirecting = true;
        onUnauthenticated!();
      }
    }

    // Handle error responses
    String errorMessage = 'Unknown error occurred';
    if (jsonResponse is Map<String, dynamic>) {
      if (jsonResponse.containsKey('message')) {
        errorMessage = jsonResponse['message'];
      } else if (jsonResponse.containsKey('detail')) {
        errorMessage = jsonResponse['detail'];
      }
    }

    throw ApiException(
      message: errorMessage,
      statusCode: statusCode,
      errors:
          jsonResponse is Map<String, dynamic> ? jsonResponse['errors'] : null,
    );
  }

  // Dispose client
  void dispose() {
    _client.close();
  }
}
