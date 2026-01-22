import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';
import '../models/dashboard_summary_model.dart';

class DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Fetch today's dashboard summary
  Future<ApiResponse<DashboardSummaryModel>> getTodaySummary() async {
    return await _apiClient.get<DashboardSummaryModel>(
      '/dashboard/today-summary',
      fromJson: (json) => DashboardSummaryModel.fromJson(json),
    );
  }

  /// Refresh dashboard data
  Future<ApiResponse<DashboardSummaryModel>> refreshDashboard() async {
    return await getTodaySummary();
  }

  /// Toggle restaurant online/offline status
  Future<ApiResponse<RestaurantStatusModel>> toggleStatus() async {
    return await _apiClient.put<RestaurantStatusModel>(
      '/dashboard/toggle-status',
      fromJson: (json) => RestaurantStatusModel.fromJson(json),
    );
  }
}
