import 'package:dfd_restaurant_partner/core/features/orders/data/models/order_details_model.dart';
import 'package:dfd_restaurant_partner/core/features/orders/data/models/order_models.dart';
import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';

class OrdersRepository {
  final ApiClient _apiClient;

  OrdersRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Fetch new orders
  Future<ApiResponse<OrdersDataModel>> getNewOrders() async {
    return await _apiClient.get<OrdersDataModel>(
      '/orders/new',
      fromJson: (json) => OrdersDataModel.fromJson(json),
    );
  }

  /// Fetch ongoing orders
  Future<ApiResponse<OrdersDataModel>> getOngoingOrders() async {
    return await _apiClient.get<OrdersDataModel>(
      '/orders/ongoing',
      fromJson: (json) => OrdersDataModel.fromJson(json),
    );
  }

  /// Fetch completed orders
  Future<ApiResponse<OrdersDataModel>> getCompletedOrders() async {
    return await _apiClient.get<OrdersDataModel>(
      '/orders/completed',
      fromJson: (json) => OrdersDataModel.fromJson(json),
    );
  }

  /// Fetch order details
  Future<ApiResponse<OrderDetailsModel>> getOrderDetails(int orderId) async {
    return await _apiClient.get<OrderDetailsModel>(
      '/orders/$orderId',
      fromJson: (json) => OrderDetailsModel.fromJson(json),
    );
  }

  /// Update order status
  Future<ApiResponse<OrderDetailsModel>> updateOrderStatus(
      int orderId, String action,
      {String? reason}) async {
    if (action == 'reject') {
      return await _apiClient.post<OrderDetailsModel>(
        '/orders/$orderId/reject',
        body: {
          'status': 'rejected',
          'rejection_reason': reason ?? 'Other',
        },
        fromJson: (json) => OrderDetailsModel.fromJson(json),
      );
    }

    return await _apiClient.put<OrderDetailsModel>(
      '/orders/$orderId/$action',
      fromJson: (json) => OrderDetailsModel.fromJson(json),
    );
  }

  /// Hand over order to delivery partner
  Future<ApiResponse<OrderDetailsModel>> handoverOrder(int orderId) async {
    return await _apiClient.put<OrderDetailsModel>(
      '/orders/$orderId/handover',
      fromJson: (json) => OrderDetailsModel.fromJson(json),
    );
  }
}
