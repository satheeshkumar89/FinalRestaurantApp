import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_export.dart';
import '../../core/features/auth/bloc/auth_bloc.dart';
import '../../core/features/auth/bloc/auth_event.dart';
import '../../core/features/auth/bloc/auth_state.dart';
import '../../widgets/custom_icon_widget.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({Key? key}) : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  bool _isLoading = false;
  bool _isResendEnabled = false;
  int _countdown = 60;
  int _resendAttempts = 0;
  String? _errorMessage;
  String _phoneNumber = '';
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('phoneNumber')) {
      _phoneNumber = args['phoneNumber'] as String;
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startCountdown();
    _requestFocus();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    );

    _progressAnimation =
        Tween<double>(begin: 1.0, end: 0.0).animate(_animationController);

    _animationController.addListener(() {
      if (_animationController.isCompleted) {
        setState(() => _isResendEnabled = true);
      }
    });
  }

  void _startCountdown() {
    _animationController.forward(from: 0.0);
    _countdown = _animationController.duration!.inSeconds;

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));

      if (mounted && _countdown > 0) {
        setState(() => _countdown--);
        return true;
      }
      return false;
    });
  }

  void _requestFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _otpFocusNode.requestFocus();
    });
  }

  void _onOtpCompleted(String otp) {
    HapticFeedback.lightImpact();
    context.read<AuthBloc>().add(
          VerifyOtpRequested(phoneNumber: _phoneNumber, otp: otp),
        );
  }

  Future<void> _resendOtp() async {
    if (!_isResendEnabled) return;

    HapticFeedback.lightImpact();

    setState(() {
      _isResendEnabled = false;
      _resendAttempts++;
      _errorMessage = null;
      _otpController.clear();
    });

    int delay = _resendAttempts == 1
        ? 60
        : _resendAttempts == 2
            ? 120
            : 300;

    setState(() => _countdown = delay);

    await Future.delayed(const Duration(seconds: 1));

    _animationController.duration = Duration(seconds: delay);
    _startCountdown();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("OTP sent successfully"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<bool> _onWillPop() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Phone Number?"),
        content: const Text("Do you want to go back and change your phone?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Yes, Go Back")),
        ],
      ),
    );
    return result ?? false;
  }

  void _editPhoneNumber() {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final defaultPinTheme = PinTheme(
      width: 12.w,
      height: 12.w,
      textStyle: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: theme.colorScheme.primary, width: 2),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: theme.colorScheme.error, width: 2),
      ),
    );

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() => _isLoading = true);
        } else if (state is Authenticated) {
          setState(() => _isLoading = false);
          // Navigate to Splash Screen to handle the "Check Status" flow
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.splash,
            (route) => false,
          );
        } else if (state is AuthError) {
          setState(() {
            _isLoading = false;
            _errorMessage = state.message;
          });
        }
      },
      child: WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: CustomIconWidget(
                iconName: "arrow_back",
                color: theme.colorScheme.onSurface,
              ),
              onPressed: _editPhoneNumber,
            ),
          ),
          body: SafeArea(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 2.h),
                      Text(
                        "Verify Phone Number",
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Code sent to ",
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            _phoneNumber,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          InkWell(
                            onTap: _editPhoneNumber,
                            child: CustomIconWidget(
                              iconName: "edit",
                              color: theme.colorScheme.primary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Pinput(
                        controller: _otpController,
                        focusNode: _otpFocusNode,
                        length: 6,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: focusedPinTheme,
                        errorPinTheme:
                            _errorMessage != null ? errorPinTheme : null,
                        onCompleted: _onOtpCompleted,
                        keyboardType: TextInputType.number,
                        autofocus: true,
                        errorText: _errorMessage,
                        errorTextStyle: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.error),
                      ),
                      SizedBox(height: 4.h),
                      AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, _) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: CircularProgressIndicator(
                                  value: _progressAnimation.value,
                                  strokeWidth: 4,
                                  backgroundColor: theme.colorScheme.outline,
                                  valueColor: AlwaysStoppedAnimation(
                                      theme.colorScheme.primary),
                                ),
                              ),
                              Text(
                                _countdown > 0 ? "${_countdown}s" : "Expired",
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 3.h),
                      TextButton(
                        onPressed: _isResendEnabled ? _resendOtp : null,
                        child: Text(
                          "Resend OTP",
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _isResendEnabled
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: "info_outline",
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                "Didn't receive the code? Check SMS or try again.",
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 5.h),
                    ],
                  ),
                ),
                if (_isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(
                                  theme.colorScheme.primary),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "Verifying OTP...",
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
