import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_event.dart';
import 'package:dfd_restaurant_partner/core/features/auth/data/repositories/auth_repository.dart';
import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/orders/data/repositories/orders_repository.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/repositories/profile_repository.dart';
import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:dfd_restaurant_partner/core/services/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:dfd_restaurant_partner/core/services/push_notification_service.dart';
import 'package:dfd_restaurant_partner/core/features/notifications/data/repositories/notification_repository.dart';
import 'package:dfd_restaurant_partner/core/features/notifications/bloc/notification_bloc.dart';
import 'package:dfd_restaurant_partner/core/utils/navigator_service.dart';
import '../core/app_export.dart';
import '../widgets/custom_error_widget.dart';

// Top-level function for background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 Background message received: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Handle background messages
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  bool _hasShownError = false;

  // 🚨 CRITICAL: Custom error handling - DO NOT REMOVE
  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (!_hasShownError) {
      _hasShownError = true;

      // Reset flag after 3 seconds to allow error widget on new screens
      Future.delayed(Duration(seconds: 5), () {
        _hasShownError = false;
      });

      return CustomErrorWidget(
        errorDetails: details,
      );
    }
    return SizedBox.shrink();
  };

  // 🚨 CRITICAL: Device orientation lock - DO NOT REMOVE
  Future.wait([
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
  ]).then((value) {
    runApp(MyApp());
  });
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ApiClient apiClient;
  late TokenStorage tokenStorage;
  late AuthRepository authRepository;
  late NotificationRepository notificationRepository;
  late PushNotificationService pushNotificationService;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  void _initializeServices() {
    // Initialize API Client
    apiClient = ApiClient(
      baseUrl: 'https://dharaifooddelivery.in',
    );

    // Initialize Token Storage
    tokenStorage = TokenStorage();

    // Set callback for session expiry
    apiClient.onUnauthenticated = () async {
      print('🚀 Session expired, redirecting to login...');
      await tokenStorage.clearAll();
      apiClient.clearAuthToken();

      // Reset AuthBloc state to clear any errors or authenticated status
      if (NavigatorService.navigatorKey.currentContext != null) {
        final authBloc = BlocProvider.of<AuthBloc>(
            NavigatorService.navigatorKey.currentContext!);
        authBloc.add(const ResetAuthState());
      }

      NavigatorService.pushNamedAndRemoveUntil(AppRoutes.login);
    };

    // Initialize Repository
    authRepository = AuthRepository(apiClient: apiClient);
    // Initialize Notification Repository
    notificationRepository = NotificationRepository(apiClient: apiClient);
    // Initialize Push Notification Service
    pushNotificationService = PushNotificationService(
      notificationRepository: notificationRepository,
    );

    // Initialize notifications once
    pushNotificationService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, screenType) {
      return MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: apiClient),
          RepositoryProvider.value(value: authRepository),
          RepositoryProvider.value(value: notificationRepository),
          RepositoryProvider.value(value: pushNotificationService),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(
              create: (context) => AuthBloc(
                authRepository: authRepository,
                tokenStorage: tokenStorage,
                notificationRepository: notificationRepository,
              ),
            ),
            BlocProvider<OrdersBloc>(
              create: (context) => OrdersBloc(
                ordersRepository: OrdersRepository(
                  apiClient: apiClient,
                ),
                pushNotificationService: pushNotificationService,
              ),
            ),
            BlocProvider<ProfileBloc>(
              create: (context) => ProfileBloc(
                profileRepository: ProfileRepository(
                  apiClient: apiClient,
                ),
              ),
            ),
            BlocProvider<NotificationBloc>(
              create: (context) => NotificationBloc(
                notificationRepository: notificationRepository,
              ),
            ),
          ],
          child: MaterialApp(
            title: 'DFDRestaurantPartner',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            // 🚨 CRITICAL: NEVER REMOVE OR MODIFY
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(1.0),
                ),
                child: child!,
              );
            },
            // 🚨 END CRITICAL SECTION
            debugShowCheckedModeBanner: false,
            navigatorKey: NavigatorService.navigatorKey,
            routes: AppRoutes.routes,
            initialRoute: AppRoutes.initial,
          ),
        ),
      );
    });
  }
}
