import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/core/features/profile/data/models/restaurant_type_model.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

class RestaurantDetailsStep extends StatefulWidget {
  final Map<String, dynamic> formData;
  final Function(Map<String, dynamic>) onDataChanged;

  const RestaurantDetailsStep({
    super.key,
    required this.formData,
    required this.onDataChanged,
  });

  @override
  State<RestaurantDetailsStep> createState() => _RestaurantDetailsStepState();
}

class _RestaurantDetailsStepState extends State<RestaurantDetailsStep> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _restaurantNameController;
  late TextEditingController _fssaiController;
  late TextEditingController _gstController;

  String? _selectedRestaurantType;
  TimeOfDay? _openingTime;
  TimeOfDay? _closingTime;

  List<RestaurantTypeModel> _restaurantTypes = [];

  @override
  void initState() {
    super.initState();
    _restaurantNameController =
        TextEditingController(text: widget.formData['restaurantName'] ?? '');
    _fssaiController =
        TextEditingController(text: widget.formData['fssaiNumber'] ?? '');
    _gstController =
        TextEditingController(text: widget.formData['gstNumber'] ?? '');
    _selectedRestaurantType = widget.formData['restaurantType'];

    if (widget.formData['openingTime'] != null) {
      _openingTime = widget.formData['openingTime'] as TimeOfDay;
    }
    if (widget.formData['closingTime'] != null) {
      _closingTime = widget.formData['closingTime'] as TimeOfDay;
    }

    _restaurantNameController.addListener(_updateFormData);
    _fssaiController.addListener(_updateFormData);
    _gstController.addListener(_updateFormData);

    final state = context.read<ProfileBloc>().state;
    if (state is ProfileLoaded && state.restaurantTypes != null) {
      _restaurantTypes = state.restaurantTypes!;
    }

    if (state is! ProfileLoaded || state.restaurantTypes == null) {
      context.read<ProfileBloc>().add(const LoadRestaurantTypes());
    }
  }

  void _updateFormData() {
    widget.onDataChanged({
      'restaurantName': _restaurantNameController.text,
      'fssaiNumber': _fssaiController.text,
      'gstNumber': _gstController.text,
      'restaurantType': _selectedRestaurantType,
      'openingTime': _openingTime,
      'closingTime': _closingTime,
    });
  }

  @override
  void dispose() {
    _restaurantNameController.dispose();
    _fssaiController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  String? _validateRestaurantName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Restaurant name is required';
    }
    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }
    return null;
  }

  String? _validateFSSAI(String? value) {
    if (value == null || value.isEmpty) {
      return 'FSSAI number is required';
    }
    if (value.length != 14) {
      return 'FSSAI number must be 14 digits';
    }
    return null;
  }

  // String? _validateGST(String? value) {
  //   if (value == null || value.isEmpty) {
  //     return 'GST number is required';
  //   }
  //   final gstRegex =
  //       RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$');
  //   if (!gstRegex.hasMatch(value)) {
  //     return 'Enter valid GST number';
  //   }
  //   return null;
  // }

  Future<void> _selectTime(BuildContext context, bool isOpening) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isOpening
          ? (_openingTime ?? const TimeOfDay(hour: 9, minute: 0))
          : (_closingTime ?? const TimeOfDay(hour: 22, minute: 0)),
    );

    if (picked != null) {
      setState(() {
        if (isOpening) {
          _openingTime = picked;
        } else {
          _closingTime = picked;
        }
        _updateFormData();
      });
    }
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Select time';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '\$hour:\$minute \$period';
  }

  bool validateStep() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return false;
    }
    if (_selectedRestaurantType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select restaurant type')),
      );
      return false;
    }
    if (_openingTime == null || _closingTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select operating hours')),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded && state.restaurantTypes != null) {
          setState(() {
            _restaurantTypes = state.restaurantTypes!;
          });
        }
      },
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Restaurant Details',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Tell us about your restaurant business',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(height: 3.h),
              TextFormField(
                controller: _restaurantNameController,
                decoration: InputDecoration(
                  labelText: 'Restaurant Name',
                  hintText: 'Enter restaurant name',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'restaurant',
                      size: 5.w,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: _validateRestaurantName,
              ),
              SizedBox(height: 2.h),
              DropdownButtonFormField<String>(
                value: _restaurantTypes
                        .any((t) => t.value == _selectedRestaurantType)
                    ? _selectedRestaurantType
                    : null,
                decoration: InputDecoration(
                  labelText: 'Restaurant Type',
                  hintText: 'Select type',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'store',
                      size: 5.w,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                items: _restaurantTypes.map((type) {
                  return DropdownMenuItem(
                    value: type.value,
                    child: Text(type.label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRestaurantType = value;
                    _updateFormData();
                  });
                },
              ),
              SizedBox(height: 2.h),
              TextFormField(
                controller: _fssaiController,
                decoration: InputDecoration(
                  labelText: 'FSSAI License Number',
                  hintText: 'Enter 14-digit FSSAI number',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'verified',
                      size: 5.w,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: _validateFSSAI,
              ),
              SizedBox(height: 2.h),
              // TextFormField(
              //   controller: _gstController,
              //   decoration: InputDecoration(
              //     labelText: 'GST Number',
              //     hintText: 'Enter GST number',
              //     prefixIcon: Padding(
              //       padding: EdgeInsets.all(3.w),
              //       child: CustomIconWidget(
              //         iconName: 'receipt_long',
              //         size: 5.w,
              //         color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              //       ),
              //     ),
              //   ),
              //   textCapitalization: TextCapitalization.characters,
              //   textInputAction: TextInputAction.done,
              //   validator: _validateGST,
              // ),
              // SizedBox(height: 3.h),
              Text(
                'Operating Hours',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context, true),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 1.8.h),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outline,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'access_time',
                              size: 5.w,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Opening Time',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  Text(
                                    _formatTime(_openingTime),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context, false),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 1.8.h),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outline,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'access_time',
                              size: 5.w,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Closing Time',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  Text(
                                    _formatTime(_closingTime),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
