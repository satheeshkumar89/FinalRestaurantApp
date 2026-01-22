import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_event.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_state.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

enum _SplashCheckState {
  checkingOwner,
  checkingRestaurant,
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // State management
  _SplashCheckState _checkState = _SplashCheckState.checkingOwner;
  bool _hasError = false;
  String _errorMessage = '';
  int _retryCount = 0;
  static const int _maxRetries = 3;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _startInitialization();
  }

  Future<void> _startInitialization() async {
    // Ensure splash is visible for at least 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      _startChecks();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _startChecks() {
    setState(() {
      _checkState = _SplashCheckState.checkingOwner;
      _hasError = false;
      _errorMessage = '';
      _hasNavigated = false;
    });
    // Step 0: Check Authentication Status first
    context.read<AuthBloc>().add(const CheckAuthStatus());
  }

  void _retryInitialization() {
    if (_retryCount < _maxRetries) {
      setState(() {
        _retryCount++;
      });
      _startChecks();
    } else {
      setState(() {
        _errorMessage =
            'Maximum retry attempts reached. Please restart the app.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          context.read<ProfileBloc>().add(const LoadProfile());
        } else if (state is Unauthenticated) {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        } else if (state is AuthError) {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
      },
      child: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (!mounted || _hasNavigated) return;

          if (state is ProfileError) {
            if (state.statusCode == 401 || state.statusCode == 403) {
              _hasNavigated = true;
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            } else if (state.statusCode == 404 &&
                _checkState == _SplashCheckState.checkingRestaurant) {
              _hasNavigated = true;
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.kycRegistrationFlow,
                arguments: {'initialStep': 1},
              );
            } else {
              setState(() {
                _hasError = true;
                _errorMessage = state.message;
              });
            }
          } else if (state is ProfileLoaded) {
            if (_checkState == _SplashCheckState.checkingOwner) {
              if (state.profile.fullName.isEmpty ||
                  state.profile.email.isEmpty) {
                _hasNavigated = true;
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.kycRegistrationFlow,
                  arguments: {
                    'initialStep': 0,
                    'phoneNumber': state.profile.phoneNumber,
                  },
                );
              } else {
                setState(() {
                  _checkState = _SplashCheckState.checkingRestaurant;
                });
                context.read<ProfileBloc>().add(const LoadVerificationStatus());
              }
            } else if (_checkState == _SplashCheckState.checkingRestaurant) {
              final statusModel = state.verificationStatus;

              if (statusModel == null) {
                return;
              }

              final status = statusModel.status;

              if (status == 'approved') {
                _hasNavigated = true;
                Navigator.pushReplacementNamed(
                    context, AppRoutes.dashboardHome);
              } else if (status == 'submitted') {
                _hasNavigated = true;
                Navigator.pushReplacementNamed(
                    context, AppRoutes.approvalStatus);
              } else if (status == 'rejected') {
                _hasNavigated = true;
                Navigator.pushReplacementNamed(
                    context, AppRoutes.approvalStatus);
              } else if (status == 'pending') {
                _hasNavigated = true;
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.kycRegistrationFlow,
                  arguments: {'initialStep': 1},
                );
              }
            }
          }
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.white,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Colors.white,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: _hasError
                ? SafeArea(child: _buildErrorView())
                : _buildSplashContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildSplashContent() {
    return Center(
      child: Image.asset(
        'assets/images/app_logo.png',
        width: 60.w,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: AppTheme.primaryRedLight.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'error_outline',
                  color: AppTheme.primaryRedLight,
                  size: 10.w,
                ),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Oops!',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                color: AppTheme.primaryRedLight,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              _errorMessage,
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            if (_retryCount < _maxRetries)
              ElevatedButton.icon(
                onPressed: _retryInitialization,
                icon: CustomIconWidget(
                  iconName: 'refresh',
                  color: Colors.white,
                  size: 5.w,
                ),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 2.h,
                  ),
                ),
              ),
            if (_retryCount >= _maxRetries)
              OutlinedButton.icon(
                onPressed: () {
                  SystemNavigator.pop();
                },
                icon: CustomIconWidget(
                  iconName: 'close',
                  color: AppTheme.primaryRedLight,
                  size: 5.w,
                ),
                label: const Text('Exit App'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 2.h,
                  ),
                ),
              ),
            SizedBox(height: 2.h),
            if (_retryCount > 0 && _retryCount < _maxRetries)
              Text(
                'Retry attempt $_retryCount of $_maxRetries',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
