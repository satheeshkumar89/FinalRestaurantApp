import 'package:http/http.dart' as http;
import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';
import '../models/menu_models.dart';

class MenuRepository {
  final ApiClient _apiClient;

  MenuRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Fetch menu items grouped by categories
  Future<ApiResponse<MenuDataModel>> getMenuItemsGrouped() async {
    return await _apiClient.get<MenuDataModel>(
      '/menu/items/grouped',
      fromJson: (json) => MenuDataModel.fromJson(json),
    );
  }

  /// Fetch all menu categories
  Future<ApiResponse<List<MenuCategoryModel>>> getCategories() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/menu/categories',
      fromJson: (json) => json,
    );

    if (response.success && response.data != null) {
      final categoriesData = response.data!['categories'] as List<dynamic>?;
      final categories = categoriesData
              ?.map((cat) =>
                  MenuCategoryModel.fromJson(cat as Map<String, dynamic>))
              .toList() ??
          [];

      return ApiResponse<List<MenuCategoryModel>>(
        success: true,
        message: response.message,
        data: categories,
      );
    }

    return ApiResponse<List<MenuCategoryModel>>(
      success: false,
      message: response.message,
      data: null,
    );
  }

  /// Toggle menu item availability
  Future<ApiResponse<MenuItemModel>> toggleItemAvailability(
      int itemId, bool isAvailable) async {
    return await _apiClient.put<MenuItemModel>(
      '/menu/item/availability/$itemId',
      body: {'is_available': isAvailable},
      fromJson: (json) => MenuItemModel.fromJson(json),
    );
  }

  /// Add a new menu item
  Future<ApiResponse<MenuItemModel>> addMenuItem(
      Map<String, dynamic> itemData) async {
    return await _apiClient.post<MenuItemModel>(
      '/menu/item/add',
      body: itemData,
      fromJson: (json) => MenuItemModel.fromJson(json),
    );
  }

  /// Update an existing menu item
  Future<ApiResponse<MenuItemModel>> updateMenuItem(
      int itemId, Map<String, dynamic> itemData) async {
    return await _apiClient.put<MenuItemModel>(
      '/menu/item/update/$itemId',
      body: itemData,
      fromJson: (json) => MenuItemModel.fromJson(json),
    );
  }

  /// Mark menu item as out of stock
  Future<ApiResponse<MenuItemModel>> markItemOutOfStock(int itemId) async {
    return await _apiClient.put<MenuItemModel>(
      '/menu/item/out-of-stock/$itemId',
      fromJson: (json) => MenuItemModel.fromJson(json),
    );
  }

  /// Get presigned URL for menu item image upload
  Future<ApiResponse<Map<String, dynamic>>> getPresignedUrl({
    required String filename,
    required String contentType,
  }) async {
    return await _apiClient.post<Map<String, dynamic>>(
      '/restaurant/documents/presigned-url',
      queryParameters: {
        'document_type': 'menu_item_image',
        'filename': filename,
        'content_type': contentType,
      },
      body: {}, // Empty body for POST
    );
  }

  /// Upload image to S3 using presigned URL
  Future<void> uploadImageToS3(
      String url, dynamic file, String contentType) async {
    // Import http package locally to avoid conflicts or add it to imports if needed
    // Assuming file is XFile or File
    final bytes = await file.readAsBytes();

    // We need to use raw http client for S3 upload to avoid default headers
    final uri = Uri.parse(url);
    final request = http.Request('PUT', uri);
    request.headers['Content-Type'] = contentType;
    request.headers['Content-Length'] = bytes.length.toString();
    request.bodyBytes = bytes;

    final response = await request.send();

    if (response.statusCode != 200) {
      final responseBody = await response.stream.bytesToString();
      throw Exception(
          'Failed to upload file to S3: ${response.statusCode} $responseBody');
    }
  }

  /// Delete menu item
  Future<ApiResponse<Map<String, dynamic>>> deleteMenuItem(int itemId) async {
    return await _apiClient.delete<Map<String, dynamic>>(
      '/menu/item/delete/$itemId',
      fromJson: (json) => json,
    );
  }
}
