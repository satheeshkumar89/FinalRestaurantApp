import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_event.dart';
import 'package:dfd_restaurant_partner/core/features/profile/bloc/profile_state.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

class DocumentUploadStep extends StatefulWidget {
  final Map<String, dynamic> formData;
  final Function(Map<String, dynamic>) onDataChanged;

  const DocumentUploadStep({
    super.key,
    required this.formData,
    required this.onDataChanged,
  });

  @override
  State<DocumentUploadStep> createState() => _DocumentUploadStepState();
}

class _DocumentUploadStepState extends State<DocumentUploadStep> {
  final ImagePicker _picker = ImagePicker();

  XFile? _panCardImage;
  XFile? _fssaiImage;
  XFile? _gstImage;
  XFile? _restaurantImage;

  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadExistingImages();
  }

  void _loadExistingImages() {
    if (widget.formData['panCardImage'] != null) {
      _panCardImage = widget.formData['panCardImage'] as XFile;
    }
    // if (widget.formData['aadharFrontImage'] != null) {
    //   _aadharFrontImage = widget.formData['aadharFrontImage'] as XFile;
    // }
    // if (widget.formData['aadharBackImage'] != null) {
    //   _aadharBackImage = widget.formData['aadharBackImage'] as XFile;
    // }
    if (widget.formData['fssaiImage'] != null) {
      _fssaiImage = widget.formData['fssaiImage'] as XFile;
    }
    if (widget.formData['gstImage'] != null) {
      _gstImage = widget.formData['gstImage'] as XFile;
    }
    if (widget.formData['restaurantImage'] != null) {
      _restaurantImage = widget.formData['restaurantImage'] as XFile;
    }
  }

  void _updateFormData() {
    widget.onDataChanged({
      'panCardImage': _panCardImage,
      // 'aadharFrontImage': _aadharFrontImage,
      // 'aadharBackImage': _aadharBackImage,
      'fssaiImage': _fssaiImage,
      'gstImage': _gstImage,
      'restaurantImage': _restaurantImage,
    });
  }

  Future<bool> _requestPermission(ImageSource source) async {
    if (kIsWeb) return true;

    Permission permission;
    if (source == ImageSource.camera) {
      permission = Permission.camera;
    } else {
      // For gallery, we might need photos or media library
      if (Platform.isAndroid) {
        // Android 13+ uses photos, older uses storage
        // permission_handler handles this mapping for Permission.photos usually,
        // but for safety on older Android we might check storage.
        // However, image_picker usually handles this.
        // Let's try Permission.photos first.
        permission = Permission.photos;
      } else {
        permission = Permission.photos;
      }
    }

    PermissionStatus status = await permission.status;

    if (status.isDenied) {
      status = await permission.request();
    }

    if (status.isPermanentlyDenied) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Permission Required'),
            content: Text(
                '${source == ImageSource.camera ? "Camera" : "Photo Library"} permission is required to upload documents. Please enable it in settings.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  openAppSettings();
                },
                child: const Text('Settings'),
              ),
            ],
          ),
        );
      }
      return false;
    }

    return status.isGranted || status.isLimited;
  }

  Future<void> _pickImage(String documentType) async {
    try {
      final ImageSource? source = await _showImageSourceDialog();
      if (source == null) return;

      // Request permission based on source
      final hasPermission = await _requestPermission(source);
      if (!hasPermission) return;

      setState(() => _isUploading = true);

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          switch (documentType) {
            case 'panCard':
              _panCardImage = image;
              break;
            // case 'aadharFront':
            //   _aadharFrontImage = image;
            //   break;
            // case 'aadharBack':
            //   _aadharBackImage = image;
            //   break;
            case 'fssai':
              _fssaiImage = image;
              break;
            case 'gst':
              _gstImage = image;
              break;
            case 'restaurant':
              _restaurantImage = image;
              break;
          }
          _updateFormData();
        });

        String apiDocumentType = documentType;
        if (documentType == 'fssai') apiDocumentType = 'fssai_license';
        if (documentType == 'restaurant') apiDocumentType = 'restaurant_photo';

        if (mounted) {
          context.read<ProfileBloc>().add(UploadDocument(
                file: image,
                documentType: apiDocumentType,
              ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  bool validateStep() {
    // if (_panCardImage == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Please upload PAN Card')),
    //   );
    //   return false;
    // }
    // // if (_aadharFrontImage == null || _aadharBackImage == null) {
    // //   ScaffoldMessenger.of(context).showSnackBar(
    // //     const SnackBar(
    // //         content: Text('Please upload both sides of Aadhar Card')),
    // //   );
    // //   return false;
    // // }
    // if (_fssaiImage == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Please upload FSSAI License')),
    //   );
    //   return false;
    // }
    // if (_gstImage == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('PleaFse upload GST Certificate')),
    //   );
    //   return false;
    // }
    // if (_restaurantImage == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Please upload Restaurant Photo')),
    //   );
    //   return false;
    // }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded && state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message!)),
          );
        }
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Document Upload',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Upload clear photos of required documents',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 3.h),
            // _buildDocumentCard(
            //   context: context,
            //   title: 'PAN Card',
            //   subtitle: 'Upload owner\'s PAN card',
            //   image: _panCardImage,
            //   onTap: () => _pickImage('panCard'),
            //   isRequired: true,
            // ),
            // SizedBox(height: 2.h),
            // _buildDocumentCard(
            //   context: context,
            //   title: 'Aadhar Card (Front)',
            //   subtitle: 'Upload front side of Aadhar',
            //   image: _aadharFrontImage,
            //   onTap: () => _pickImage('aadharFront'),
            //   isRequired: true,
            // ),
            // SizedBox(height: 2.h),
            // _buildDocumentCard(
            //   context: context,
            //   title: 'Aadhar Card (Back)',
            //   subtitle: 'Upload back side of Aadhar',
            //   image: _aadharBackImage,
            //   onTap: () => _pickImage('aadharBack'),
            //   isRequired: true,
            // ),
            // SizedBox(height: 2.h),
            _buildDocumentCard(
              context: context,
              title: 'FSSAI License',
              subtitle: 'Upload FSSAI license certificate',
              image: _fssaiImage,
              onTap: () => _pickImage('fssai'),
              isRequired: true,
            ),
            SizedBox(height: 2.h),
            // _buildDocumentCard(
            //   context: context,
            //   title: 'GST Certificate',
            //   subtitle: 'Upload GST registration certificate',
            //   image: _gstImage,
            //   onTap: () => _pickImage('gst'),
            //   isRequired: true,
            // ),
            // SizedBox(height: 2.h),
            _buildDocumentCard(
              context: context,
              title: 'Restaurant Photo',
              subtitle: 'Upload a clear photo of your restaurant',
              image: _restaurantImage,
              onTap: () => _pickImage('restaurant'),
              isRequired: true,
            ),
            SizedBox(height: 2.h),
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
                      'Ensure all documents are clear and readable. Blurred images may delay verification.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required XFile? image,
    required VoidCallback onTap,
    required bool isRequired,
  }) {
    final theme = Theme.of(context);
    final hasImage = image != null;

    return InkWell(
      onTap: _isUploading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasImage
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            width: hasImage ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: hasImage
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.outline,
                ),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                          ? Image.network(
                              image.path,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(image.path),
                              fit: BoxFit.cover,
                            ),
                    )
                  : Center(
                      child: CustomIconWidget(
                        iconName: 'add_a_photo',
                        size: 8.w,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isRequired)
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Required',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  if (hasImage) ...[
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'check_circle',
                          size: 4.w,
                          color: theme.colorScheme.primary,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Uploaded',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 2.w),
            CustomIconWidget(
              iconName: hasImage ? 'edit' : 'camera_alt',
              size: 6.w,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
