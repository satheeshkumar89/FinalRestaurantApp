import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:sizer/sizer.dart';

class AddressDetailsStep extends StatefulWidget {
  final Map<String, dynamic> formData;
  final Function(Map<String, dynamic>) onDataChanged;

  const AddressDetailsStep({
    super.key,
    required this.formData,
    required this.onDataChanged,
  });

  @override
  State<AddressDetailsStep> createState() => _AddressDetailsStepState();
}

class _AddressDetailsStepState extends State<AddressDetailsStep> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pincodeController;
  late TextEditingController _landmarkController;

  final MapController _mapController = MapController();
  LatLng _selectedLocation =
      const LatLng(28.6139, 77.2090); // Default: New Delhi
  bool _isLoadingLocation = false;
  bool _showMap = false;

  @override
  void initState() {
    super.initState();
    _addressLine1Controller =
        TextEditingController(text: widget.formData['addressLine1'] ?? '');
    _addressLine2Controller =
        TextEditingController(text: widget.formData['addressLine2'] ?? '');
    _cityController =
        TextEditingController(text: widget.formData['city'] ?? '');
    _stateController =
        TextEditingController(text: widget.formData['state'] ?? '');
    _pincodeController =
        TextEditingController(text: widget.formData['pincode'] ?? '');
    _landmarkController =
        TextEditingController(text: widget.formData['landmark'] ?? '');

    if (widget.formData['latitude'] != null &&
        widget.formData['longitude'] != null) {
      _selectedLocation = LatLng(
        widget.formData['latitude'] as double,
        widget.formData['longitude'] as double,
      );
    }

    _addressLine1Controller.addListener(_updateFormData);
    _addressLine2Controller.addListener(_updateFormData);
    _cityController.addListener(_updateFormData);
    _stateController.addListener(_updateFormData);
    _pincodeController.addListener(_updateFormData);
    _landmarkController.addListener(_updateFormData);
  }

  void _updateFormData() {
    widget.onDataChanged({
      'addressLine1': _addressLine1Controller.text,
      'addressLine2': _addressLine2Controller.text,
      'city': _cityController.text,
      'state': _stateController.text,
      'pincode': _pincodeController.text,
      'landmark': _landmarkController.text,
      'latitude': _selectedLocation.latitude,
      'longitude': _selectedLocation.longitude,
    });
  }

  @override
  void dispose() {
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validatePincode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pincode is required';
    }
    if (value.length != 6) {
      return 'Pincode must be 6 digits';
    }
    return null;
  }

  Future<void> _getCurrentLocation() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Location services not available on web. Please enter address manually.')),
      );
      return;
    }

    setState(() => _isLoadingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _showMap = true;
      });

      _mapController.move(_selectedLocation, 15);

      await _getAddressFromLatLng(_selectedLocation);
      _updateFormData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get location: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        debugPrint('Placemark found: $place');

        setState(() {
          // Construct Address Line 1
          // Priority: Name -> Street -> SubLocality
          String address1 = '';

          // Start with the most specific name (e.g. "Googleplex")
          if (place.name != null && place.name!.isNotEmpty) {
            address1 = place.name!;
          }

          // Append street if it's different and not already included
          if (place.street != null &&
              place.street!.isNotEmpty &&
              place.street != place.name) {
            if (address1.isNotEmpty) {
              if (!address1.contains(place.street!)) {
                address1 += ', ${place.street}';
              }
            } else {
              address1 = place.street!;
            }
          }

          // Append subLocality if valuable
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            if (address1.isNotEmpty) {
              if (!address1.contains(place.subLocality!)) {
                address1 += ', ${place.subLocality}';
              }
            } else {
              address1 = place.subLocality!;
            }
          }

          _addressLine1Controller.text = address1;

          // Address Line 2 (Optional) - SubAdministrativeArea or Thoroughfare
          String address2 = '';
          if (place.subAdministrativeArea != null &&
              place.subAdministrativeArea!.isNotEmpty) {
            address2 = place.subAdministrativeArea!;
          } else if (place.thoroughfare != null &&
              place.thoroughfare!.isNotEmpty) {
            if (!address1.contains(place.thoroughfare!)) {
              address2 = place.thoroughfare!;
            }
          }
          _addressLine2Controller.text = address2;

          // City
          _cityController.text =
              place.locality ?? place.subAdministrativeArea ?? '';

          // State
          _stateController.text = place.administrativeArea ?? '';

          // Pincode
          _pincodeController.text = place.postalCode ?? '';

          // Landmark - usually thoroughfare or subThoroughfare if not used
          if (place.thoroughfare != null &&
              place.thoroughfare!.isNotEmpty &&
              !address1.contains(place.thoroughfare!) &&
              address2 != place.thoroughfare) {
            _landmarkController.text = place.thoroughfare!;
          }
        });

        // Trigger form update explicitly
        _updateFormData();
      } else {
        debugPrint('No placemarks found for location: $position');
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not fetch address details: $e')),
        );
      }
    }
  }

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
              'Restaurant Address',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Provide your restaurant location details',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 3.h),
            if (!kIsWeb) ...[
              ElevatedButton.icon(
                onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                icon: _isLoadingLocation
                    ? SizedBox(
                        width: 4.w,
                        height: 4.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onPrimary,
                        ),
                      )
                    : CustomIconWidget(
                        iconName: 'my_location',
                        size: 5.w,
                        color: theme.colorScheme.onPrimary,
                      ),
                label: Text(_isLoadingLocation
                    ? 'Getting Location...'
                    : 'Use Current Location'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 6.h),
                ),
              ),
              SizedBox(height: 2.h),
            ],
            if (_showMap && !kIsWeb) ...[
              Container(
                height: 30.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                clipBehavior: Clip.antiAlias,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedLocation,
                    initialZoom: 15.0,
                    onTap: (tapPosition, point) {
                      setState(() {
                        _selectedLocation = point;
                        _updateFormData();
                      });
                      _getAddressFromLatLng(point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.example.dfd_restaurant_partner',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedLocation,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
            ],
            TextFormField(
              controller: _addressLine1Controller,
              decoration: InputDecoration(
                labelText: 'Address Line 1',
                hintText: 'Building/Shop number, Street name',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'location_on_outlined',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (value) => _validateRequired(value, 'Address Line 1'),
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _addressLine2Controller,
              decoration: InputDecoration(
                labelText: 'Address Line 2 (Optional)',
                hintText: 'Area, Colony',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'location_on_outlined',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      labelText: 'City',
                      hintText: 'Enter city',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: 'location_city',
                          size: 5.w,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) => _validateRequired(value, 'City'),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: TextFormField(
                    controller: _stateController,
                    decoration: InputDecoration(
                      labelText: 'State',
                      hintText: 'Enter state',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: 'map',
                          size: 5.w,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) => _validateRequired(value, 'State'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _pincodeController,
              decoration: InputDecoration(
                labelText: 'Pincode',
                hintText: 'Enter 6-digit pincode',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'pin_drop',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: _validatePincode,
            ),
            SizedBox(height: 2.h),
            TextFormField(
              controller: _landmarkController,
              decoration: InputDecoration(
                labelText: 'Landmark (Optional)',
                hintText: 'Nearby landmark',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'place',
                    size: 5.w,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
