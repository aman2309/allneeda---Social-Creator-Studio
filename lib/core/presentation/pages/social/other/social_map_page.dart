import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class SocialMapPage extends StatefulWidget {
  const SocialMapPage({super.key});

  @override
  State<SocialMapPage> createState() => _SocialMapPageState();
}

class _SocialMapPageState extends State<SocialMapPage> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  Set<Marker> _markers = {};
  bool _isLoadingLocation = true;
  bool _hasLocationAccess = false;

  @override
  void initState() {
    super.initState();
    debugPrint('SocialMapPage initialized');
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    await _getCurrentLocation();
    if (_hasLocationAccess) {
      await _loadFriends();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      debugPrint('Checking location permission...');
      // Check via PermissionHelper (no request - permissions flow only)
      if (!mounted) return;
      final hasLocation = await PermissionHelper.instance
          .checkLocationForFeature(context, featureName: 'map');
      if (!mounted) return;
      if (!hasLocation) {
        setState(() {
          _hasLocationAccess = false;
          _isLoadingLocation = false;
        });
        return;
      }

      debugPrint('Getting current position...');
      _currentPosition = await PermissionHelper.instance
          .getCurrentPositionIfAllowed();
      if (!mounted) return;
      _hasLocationAccess = _currentPosition != null;
      if (_currentPosition != null) {
        debugPrint(
          'Current position: ${_currentPosition?.latitude}, ${_currentPosition?.longitude}',
        );
      } else {
        debugPrint('Location access unavailable');
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      _hasLocationAccess = false;
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _loadFriends() async {
    final friendProvider = context.read<FriendRequestProvider>();
    await friendProvider.loadFriends();
    debugPrint('Loaded ${friendProvider.friends.length} friends');
    _createFriendMarkers(friendProvider.friends);
  }

  void _createFriendMarkers(List<Friend> friends) {
    if (!_hasLocationAccess) {
      setState(() => _markers = {});
      return;
    }

    final markers = <Marker>{};
    debugPrint('Creating markers for ${friends.length} friends');

    for (final friend in friends) {
      debugPrint(
        'Friend: ${friend.fullName}, location: ${friend.currentLocation?.coordinates}',
      );
      if (friend.currentLocation != null && friend.currentLocation!.isValid) {
        final markerId = MarkerId(friend.id);
        final marker = Marker(
          markerId: markerId,
          position: LatLng(
            friend.currentLocation!.latitude,
            friend.currentLocation!.longitude,
          ),
          onTap: () => _showFriendProfile(friend),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: friend.fullName,
            snippet: friend.bio ?? 'Tap to view profile',
          ),
        );
        markers.add(marker);
        debugPrint(
          'Created marker for ${friend.fullName} at ${friend.currentLocation!.latitude}, ${friend.currentLocation!.longitude}',
        );
      } else {
        debugPrint('Skipping friend ${friend.fullName} - no valid location');
      }
    }

    debugPrint('Total markers created: ${markers.length}');
    setState(() {
      _markers = markers;
    });
  }

  void _showFriendProfile(Friend friend) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _FriendProfileBottomSheet(friend: friend),
    );
  }

  void _showLocationBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _LocationBottomSheet(),
    );
  }

  Widget _buildLocationDeniedView() {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: SizedBox(
                    width: 41.w,
                    height: 41.w,
                    child: SvgPicture.asset(
                      'assets/icons/map/dismiss_button.svg',
                      width: 41.w,
                      height: 41.w,
                      fit: BoxFit.contain,
                    ),
                  ),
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
                style: AppTypography.h3.copyWith(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'Enable location permission to use the social map.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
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
                    style: AppTypography.button.copyWith(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  'Not Now',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontSize: 15.sp,
                  ),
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
        backgroundColor: const Color(0xFF111111),
        body: Center(child: ThemedLoader(useLightColor: true)),
      );
    }

    if (!_hasLocationAccess) {
      return _buildLocationDeniedView();
    }

    final initialCameraPosition = _currentPosition != null
        ? CameraPosition(
            target: LatLng(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
            ),
            zoom: 14.0,
          )
        : const CameraPosition(
            target: LatLng(28.6139, 77.2090), // Default to New Delhi
            zoom: 10.0,
          );

    debugPrint(
      'Initial camera position: ${initialCameraPosition.target.latitude}, ${initialCameraPosition.target.longitude}',
    );

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            // Google Map
            SizedBox.expand(
              child: GoogleMap(
                initialCameraPosition: initialCameraPosition,
                markers: _markers,
                myLocationEnabled: _hasLocationAccess,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapType: MapType.normal,
                compassEnabled: true,
                onMapCreated: (controller) {
                  debugPrint('Google Map created successfully');
                  _mapController = controller;
                  // Move camera to current location after map is created
                  if (_currentPosition != null) {
                    debugPrint(
                      'Moving camera to current location: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}',
                    );
                    _mapController?.animateCamera(
                      CameraUpdate.newLatLng(
                        LatLng(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                        ),
                      ),
                    );
                  } else {
                    debugPrint('No current position available');
                  }
                },
                onCameraMove: (position) {
                  debugPrint(
                    'Camera moved to: ${position.target.latitude}, ${position.target.longitude}',
                  );
                },
              ),
            ),

            // Status bar gradient overlay
            Positioned(
              top: 0,
              left: -2.w,
              right: 0,
              height: 45.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF111111),
                      const Color(0xFF111111).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Dismiss button
            Positioned(
              top: 48.h,
              left: 16.w,
              child: GestureDetector(
                onTap: () => context.pop(),
                child: SizedBox(
                  width: 41.w,
                  height: 41.w,
                  child: SvgPicture.asset(
                    'assets/icons/map/dismiss_button.svg',
                    width: 41.w,
                    height: 41.w,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Location search bar
            Positioned(
              top: 47.h,
              right: 15.w,
              child: GestureDetector(
                onTap: _showLocationBottomSheet,
                child: Container(
                  width: 277.w,
                  height: 41.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.23),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/map/location_icon.svg',
                        width: 29.w,
                        height: 28.h,
                        fit: BoxFit.contain,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Flexible(
                        child: Text(
                          'Current Location',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 15.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom friends list section
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Consumer<FriendRequestProvider>(
                builder: (context, friendProvider, child) {
                  return Container(
                    height: 84.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(14.r),
                        topRight: Radius.circular(14.r),
                      ),
                    ),
                    padding: EdgeInsets.only(
                      left: 22.w,
                      top: 21.h,
                      right: 22.w,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 41.w,
                          height: 41.w,
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.23),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: SvgPicture.asset(
                            'assets/icons/map/search_icon.svg',
                            width: 29.w,
                            height: 28.h,
                            fit: BoxFit.contain,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        SizedBox(width: 19.w),
                        Expanded(
                          child: friendProvider.isLoadingFriends
                              ? Center(
                                  child: ThemedLoader(
                                    useLightColor: true,
                                    strokeWidth: 2,
                                  ),
                                )
                              : ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: friendProvider.friends.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: 19.w),
                                  itemBuilder: (context, index) {
                                    final friend =
                                        friendProvider.friends[index];
                                    return _FriendAvatar(friend: friend);
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Optionally center map on this friend's location
        if (friend.currentLocation != null) {
          final mapState = context
              .findAncestorStateOfType<_SocialMapPageState>();
          mapState?._mapController?.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(
                friend.currentLocation!.latitude,
                friend.currentLocation!.longitude,
              ),
            ),
          );
        }
      },
      child: Container(
        width: 60.w,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.w),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(100.r),
          child: friend.userImage != null && friend.userImage!.isNotEmpty
              ? Image.network(
                  friend.userImage!,
                  width: 50.w,
                  height: 50.w,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[800],
                    child: Icon(
                      Icons.person,
                      size: 20.w,
                      color: Colors.white54,
                    ),
                  ),
                )
              : Container(
                  color: Colors.grey[800],
                  child: Icon(Icons.person, size: 20.w, color: Colors.white54),
                ),
        ),
      ),
    );
  }
}

class _LocationBottomSheet extends StatelessWidget {
  const _LocationBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 390.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 12.h, bottom: 4.h),
            width: 124.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(1000.r),
            ),
          ),
          // Header
          Container(
            height: 60.h,
            padding: EdgeInsets.fromLTRB(23.w, 18.h, 23.w, 18.h),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: const Color(0xFF696969), width: 1.w),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Location',
                  style: AppTypography.h3.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, size: 24.w, color: Colors.white),
                ),
              ],
            ),
          ),
          // Search bar
          Container(
            margin: EdgeInsets.only(top: 18.h, left: 20.w, right: 20.w),
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 23.w),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(1000.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Search Locations',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: const Color(0xFF696969),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(
                  width: 24.w,
                  height: 24.h,
                  child: SvgPicture.asset(
                    'assets/icons/map/search_icon.svg',
                    width: 24.w,
                    height: 24.h,
                    fit: BoxFit.contain,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Near by Locations section
          Padding(
            padding: EdgeInsets.only(left: 20.w, top: 29.h, bottom: 10.h),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Near by Locations',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: const Color(0xFF696969),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          // Location list
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 23.w),
              children: [
                _LocationItem(location: 'Pune, Maharashtra', isSelected: true),
                Container(
                  height: 1.h,
                  color: const Color(0xFF696969),
                  margin: EdgeInsets.symmetric(vertical: 18.h),
                ),
                _LocationItem(location: 'Noida', isSelected: false),
                Container(
                  height: 1.h,
                  color: const Color(0xFF696969),
                  margin: EdgeInsets.symmetric(vertical: 18.h),
                ),
                _LocationItem(location: 'Madhya Pradesh', isSelected: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationItem extends StatelessWidget {
  const _LocationItem({required this.location, required this.isSelected});

  final String location;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 41.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/icons/map/location_icon.svg',
            width: 29.w,
            height: 28.h,
            fit: BoxFit.contain,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              location,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendProfileBottomSheet extends StatelessWidget {
  const _FriendProfileBottomSheet({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(14.r),
          topRight: Radius.circular(14.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(19.w, 14.h, 23.w, 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Friend avatar
          Container(
            width: 74.w,
            height: 74.w,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
            ),
            child: ClipOval(
              child: friend.userImage != null && friend.userImage!.isNotEmpty
                  ? Image.network(
                      friend.userImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[800],
                        child: Icon(
                          Icons.person,
                          size: 30.w,
                          color: Colors.white54,
                        ),
                      ),
                    )
                  : Container(
                      color: Colors.grey[800],
                      child: Icon(
                        Icons.person,
                        size: 30.w,
                        color: Colors.white54,
                      ),
                    ),
            ),
          ),
          SizedBox(width: 12.w),
          // Friend info
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    friend.fullName,
                    style: AppTypography.h3.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.2.sp,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  if (friend.bio != null && friend.bio!.isNotEmpty)
                    Text(
                      friend.bio!,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.57),
                        letterSpacing: 0.2.sp,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      if (friend.followerCount != null)
                        Text(
                          '${friend.followerCount} followers',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      if (friend.followerCount != null &&
                          friend.followingCount != null)
                        Text(
                          ' • ',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      if (friend.followingCount != null)
                        Text(
                          '${friend.followingCount} following',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Dismiss button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 27.w,
              height: 27.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 18.w, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
