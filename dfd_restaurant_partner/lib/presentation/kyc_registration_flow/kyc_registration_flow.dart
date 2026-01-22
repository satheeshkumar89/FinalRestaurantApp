import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_event.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_state.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dfd_restaurant_partner/routes/app_routes.dart';
import 'package:sizer/sizer.dart';

import 'widgets/address_details_step.dart';
import 'widgets/cuisine_selection_step.dart';
import 'widgets/document_upload_step.dart';
import 'widgets/owner_details_step.dart';
import 'widgets/restaurant_details_step.dart';

class KycRegistrationFlow extends StatefulWidget {
  const KycRegistrationFlow({super.key});

  @override
  State<KycRegistrationFlow> createState() => _KycRegistrationFlowState();
}

class _KycRegistrationFlowState extends State<KycRegistrationFlow> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  final Map<String, dynamic> _formData = {};

  final List<String> _stepTitles = [
    'Owner Details',
    'Restaurant Details',
    'Cuisine Selection',
    'Address Details',
    'Document Upload',
  ];

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(CheckOnboardingStatus());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        if (args.containsKey('phoneNumber')) {
          _formData['phone'] = args['phoneNumber'];
        }
        if (args.containsKey('initialStep')) {
          _currentStep = args['initialStep'] as int;
        }
      }
      _isInitialized = true;
    }
  }

  final GlobalKey<State<OwnerDetailsStep>> _ownerDetailsKey = GlobalKey();
  final GlobalKey<State<RestaurantDetailsStep>> _restaurantDetailsKey =
      GlobalKey();
  final GlobalKey<State<CuisineSelectionStep>> _cuisineSelectionKey =
      GlobalKey();
  final GlobalKey<State<AddressDetailsStep>> _addressDetailsKey = GlobalKey();
  final GlobalKey<State<DocumentUploadStep>> _documentUploadKey = GlobalKey();

  void _updateFormData(Map<String, dynamic> data) {
    setState(() {
      _formData.addAll(data);
    });
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        final state = _ownerDetailsKey.currentState;
        if (state != null) {
          return (state as dynamic).validateStep();
        }
        return false;
      case 1:
        final state = _restaurantDetailsKey.currentState;
        if (state != null) {
          return (state as dynamic).validateStep();
        }
        return false;
      case 2:
        final state = _cuisineSelectionKey.currentState;
        if (state != null) {
          return (state as dynamic).validateStep();
        }
        return false;
      case 3:
        final state = _addressDetailsKey.currentState;
        if (state != null) {
          return (state as dynamic).validateStep();
        }
        return false;
      case 4:
        final state = _documentUploadKey.currentState;
        if (state != null) {
          return (state as dynamic).validateStep();
        }
        return false;
      default:
        return false;
    }
  }

  void _navigateToStep(String nextStep) {
    int stepIndex = 0;
    switch (nextStep) {
      case 'owner_details':
        stepIndex = 0;
        break;
      case 'restaurant_details':
        stepIndex = 1;
        break;
      case 'cuisine_selection':
        stepIndex = 2;
        break;
      case 'address_details':
        stepIndex = 3;
        break;
      case 'document_upload':
        stepIndex = 4;
        break;
      case 'kyc_submitted':
        Navigator.pushReplacementNamed(context, '/approval-status-screen');
        return;
      default:
        stepIndex = 0;
    }
    setState(() {
      _currentStep = stepIndex;
    });
  }

  Future<void> _handleContinue() async {
    if (!_validateCurrentStep()) {
      return;
    }

    if (_currentStep == 0) {
      context.read<ProfileBloc>().add(SaveOwnerDetails(
            fullName: _formData['fullName'],
            email: _formData['email'],
            phoneNumber: _formData['phone'],
          ));
      return;
    }

    if (_currentStep == 1) {
      final openingTime = _formData['openingTime'] as TimeOfDay?;
      final closingTime = _formData['closingTime'] as TimeOfDay?;

      final openingTimeStr = openingTime != null
          ? '${openingTime.hour.toString().padLeft(2, '0')}:${openingTime.minute.toString().padLeft(2, '0')}'
          : '';
      final closingTimeStr = closingTime != null
          ? '${closingTime.hour.toString().padLeft(2, '0')}:${closingTime.minute.toString().padLeft(2, '0')}'
          : '';

      context.read<ProfileBloc>().add(SaveRestaurantDetails(
            restaurantName: _formData['restaurantName'],
            restaurantType: _formData['restaurantType'],
            fssaiLicenseNumber: _formData['fssaiNumber'],
            openingTime: openingTimeStr,
            closingTime: closingTimeStr,
          ));
      return;
    }

    if (_currentStep == 2) {
      final cuisines =
          (_formData['cuisines'] as List<dynamic>?)?.cast<int>() ?? [];
      context.read<ProfileBloc>().add(SaveCuisines(cuisineIds: cuisines));
      return;
    }

    if (_currentStep == 3) {
      context.read<ProfileBloc>().add(SaveAddressDetails(
            latitude: _formData['latitude'] ?? 0.0,
            longitude: _formData['longitude'] ?? 0.0,
            addressLine1: _formData['addressLine1'],
            addressLine2: _formData['addressLine2'] ?? '',
            city: _formData['city'],
            state: _formData['state'],
            pincode: _formData['pincode'],
            landmark: _formData['landmark'] ?? '',
          ));
      return;
    }

    if (_currentStep == 4) {
      context.read<ProfileBloc>().add(const SubmitKyc());
      return;
    }

    if (_currentStep < _stepTitles.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      await _submitKYC();
    }
  }

  Future<void> _submitKYC() async {
    setState(() => _isSubmitting = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/approval-status-screen');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: \${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/login-screen',
            (route) => false,
          );
        }
      },
      child: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoading) {
            setState(() => _isSubmitting = true);
          } else if (state is OnboardingStatusLoaded) {
            setState(() => _isSubmitting = false);
            _navigateToStep(state.status.nextStep);
          } else if (state is ProfileLoaded) {
            if (_isSubmitting) {
              setState(() => _isSubmitting = false);
              if (_currentStep == 0 ||
                  _currentStep == 1 ||
                  _currentStep == 2 ||
                  _currentStep == 3) {
                setState(() {
                  _currentStep++;
                });
              } else if (_currentStep == 4) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.approvalStatus,
                  (route) => false,
                );
              }
            }
          } else if (state is ProfileError) {
            setState(() => _isSubmitting = false);

            if (state.statusCode == 401 || state.statusCode == 403) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Session expired. Please login again.')),
              );
              context.read<AuthBloc>().add(const LogoutRequested());
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          }
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'KYC Registration',
            showBackButton: true,
            onBackPressed: _handleBack,
          ),
          body: Column(
            children: [
              _buildProgressIndicator(theme),
              Expanded(
                child: _buildStepContent(),
              ),
              _buildBottomActionBar(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Text(
              //   'Step \${_currentStep + 1} of \${_stepTitles.length}',
              //   style: theme.textTheme.bodyMedium?.copyWith(
              //     color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              //     fontWeight: FontWeight.w600,
              //   ),
              //   overflow: TextOverflow.ellipsis,
              //   maxLines: 1,
              // ),
              // Text(
              //   '\${((_currentStep + 1) / _stepTitles.length * 100).toInt()}%',
              //   style: theme.textTheme.bodyMedium?.copyWith(
              //     color: theme.colorScheme.primary,
              //     fontWeight: FontWeight.w600,
              //   ),
              //   overflow: TextOverflow.fade,
              //   maxLines: 1,
              //   softWrap: false,
              // ),
            ],
          ),
          SizedBox(height: 1.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _stepTitles.length,
              minHeight: 8,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              valueColor:
                  AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            _stepTitles[_currentStep],
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return OwnerDetailsStep(
          key: _ownerDetailsKey,
          formData: _formData,
          onDataChanged: _updateFormData,
        );
      case 1:
        return RestaurantDetailsStep(
          key: _restaurantDetailsKey,
          formData: _formData,
          onDataChanged: _updateFormData,
        );
      case 2:
        return CuisineSelectionStep(
          key: _cuisineSelectionKey,
          formData: _formData,
          onDataChanged: _updateFormData,
        );
      case 3:
        return AddressDetailsStep(
          key: _addressDetailsKey,
          formData: _formData,
          onDataChanged: _updateFormData,
        );
      case 4:
        return DocumentUploadStep(
          key: _documentUploadKey,
          formData: _formData,
          onDataChanged: _updateFormData,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBottomActionBar(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 0) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSubmitting ? null : _handleBack,
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 6.h),
                  ),
                  child: const Text('Back'),
                ),
              ),
              SizedBox(width: 3.w),
            ],
            Expanded(
              flex: _currentStep > 0 ? 1 : 1,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleContinue,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 6.h),
                ),
                child: _isSubmitting
                    ? SizedBox(
                        width: 5.w,
                        height: 5.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onPrimary,
                        ),
                      )
                    : Text(_currentStep < _stepTitles.length - 1
                        ? 'Continue'
                        : 'Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
