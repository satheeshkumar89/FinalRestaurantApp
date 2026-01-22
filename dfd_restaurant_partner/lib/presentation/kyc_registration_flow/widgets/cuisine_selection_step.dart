import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

class CuisineSelectionStep extends StatefulWidget {
  final Map<String, dynamic> formData;
  final Function(Map<String, dynamic>) onDataChanged;

  const CuisineSelectionStep({
    super.key,
    required this.formData,
    required this.onDataChanged,
  });

  @override
  State<CuisineSelectionStep> createState() => _CuisineSelectionStepState();
}

class _CuisineSelectionStepState extends State<CuisineSelectionStep> {
  List<MenuCategoryModel> _availableCuisines = [];

  late Set<int> _selectedCuisines;

  @override
  void initState() {
    super.initState();
    _selectedCuisines = Set<int>.from(
        (widget.formData['cuisines'] as List<dynamic>?)?.cast<int>() ?? []);

    final state = context.read<ProfileBloc>().state;
    if (state is ProfileLoaded && state.cuisines != null) {
      _availableCuisines = state.cuisines!;
    }

    if (state is! ProfileLoaded || state.cuisines == null) {
      context.read<ProfileBloc>().add(const LoadCuisines());
    }
  }

  void _toggleCuisine(int cuisineId) {
    setState(() {
      if (_selectedCuisines.contains(cuisineId)) {
        _selectedCuisines.remove(cuisineId);
      } else {
        _selectedCuisines.add(cuisineId);
      }
      widget.onDataChanged({
        'cuisines': _selectedCuisines.toList(),
      });
    });
  }

  bool validateStep() {
    if (_selectedCuisines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one cuisine')),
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
        if (state is ProfileLoaded && state.cuisines != null) {
          setState(() {
            _availableCuisines = state.cuisines!;
          });
        }
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cuisine Selection',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Select the cuisines you offer (minimum 1 required)',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 3.h),
            Wrap(
              spacing: 2.w,
              runSpacing: 1.5.h,
              children: _availableCuisines.map((cuisine) {
                final isSelected = _selectedCuisines.contains(cuisine.id);
                return InkWell(
                  onTap: () => _toggleCuisine(cuisine.id),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected) ...[
                          CustomIconWidget(
                            iconName: 'check_circle',
                            size: 4.w,
                            color: theme.colorScheme.onPrimary,
                          ),
                          SizedBox(width: 2.w),
                        ],
                        Text(
                          cuisine.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isSelected
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 3.h),
            if (_selectedCuisines.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'info_outline',
                      size: 5.w,
                      color: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        '${_selectedCuisines.length} cuisine${_selectedCuisines.length > 1 ? 's' : ''} selected',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
