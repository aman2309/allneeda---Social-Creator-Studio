import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Result returned when user selects a location on the map.
class LocationSelectResult {
  const LocationSelectResult({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String address;
  final double latitude;
  final double longitude;
}

/// Page for selecting location via an interactive map.
/// Shows current location by default; user drags the map to position the pin.
class SocialLocationSelectPage extends StatefulWidget {
  const SocialLocationSelectPage({super.key});

  @override
  State<SocialLocationSelectPage> createState() =>
      _SocialLocationSelectPageState();
}

class _SocialLocationSelectPageState extends State<SocialLocationSelectPage> {
  GoogleMapController? _mapController;
  LatLng _selectedPosition = const LatLng(
    28.6139,
    77.2090,
  ); // Default: New Delhi
  String _address = 'Loading...';
  bool _isLoadingLocation = true;
  bool _isGeocoding = false;
  bool _hasLocationAccess = false;
  Timer? _geocodeDebounce;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check location permission (no request - use PermissionHelper)
      if (!mounted) return;
      final hasLocation = await PermissionHelper.instance
          .checkLocationForFeature(context, featureName: 'selecting location');
      if (!mounted) return;
      if (!hasLocation) {
        if (mounted) {
          setState(() {
            _hasLocationAccess = false;
            _isLoadingLocation = false;
            _address = 'Location permission denied';
          });
        }
        return;
      }

      final position = await PermissionHelper.instance
          .getCurrentPositionIfAllowed();
      if (position == null) {
        if (mounted) {
          setState(() {
            _hasLocationAccess = false;
            _isLoadingLocation = false;
            _address = 'Location permission denied';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _hasLocationAccess = true;
          _selectedPosition = LatLng(position.latitude, position.longitude);
          _isLoadingLocation = false;
          _address = 'Getting address...';
        });
        _reverseGeocode(_selectedPosition);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasLocationAccess = false;
          _isLoadingLocation = false;
          _address = 'Location permission denied';
        });
      }
    }
  }

  Future<void> _reverseGeocode(LatLng position) async {
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;
      setState(() => _isGeocoding = true);

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (!mounted) return;
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          setState(() {
            _address = LocationAddressFormatter.formatPlacemark(p);
            if (_address.isEmpty) {
              _address =
                  '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
            }
          });
        } else {
          setState(() {
            _address =
                '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _address =
                '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
          });
        }
      } finally {
        if (mounted) setState(() => _isGeocoding = false);
      }
    });
  }

  void _onCameraMove(CameraPosition position) {
    _selectedPosition = position.target;
  }

  void _onCameraIdle() {
    if (!_hasLocationAccess) return;
    _reverseGeocode(_selectedPosition);
  }

  void _onConfirm() {
    Navigator.of(context).pop(
      LocationSelectResult(
        address: _address,
        latitude: _selectedPosition.latitude,
        longitude: _selectedPosition.longitude,
      ),
    );
  }

  void _centerOnCurrentLocation() async {
    if (!_hasLocationAccess) return;
    try {
      final position = await PermissionHelper.instance
          .getCurrentPositionIfAllowed();
      if (position == null) return;
      if (!mounted) return;
      final latLng = LatLng(position.latitude, position.longitude);
      _mapController?.animateCamera(CameraUpdate.newLatLng(latLng));
      setState(() {
        _selectedPosition = latLng;
        _address = 'Getting address...';
      });
      _reverseGeocode(latLng);
    } catch (_) {}
  }

  Widget _buildLocationDeniedView() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1724),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.location_off_outlined,
                color: Colors.white70,
                size: 64.w,
              ),
              SizedBox(height: 20.h),
              Text(
                'Location Permission Required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'Enable location permission to add a location to your post.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14.sp,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 28.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: () async {
                    await openAppSettings();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF467E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Open Settings',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Not Now',
                  style: TextStyle(color: Colors.white70, fontSize: 15.sp),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingLocation) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1724),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ThemedLoader(useLightColor: true),
              SizedBox(height: 16.h),
              Text(
                'Getting your location...',
                style: TextStyle(color: Colors.white70, fontSize: 14.sp),
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasLocationAccess) {
      return _buildLocationDeniedView();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F1724),
      body: Stack(
        children: [
          // Map - user drags to move; pin is fixed at center
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedPosition,
              zoom: 15.0,
            ),
            myLocationEnabled: _hasLocationAccess,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
            compassEnabled: true,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
          ),

          // Gradient overlay at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 45.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF111111),
                    const Color(0xFF111111).withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20.w,
                ),
              ),
            ),
          ),

          // Center pin (fixed - map moves under it)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  size: 56.w,
                  color: const Color(0xFFFF467E),
                ),
                SizedBox(height: 4.h),
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF467E),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ],
            ),
          ),

          // Current location FAB
          Positioned(
            bottom: 140.h,
            right: 16.w,
            child: GestureDetector(
              onTap: _centerOnCurrentLocation,
              child: Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.my_location,
                  color: const Color(0xFF333333),
                  size: 24.w,
                ),
              ),
            ),
          ),

          // Address card and Select button at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20.w,
                20.h,
                20.w,
                MediaQuery.of(context).padding.bottom + 20.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Address preview
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: const Color(0xFFFF467E),
                        size: 24.w,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          _isGeocoding ? 'Getting address...' : _address,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  // Select Address button
                  GestureDetector(
                    onTap: _isGeocoding ? null : _onConfirm,
                    child: Container(
                      width: double.infinity,
                      height: 52.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFF299FF1),
                            Color(0xFFB33BC2),
                            Color(0xFFF9246B),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "Select location",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
