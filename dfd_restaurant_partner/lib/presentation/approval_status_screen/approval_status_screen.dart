import 'package:dfd_restaurant_partner/presentation/approval_status_screen/widget/progress_stepper_widget.dart';

import 'package:dfd_restaurant_partner/presentation/approval_status_screen/widget/status_card_widget.dart';
import 'package:dfd_restaurant_partner/presentation/approval_status_screen/widget/support_contact_widget.dart';
import 'package:dfd_restaurant_partner/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

/// Approval Status Screen - Displays KYC verification progress
class ApprovalStatusScreen extends StatefulWidget {
  const ApprovalStatusScreen({super.key});

  @override
  State<ApprovalStatusScreen> createState() => _ApprovalStatusScreenState();
}

class _ApprovalStatusScreenState extends State<ApprovalStatusScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const LoadVerificationStatus());
  }

  Future<void> _handleRefresh() async {
    context.read<ProfileBloc>().add(const RefreshVerificationStatus());
  }

  void _handleResubmit() {
    Navigator.pushNamed(context, '/kyc-registration-flow');
  }

  void _handleStartManaging() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/dashboard-home',
      (route) => false,
    );
  }

  void _handleBackNavigation() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/dashboard-home');
    }
  }

  Future<bool> _onWillPop() async {
    _handleBackNavigation();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded && state.message != null) {
          Fluttertoast.showToast(
            msg: state.message!,
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: const Color(0xFF38A169),
            textColor: Colors.white,
            fontSize: 14.sp,
          );
        }
      },
      builder: (context, state) {
        String currentStatus = 'pending';
        String? verificationNotes;
        if (state is ProfileLoaded && state.verificationStatus != null) {
          currentStatus = state.verificationStatus!.status;
          verificationNotes = state.verificationStatus!.verificationNotes;
        }

        return WillPopScope(
          onWillPop: _onWillPop,
          child: Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: CustomAppBar(
              title: 'Verification Status',
              showBackButton: true,
              onBackPressed: _handleBackNavigation,
              variant: CustomAppBarVariant.standard,
            ),
            body: RefreshIndicator(
              onRefresh: _handleRefresh,
              color: theme.colorScheme.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: 3.h),
                    StatusCardWidget(
                      status: currentStatus,
                      verificationNotes: verificationNotes,
                      onRefresh: _handleRefresh,
                      onResubmit: _handleResubmit,
                      onStartManaging: _handleStartManaging,
                    ),
                    SizedBox(height: 2.h),
                    ProgressStepperWidget(
                      currentStatus: currentStatus,
                    ),
                    SizedBox(height: 2.h),
                    const SupportContactWidget(),
                    SizedBox(height: 3.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
