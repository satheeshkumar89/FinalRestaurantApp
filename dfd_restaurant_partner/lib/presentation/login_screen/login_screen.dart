import 'package:country_picker/country_picker.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_event.dart';
import 'package:dfd_restaurant_partner/core/features/auth/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

/// Login Screen for restaurant partner authentication
/// Enables phone number verification optimized for quick mobile access
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  Country _selectedCountry = Country(
    phoneCode: '91',
    countryCode: 'IN',
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: 'India',
    example: '9123456789',
    displayName: 'India (IN) [+91]',
    displayNameNoCountryCode: 'India (IN)',
    e164Key: '91-IN',
  );

  String? _errorText;
  bool _isPhoneValid = false;

  @override
  void initState() {
    super.initState();
    // Reset state when entering login screen
    context.read<AuthBloc>().add(const ResetAuthState());

    _isPhoneValid = _validatePhoneNumber(_phoneController.text);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool _validatePhoneNumber(String phone) {
    // Remove all non-digit characters
    final digits = phone.replaceAll(RegExp(r'\D'), '');

    // Check if phone number has exactly 10 digits
    return digits.length == 10;
  }

  void _onPhoneChanged(String value) {
    setState(() {
      _errorText = null;
      _isPhoneValid = _validatePhoneNumber(value);
    });
  }

  void _onCountryChanged(Country country) {
    setState(() {
      _selectedCountry = country;
      _errorText = null;
    });
  }

  void _sendOTP() {
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');

    // Validate phone number
    if (!_validatePhoneNumber(phone)) {
      setState(() {
        _errorText = 'Please enter a valid 10-digit phone number';
      });
      return;
    }

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Haptic feedback
    HapticFeedback.lightImpact();

    // Format phone number with country code
    final fullPhoneNumber = '+${_selectedCountry.phoneCode}$phone';

    // Trigger BLoC event to send OTP
    context.read<AuthBloc>().add(
          SendOtpRequested(phoneNumber: fullPhoneNumber),
        );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message, {String? otp}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (otp != null) ...[
              SizedBox(height: 0.5.h),
              Text(
                'Dev OTP: $otp',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
        duration: Duration(seconds: otp != null ? 5 : 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OtpSent) {
            // Show success message
            _showSuccessSnackBar(
              state.message,
              otp: state.otpResponse.otp, // Show OTP in dev mode
            );

            // Navigate to OTP verification screen
            final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
            final fullPhoneNumber = '+${_selectedCountry.phoneCode}$phone';

            Navigator.pushNamed(
              context,
              '/otp-verification-screen',
              arguments: {
                'phoneNumber': fullPhoneNumber,
                'countryCode': _selectedCountry.phoneCode,
                'expiresIn': state.otpResponse.expiresIn,
                'devOtp': state.otpResponse.otp, // Pass OTP for dev mode
              },
            );
          } else if (state is AuthError) {
            // Show error message
            _showErrorSnackBar(state.message);

            // Update local error state
            setState(() {
              _errorText = state.message;
            });
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 8.h),

                    // App Logo
                    Center(
                      child: Container(
                        width: 30.w,
                        height: 30.w,
                        decoration: BoxDecoration(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.restaurant_menu,
                          size: 15.w,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Welcome Text
                    Text(
                      'Welcome Back',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 1.h),

                    Text(
                      'Sign in to manage your restaurant',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 6.h),

                    // Phone Number Input Section
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Phone Number',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    SizedBox(height: 2.h),

                    // Country Code and Phone Input Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Country Picker
                        _buildCountryPicker(theme),

                        SizedBox(width: 3.w),

                        // Phone Input
                        Expanded(
                          child: _buildPhoneInput(theme, isLoading),
                        ),
                      ],
                    ),

                    SizedBox(height: 6.h),

                    // Send OTP Button
                    SizedBox(
                      width: double.infinity,
                      height: 6.h,
                      child: ElevatedButton(
                        onPressed:
                            _isPhoneValid && !isLoading ? _sendOTP : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          disabledBackgroundColor: theme.colorScheme.outline,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                        ),
                        child: isLoading
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    theme.colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : Text(
                                'Send OTP',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Terms and Privacy
                    Text(
                      'By continuing, you agree to our Terms of Service and Privacy Policy',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCountryPicker(ThemeData theme) {
    return InkWell(
      onTap: () {
        showCountryPicker(
          context: context,
          showPhoneCode: true,
          onSelect: _onCountryChanged,
          countryListTheme: CountryListThemeData(
            borderRadius: BorderRadius.circular(12),
            inputDecoration: InputDecoration(
              labelText: 'Search',
              hintText: 'Start typing to search',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 56, // Fixed height for better touch target
        padding: EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: theme.colorScheme.outline,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedCountry.flagEmoji,
              style: TextStyle(fontSize: 20.sp),
            ),
            SizedBox(width: 2.w),
            Text(
              '+${_selectedCountry.phoneCode}',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 1.w),
            Icon(
              Icons.arrow_drop_down,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneInput(ThemeData theme, bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56, // Fixed height for better touch target
          decoration: BoxDecoration(
            border: Border.all(
              color: _errorText != null
                  ? theme.colorScheme.error
                  : _isPhoneValid
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
              width: _isPhoneValid ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _phoneController,
            enabled: !isLoading,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            onChanged: _onPhoneChanged,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Phone Number',
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
              counterText: '',
              suffixIcon: _isPhoneValid
                  ? Icon(
                      Icons.check_circle,
                      color: theme.colorScheme.primary,
                    )
                  : null,
            ),
          ),
        ),
        if (_errorText != null) ...[
          SizedBox(height: 0.5.h),
          Text(
            _errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
