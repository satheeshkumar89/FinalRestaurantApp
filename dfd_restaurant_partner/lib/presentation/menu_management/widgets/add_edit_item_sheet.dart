import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_event.dart';
import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_state.dart';
import 'package:dfd_restaurant_partner/core/features/menu/data/models/menu_models.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:dfd_restaurant_partner/widgets/custom_image_widget.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

/// Bottom sheet for adding or editing menu items
class AddEditItemSheet extends StatefulWidget {
  final Map<String, dynamic>? item;

  const AddEditItemSheet({
    super.key,
    this.item,
  });

  @override
  State<AddEditItemSheet> createState() => _AddEditItemSheetState();
}

class _AddEditItemSheetState extends State<AddEditItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String? _selectedCategory;
  int? _selectedCategoryId;
  bool _isVeg = true;
  bool _isAvailable = true;
  String? _imageUrl;
  XFile? _selectedImage;
  List<String> _categories = [];
  Map<String, int> _categoryIdMap = {};

  @override
  void initState() {
    super.initState();
    // Load categories from API
    context.read<MenuBloc>().add(const LoadCategories());

    if (widget.item != null) {
      _nameController.text = widget.item!['name'] as String;
      _descriptionController.text =
          widget.item!['description'] as String? ?? '';
      _priceController.text = (widget.item!['price'] as double).toString();
      _prepTimeController.text = (widget.item!['prepTime'] as int).toString();
      _selectedCategory = widget.item!['category'] as String;
      _selectedCategoryId = widget.item!['category_id'] as int?;
      _isVeg = widget.item!['isVeg'] as bool;
      _isAvailable = widget.item!['isAvailable'] as bool;
      _imageUrl = widget.item!['image'] as String;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _prepTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (!kIsWeb && source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Camera permission denied')),
            );
          }
          return;
        }
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = image;
          _imageUrl = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: ${e.toString()}')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'camera_alt',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text('Take Photo', style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'photo_library',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text('Choose from Gallery',
                    style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final itemData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'discount_price': 0, // Default to 0 for now
        'image_url': _imageUrl ?? '', // Use existing URL or empty
        'category_id': _selectedCategoryId,
        'is_vegetarian': _isVeg,
        'is_available': _isAvailable,
        'preparation_time': int.parse(_prepTimeController.text.trim()),
      };

      if (widget.item == null) {
        // Add new item
        context.read<MenuBloc>().add(AddMenuItem(
              itemData: itemData,
              imageFile: _selectedImage,
            ));
      } else {
        // Update existing item
        final itemId = widget.item!['id'] as int;
        context.read<MenuBloc>().add(UpdateMenuItem(
              itemId: itemId,
              itemData: itemData,
              imageFile: _selectedImage,
            ));
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 90.h,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageSection(theme),
                    SizedBox(height: 3.h),
                    _buildNameField(theme),
                    SizedBox(height: 2.h),
                    _buildDescriptionField(theme),
                    SizedBox(height: 2.h),
                    _buildCategoryDropdown(theme),
                    SizedBox(height: 2.h),
                    _buildVegNonVegToggle(theme),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Expanded(child: _buildPriceField(theme)),
                        SizedBox(width: 4.w),
                        Expanded(child: _buildPrepTimeField(theme)),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    _buildAvailabilityToggle(theme),
                    SizedBox(height: 3.h),
                    _buildSaveButton(theme),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'close',
              color: theme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              widget.item == null ? 'Add Menu Item' : 'Edit Menu Item',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildImageSection(ThemeData theme) {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        height: 25.h,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: _selectedImage != null || _imageUrl != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _selectedImage != null
                        ? (kIsWeb
                            ? Image.network(
                                _selectedImage!.path,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(_selectedImage!.path),
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ))
                        : CustomImageWidget(
                            imageUrl: _imageUrl!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            semanticLabel: 'Selected food item image',
                          ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: CustomIconWidget(
                          iconName: 'edit',
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                        onPressed: _showImageSourceDialog,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'add_photo_alternate',
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    size: 48,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Add Food Photo',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    'Tap to upload',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildNameField(ThemeData theme) {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Item Name *',
        hintText: 'Enter item name',
        prefixIcon: Padding(
          padding: EdgeInsets.all(3.w),
          child: CustomIconWidget(
            iconName: 'restaurant',
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter item name';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField(ThemeData theme) {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: 'Description',
        hintText: 'Enter item description',
        prefixIcon: Padding(
          padding: EdgeInsets.all(3.w),
          child: CustomIconWidget(
            iconName: 'description',
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
        ),
      ),
      maxLines: 3,
    );
  }

  Widget _buildCategoryDropdown(ThemeData theme) {
    return BlocBuilder<MenuBloc, MenuState>(
      builder: (context, state) {
        // Update categories when loaded
        List<MenuCategoryModel>? loadedCategories;
        if (state is CategoriesLoaded) {
          loadedCategories = state.categories;
        } else if (state is MenuLoaded && state.categories != null) {
          loadedCategories = state.categories;
        }

        if (loadedCategories != null) {
          _categories = loadedCategories.map((cat) => cat.name).toList();
          _categoryIdMap = {for (var cat in loadedCategories) cat.name: cat.id};

          // Set default category if not set
          if (_selectedCategory == null && _categories.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _selectedCategory = _categories.first;
                  _selectedCategoryId = _categoryIdMap[_selectedCategory];
                });
              }
            });
          }
        }

        // Show loading state
        if (state is MenuLoading && _categories.isEmpty) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 3.w),
                Text(
                  'Loading categories...',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        // Show error state
        if (state is MenuError && _categories.isEmpty) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.error.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Failed to load categories',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                SizedBox(height: 1.h),
                TextButton.icon(
                  onPressed: () {
                    context.read<MenuBloc>().add(const LoadCategories());
                  },
                  icon: Icon(Icons.refresh, size: 16),
                  label: Text('Retry'),
                ),
              ],
            ),
          );
        }

        return DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: InputDecoration(
            labelText: 'Category *',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: 'category',
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                size: 20,
              ),
            ),
          ),
          items: _categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: _categories.isEmpty
              ? null
              : (value) {
                  setState(() {
                    _selectedCategory = value;
                    _selectedCategoryId = _categoryIdMap[value];
                  });
                },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a category';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _buildVegNonVegToggle(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Food Type *',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _isVeg = true),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: _isVeg
                        ? Colors.green.withValues(alpha: 0.1)
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isVeg
                          ? Colors.green
                          : theme.colorScheme.outline.withValues(alpha: 0.2),
                      width: _isVeg ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'circle',
                        color: Colors.green,
                        size: 12,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Veg',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _isVeg
                              ? Colors.green
                              : theme.colorScheme.onSurface,
                          fontWeight:
                              _isVeg ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _isVeg = false),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: !_isVeg
                        ? Colors.red.withValues(alpha: 0.1)
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: !_isVeg
                          ? Colors.red
                          : theme.colorScheme.outline.withValues(alpha: 0.2),
                      width: !_isVeg ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'circle',
                        color: Colors.red,
                        size: 12,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Non-Veg',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: !_isVeg
                              ? Colors.red
                              : theme.colorScheme.onSurface,
                          fontWeight:
                              !_isVeg ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceField(ThemeData theme) {
    return TextFormField(
      controller: _priceController,
      decoration: InputDecoration(
        labelText: 'Price *',
        hintText: '0.00',
        prefixIcon: Padding(
          padding: EdgeInsets.all(3.w),
          child: CustomIconWidget(
            iconName: 'attach_money',
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Enter price';
        }
        if (double.tryParse(value) == null) {
          return 'Invalid price';
        }
        return null;
      },
    );
  }

  Widget _buildPrepTimeField(ThemeData theme) {
    return TextFormField(
      controller: _prepTimeController,
      decoration: InputDecoration(
        labelText: 'Prep Time *',
        hintText: 'Minutes',
        prefixIcon: Padding(
          padding: EdgeInsets.all(3.w),
          child: CustomIconWidget(
            iconName: 'schedule',
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
        ),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Enter time';
        }
        if (int.tryParse(value) == null) {
          return 'Invalid time';
        }
        return null;
      },
    );
  }

  Widget _buildAvailabilityToggle(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Item Availability',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  _isAvailable ? 'Available for orders' : 'Not available',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isAvailable,
            onChanged: (value) => setState(() => _isAvailable = value),
            activeColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveItem,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 2.h),
        ),
        child: Text(
          widget.item == null ? 'Add Item' : 'Save Changes',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
