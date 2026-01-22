import 'dart:io';
import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/network/api_response.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final ApiClient apiClient;

  NotificationRepository({required this.apiClient});

  Future<void> registerDeviceToken(String token) async {
    if (!apiClient.isAuthenticated) {
      print('⚠️ Skipping device token registration: User not authenticated');
      return;
    }
    try {
      await apiClient.post(
        '/notifications/device-token',
        body: {
          'token': token,
          'device_type': Platform.isAndroid ? 'android' : 'ios',
        },
      );
      print('✅ Device token registered successfully');
    } catch (e) {
      print('❌ Failed to register device token: $e');
    }
  }

  Future<ApiResponse<List<NotificationModel>>> getNotifications() async {
    return await apiClient.get<List<NotificationModel>>(
      '/notifications',
      fromJson: (json) {
        if (json is List) {
          return json.map((item) => NotificationModel.fromJson(item)).toList();
        }
        return [];
      },
    );
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await apiClient.put('/notifications/$notificationId/read');
      print('✅ Notification $notificationId marked as read');
    } catch (e) {
      print('❌ Failed to mark notification as read: $e');
    }
  }
}
