import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:dfd_restaurant_partner/core/features/notifications/data/repositories/notification_repository.dart';

class PushNotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final NotificationRepository notificationRepository;
  bool _isInitialized = false;

  // Stream for other components to listen to notification events
  final _onNotificationEventController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onNotificationEvent =>
      _onNotificationEventController.stream;

  PushNotificationService({required this.notificationRepository});

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    // 1. Request Permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Notification permission granted');

      // 2. Get Token
      String? token = await _fcm.getToken();
      if (token != null) {
        print('FCM Token: $token');
        await notificationRepository.registerDeviceToken(token);
      }
    } else {
      print('❌ Notification permission denied');
    }

    // 3. Setup Local Notifications for Foreground
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification click
        print('🔔 Notification clicked: ${response.payload}');
      },
    );

    // 4. Handle Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📩 Foreground Message Received: ${message.notification?.title}');
      print('📩 Message Data: ${message.data}');

      // Emit to stream for UI updates
      if (message.data.isNotEmpty) {
        _onNotificationEventController.add(message.data);
      }

      _showLocalNotification(message);
    });

    // 5. Handle Background/Terminated Click
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🚀 App opened from notification: ${message.notification?.title}');
      print('🚀 Opened Data: ${message.data}');
      if (message.data.isNotEmpty) {
        _onNotificationEventController.add(message.data);
      }
    });

    // 6. Listen for token refreshes
    _fcm.onTokenRefresh.listen((newToken) {
      print('Token refreshed: $newToken');
      notificationRepository.registerDeviceToken(newToken);
    });
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'dfd_restaurant_notifications', // id
      'Restaurant Notifications', // title
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _localNotificationsPlugin.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      platformChannelSpecifics,
      payload: message.data.toString(),
    );
  }
}
