import 'package:dfd_restaurant_partner/presentation/login_screen/login_screen.dart';
import 'package:dfd_restaurant_partner/presentation/onboarding_flow/onboarding_flow.dart';
import 'package:dfd_restaurant_partner/presentation/otp_verification_screen/otp_verification_screen.dart';
import 'package:dfd_restaurant_partner/presentation/splash_screen/splash_screen.dart';
import 'package:flutter/material.dart';
import '../presentation/order_details_tracking/order_details_tracking.dart';
import '../presentation/approval_status_screen/approval_status_screen.dart';
import '../presentation/kyc_registration_flow/kyc_registration_flow.dart';
import '../presentation/main_layout/main_layout.dart';
import '../presentation/notification_screen/notification_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String login = '/login-screen';
  static const String onboardingFlow = '/onboarding-flow';
  static const String otpVerification = '/otp-verification-screen';
  static const String menuManagement = '/menu-management';
  static const String orderDetailsTracking = '/order-details-tracking';
  static const String approvalStatus = '/approval-status-screen';
  static const String ordersManagement = '/orders-management';
  static const String kycRegistrationFlow = '/kyc-registration-flow';
  static const String dashboardHome = '/dashboard-home';
  static const String notifications = '/notifications';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    onboardingFlow: (context) => const OnboardingFlow(),
    otpVerification: (context) => const OtpVerificationScreen(),
    menuManagement: (context) => const MainLayout(initialIndex: 2),
    orderDetailsTracking: (context) => const OrderDetailsTracking(),
    approvalStatus: (context) => const ApprovalStatusScreen(),
    ordersManagement: (context) => const MainLayout(initialIndex: 1),
    kycRegistrationFlow: (context) => const KycRegistrationFlow(),
    dashboardHome: (context) => const MainLayout(initialIndex: 0),
    notifications: (context) => const NotificationScreen(),
    // TODO: Add your other routes here
  };
}
