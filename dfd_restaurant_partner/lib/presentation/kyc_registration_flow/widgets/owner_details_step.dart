import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

class OwnerDetailsStep extends StatefulWidget {
  final Map<String, dynamic> formData;
  final Function(Map<String, dynamic>) onDataChanged;

  const OwnerDetailsStep({
    super.key,
    required this.formData,
    required this.onDataChanged,
  });

  @override
  State<OwnerDetailsStep> createState() => _OwnerDetailsStepState();
}

class _OwnerDetailsStepState extends State<OwnerDetailsStep> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _panController;
  late TextEditingController _aadharController;

  @override
  void initState() {
    super.initState();
    _fullNameController =
        TextEditingController(text: widget.formData['fullName'] ?? '');
    _emailController =
        TextEditingController(text: widget.formData['email'] ?? '');
    _phoneController =
        TextEditingController(text: widget.formData['phone'] ?? '');
    _panController =
        TextEditingController(text: widget.formData['panNumber'] ?? '');
    _aadharController =
        TextEditingController(text: widget.formData['aadharNumber'] ?? '');

    _fullNameController.addListener(_updateFormData);
    _emailController.addListener(_updateFormData);
    _phoneController.addListener(_updateFormData);
    _panController.addListener(_updateFormData);
    _aadharController.addListener(_updateFormData);
  }

  void _updateFormData() {
    widget.onDataChanged({
      'fullName': _fullNameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'panNumber': _panController.text,
      'aadharNumber': _aadharController.text,
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _panController.dispose();
    _aadharController.dispose();
    super.dispose();
  }

  String? _validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required';
    }
    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    return null;
  }

  // String? _validatePAN(String? value) {
  //   if (value == null || value.isEmpty) {
  //     return 'PAN number is required';
  //   }
  //   final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
  //   if (!panRegex.hasMatch(value)) {
  //     return 'Enter valid PAN (e.g., ABCDE1234F)';
  //   }
  //   return null;
  // }

  // String? _validateAadhar(String? value) {
  //   if (value == null || value.isEmpty) {
  //     return 'Aadhar number is required';
  //   }
  //   if (value.length != 12) {
  //     return 'Aadhar number must be 12 digits';
  //   }
  //   return null;
  // }

  bool validateStep() {
    return _formKey.currentState?.validate() ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Owner Information',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Please provide your personal details for verification',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 3.h),
            TextFormField(
              controller: _fullNameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'person_outline',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              textCapitalization: TextCapitalization.words,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: _validateFullName,
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email Address',
                hintText: 'Enter your email',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'email_outlined',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _validateEmail,
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _phoneController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter 10-digit phone number',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'phone_outlined',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                suffixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'lock',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.3),
              ),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: _validatePhone,
            ),
            SizedBox(height: 2.h),
            // TextFormField(
            //   controller: _panController,
            //   decoration: InputDecoration(
            //     labelText: 'PAN Number',
            //     hintText: 'ABCDE1234F',
            //     prefixIcon: Padding(
            //       padding: EdgeInsets.all(3.w),
            //       child: CustomIconWidget(
            //         iconName: 'credit_card',
            //         size: 5.w,
            //         color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            //       ),
            //     ),
            //   ),
            //   textCapitalization: TextCapitalization.characters,
            //   textInputAction: TextInputAction.next,
            //   inputFormatters: [
            //     FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
            //     LengthLimitingTextInputFormatter(10),
            //   ],
            //   // validator: _validatePAN,
            // ),
            SizedBox(height: 2.h),
            // TextFormField(
            //   controller: _aadharController,
            //   decoration: InputDecoration(
            //     labelText: 'Aadhar Number',
            //     hintText: 'Enter 12-digit Aadhar number',
            //     prefixIcon: Padding(
            //       padding: EdgeInsets.all(3.w),
            //       child: CustomIconWidget(
            //         iconName: 'badge_outlined',
            //         size: 5.w,
            //         color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            //       ),
            //     ),
            //   ),
            //   keyboardType: TextInputType.number,
            //   textInputAction: TextInputAction.done,
            //   inputFormatters: [
            //     FilteringTextInputFormatter.digitsOnly,
            //     LengthLimitingTextInputFormatter(12),
            //   ],
            //   // validator: _validateAadhar,
            // ),
            // SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
