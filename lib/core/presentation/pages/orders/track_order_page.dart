import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/track_order_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

/// Track order page showing live delivery status and courier info.
class TrackOrderPage extends StatefulWidget {
  const TrackOrderPage({super.key, this.orderId});

  final int? orderId;

  @override
  State<TrackOrderPage> createState() => _TrackOrderPageState();
}

class _TrackOrderPageState extends State<TrackOrderPage> {
  late TrackOrderProvider _trackOrderProvider;
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  // TODO: Replace these with actual coordinates from your API
  // Demo coordinates for restaurant and delivery location
  static const LatLng _restaurantLocation = LatLng(
    37.4220,
    -122.0841,
  ); // Google HQ as demo
  static const LatLng _deliveryLocation = LatLng(
    37.4275,
    -122.0697,
  ); // Stanford as demo
  static const LatLng _initialCameraPosition = LatLng(
    37.4247,
    -122.0769,
  ); // Center between them

  @override
  void initState() {
    super.initState();
    _trackOrderProvider = di.sl<TrackOrderProvider>();
    _setupMarkers();

    // Start tracking if orderId is provided
    if (widget.orderId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _trackOrderProvider.startTracking(widget.orderId!);
      });
    }
  }

  void _setupMarkers() {
    // Restaurant marker
    _markers.add(
      Marker(
        markerId: const MarkerId('restaurant'),
        position: _restaurantLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(
          title: 'Restaurant',
          snippet: 'Order pickup location',
        ),
      ),
    );

    // Delivery location marker
    _markers.add(
      Marker(
        markerId: const MarkerId('delivery'),
        position: _deliveryLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(
          title: 'Delivery Location',
          snippet: 'Your delivery address',
        ),
      ),
    );

    // Draw route line between restaurant and delivery
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route'),
        points: [_restaurantLocation, _deliveryLocation],
        color: AppColors.brandRed,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;

    // Fit bounds to show both markers
    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            _deliveryLocation.latitude < _restaurantLocation.latitude
                ? _deliveryLocation.latitude
                : _restaurantLocation.latitude,
            _deliveryLocation.longitude < _restaurantLocation.longitude
                ? _deliveryLocation.longitude
                : _restaurantLocation.longitude,
          ),
          northeast: LatLng(
            _deliveryLocation.latitude > _restaurantLocation.latitude
                ? _deliveryLocation.latitude
                : _restaurantLocation.latitude,
            _deliveryLocation.longitude > _restaurantLocation.longitude
                ? _deliveryLocation.longitude
                : _restaurantLocation.longitude,
          ),
        ),
        100, // padding
      ),
    );
  }

  @override
  void dispose() {
    _trackOrderProvider.stopTracking();
    _mapController?.dispose();
    super.dispose();
  }

  static const String _restaurantAsset =
      'assets/images/orders/restaurant_abc_stores.png';
  static const String _courierAsset = 'assets/images/orders/courier_robert.png';
  static const String _deliveryVehicleAsset =
      'assets/images/orders/delivery_vehicle.png';

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final estimatedLabel =
        localizations?.translate('trackOrderEstimatedTimeLabel') ??
        'Estimated delivery time';

    return ChangeNotifierProvider.value(
      value: _trackOrderProvider,
      child: Consumer<TrackOrderProvider>(
        builder: (context, provider, _) {
          // Show loading indicator while fetching initial data
          if (provider.isLoading && provider.order == null) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.lightBlack),
                  onPressed: () => context.pop(),
                ),
                title: Text(
                  localizations?.translate('trackOrderTitle') ?? 'Track Order',
                  style: AppTypography.h3.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                centerTitle: true,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ThemedLoader(strokeWidth: 3.w),
                    SizedBox(height: 24.h),
                    Text(
                      localizations?.translate('trackOrderLoadingOrder') ??
                          'Loading order details...',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Order #${widget.orderId ?? ''}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 13.sp,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Show error if any
          if (provider.error != null && provider.order == null) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.lightBlack),
                  onPressed: () => context.pop(),
                ),
                title: Text(
                  localizations?.translate('trackOrderTitle') ?? 'Track Order',
                  style: AppTypography.h3.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                centerTitle: true,
              ),
              body: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64.w, color: Colors.red),
                      SizedBox(height: 16.h),
                      Text(
                        localizations?.translate('trackOrderLoadError') ??
                            'Failed to load order',
                        style: AppTypography.h3.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Order #${widget.orderId ?? ''}',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 13.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        onPressed: () {
                          if (widget.orderId != null) {
                            provider.refresh(widget.orderId!);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandRed,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 32.w,
                            vertical: 12.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          localizations?.translate('retry') ?? 'Retry',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final order = provider.order;
          final orderedAtTemplate =
              localizations?.translate('trackOrderOrderedAt') ??
              'Ordered at {date}';
          final orderedAtText = order != null
              ? orderedAtTemplate.replaceAll(
                  '{date}',
                  '${order.createdAt.day} ${_getMonthName(order.createdAt.month)}, ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}',
                )
              : orderedAtTemplate.replaceAll('{date}', '23 July, 10:00pm');

          // Get order details
          final restaurantName = order?.products.isNotEmpty == true
              ? order!.products.first.itemDetails?.businessBranch?.firstName ??
                    'Restaurant'
              : 'ABC Stores, Noida';

          final items =
              order?.products
                  .map(
                    (p) => '${p.quantity} X ${p.itemDetails?.name ?? 'Item'}',
                  )
                  .toList() ??
              ['1 X Harpic', '2 Kg X Apple'];

          return _buildTrackingUI(
            context: context,
            localizations: localizations,
            estimatedLabel: estimatedLabel,
            orderedAtText: orderedAtText,
            restaurantName: restaurantName,
            items: items,
            orderStatus: order?.orderStatus ?? 'Pending',
          );
        },
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Widget _buildTrackingUI({
    required BuildContext context,
    required AppLocalizations? localizations,
    required String estimatedLabel,
    required String orderedAtText,
    required String restaurantName,
    required List<String> items,
    required String orderStatus,
  }) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Google Maps with markers and route
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _initialCameraPosition,
              zoom: 13.5,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: true,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            mapType: MapType.normal,
            padding: EdgeInsets.only(top: 100.h, bottom: 300.h),
          ),
          // Positioned(
          //   top: 117.h,
          //   right: 24.w,
          //   child: _DestinationMarker(label: 'Goodluck Coffee'),
          // ),

          // Positioned(
          //   top: 319.h,
          //   left: (1.sw / 2) - 38.w,
          //   child: Transform.rotate(
          //     angle: 42.5 * math.pi / 180,
          //     child: _RouteLabel(text: 'NITL 2nd Stage'),
          //   ),
          // ),
          // Positioned(
          //   top: 452.h,
          //   left: (1.sw / 2) - 38.w,
          //   child: _EtaLabel(text: '36 Mins'),
          // ),
          // Positioned(
          //   bottom: 651.h,
          //   left: (1.sw / 2) + 50.w,
          //   child: _PickupMarker(label: 'Goodluck Coffee'),
          // ),
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 50.h, 24.w, 0),
            child: Row(
              children: [
                _BackButton(onTap: () => context.pop()),
                SizedBox(width: 20.w),
                Text(
                  localizations?.translate('trackOrderTitle') ?? 'Track Order',
                  style: AppTypography.h3.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(width: 20.w),
                _HomeButton(onTap: () => context.go(AppRoutes.dashboard)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _OrderDetailsCard(
              restaurantName: restaurantName,
              orderedAt: orderedAtText,
              items: items,
              restaurantImage: _restaurantAsset,
              orderStatus: orderStatus,
              onTap: () => _showDetailsSheet(
                context: context,
                estimatedLabel: estimatedLabel,
                orderedAtText: orderedAtText,
                restaurantName: restaurantName,
                items: items,
                courierRole:
                    localizations?.translate('trackOrderCourierRole') ??
                    'Courier',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailsSheet({
    required BuildContext context,
    required String estimatedLabel,
    required String orderedAtText,
    required String restaurantName,
    required List<String> items,
    required String courierRole,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (modalContext) {
        return _TrackOrderBottomSheet(
          estimatedLabel: estimatedLabel,
          orderedAt: orderedAtText,
          restaurantName: restaurantName,
          items: items,
          courierRole: courierRole,
        );
      },
    );
  }
}

class _OrderDetailsCard extends StatefulWidget {
  const _OrderDetailsCard({
    required this.restaurantName,
    required this.orderedAt,
    required this.items,
    required this.restaurantImage,
    required this.orderStatus,
    required this.onTap,
  });

  final String restaurantName;
  final String orderedAt;
  final List<String> items;
  final String restaurantImage;
  final String orderStatus;
  final VoidCallback onTap;

  @override
  State<_OrderDetailsCard> createState() => _OrderDetailsCardState();
}

class _OrderDetailsCardState extends State<_OrderDetailsCard> {
  bool _hasOpenedSheet = false;

  void _handleDragEnd(DragEndDetails details) {
    // Only open if not already opened and dragged up with sufficient velocity
    if (!_hasOpenedSheet && details.velocity.pixelsPerSecond.dy < -500) {
      _hasOpenedSheet = true;
      widget.onTap();
      // Reset flag after a delay to allow sheet to close
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _hasOpenedSheet = false;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: GestureDetector(
        onVerticalDragEnd: _handleDragEnd,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: 0.25.sh, // Max height of 25% of screen height
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3A7799).withOpacity(0.15),
                blurRadius: 40.r,
                offset: Offset(0, -12.h),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle - only for visual indication, drag works on entire card
              GestureDetector(
                onVerticalDragEnd: _handleDragEnd,
                child: Padding(
                  padding: EdgeInsets.only(top: 16.h),
                  child: Center(
                    child: Container(
                      width: 70.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD8E3ED),
                        borderRadius: BorderRadius.circular(80.r),
                      ),
                    ),
                  ),
                ),
              ),
              // Content with ellipsis handling and overflow clipping
              Flexible(
                child: ClipRect(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 24.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: Image.asset(
                            widget.restaurantImage,
                            width: 78.w,
                            height: 78.w,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 78.w,
                                height: 78.w,
                                color: Colors.grey[300],
                                child: Icon(
                                  Icons.store,
                                  size: 40.w,
                                  color: Colors.grey[600],
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.restaurantName,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.lightBlack,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                widget.orderedAt,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF8B8B8B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 8.h),
                              // Limit items to prevent overflow
                              ...widget.items
                                  .take(3)
                                  .map(
                                    (item) => Padding(
                                      padding: EdgeInsets.only(bottom: 2.h),
                                      child: Text(
                                        item,
                                        style: AppTypography.bodySmall.copyWith(
                                          fontSize: 12.sp,
                                          color: const Color(0xFF646982),
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                              // Show indicator if there are more items
                              if (widget.items.length > 3)
                                Padding(
                                  padding: EdgeInsets.only(top: 2.h),
                                  child: Text(
                                    '+${widget.items.length - 3} more',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: const Color(0xFF646982),
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
        ),
      ),
    );
  }
}

class _TrackOrderBottomSheet extends StatelessWidget {
  const _TrackOrderBottomSheet({
    required this.estimatedLabel,
    required this.orderedAt,
    required this.restaurantName,
    required this.items,
    required this.courierRole,
  });

  final String estimatedLabel;
  final String orderedAt;
  final String restaurantName;
  final List<String> items;
  final String courierRole;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: 0.85.sh, // Max height of 85% of screen height
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main Card
            Container(
              width: 1.sw,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3A7799).withOpacity(0.15),
                    blurRadius: 40.r,
                    offset: Offset(0, -2.h),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    margin: EdgeInsets.only(top: 6.h),
                    width: 71.5.w,
                    height: 7.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8E3ED),
                      borderRadius: BorderRadius.circular(80.r),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(29.6.w, 36.h, 29.6.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Restaurant Info
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Restaurant Image
                            Container(
                              width: 68.w,
                              height: 68.w,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.asset(
                                  _TrackOrderPageState._restaurantAsset,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[300],
                                      child: Icon(Icons.store, size: 32.w),
                                    );
                                  },
                                ),
                              ),
                            ),
                            SizedBox(width: 15.w),
                            // Restaurant Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    restaurantName,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF181C2E),
                                    ),
                                  ),
                                  Text(
                                    orderedAt,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 13.sp,
                                      color: const Color(0xFFA0A5BA),
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  for (final item in items)
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 2.h),
                                      child: Text(
                                        item,
                                        style: AppTypography.bodySmall.copyWith(
                                          fontSize: 11.sp,
                                          color: const Color(0xFF646982),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        // Order Ready Time
                        Center(
                          child: Column(
                            children: [
                              Text(
                                estimatedLabel.toUpperCase(),
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 13.sp,
                                  color: const Color(0xFFA0A5BA),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '20 min',
                                style: AppTypography.h2.copyWith(
                                  fontSize: 30.sp,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF181C2E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                        // Timeline
                        _OrderTimeline(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Contact Card
            Container(
              width: 1.sw,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 32.h),
              child: Row(
                children: [
                  // Profile Image
                  Container(
                    width: 45.w,
                    height: 45.w,
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22.5.r),
                      child: Image.asset(
                        _TrackOrderPageState._courierAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(Icons.person, size: 24.w),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Manager Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Robert F.',
                          style: AppTypography.h3.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF181C2E),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          courierRole,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 14.sp,
                            color: const Color(0xFFA0A5BA),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Call Button
                  GestureDetector(
                    onTap: () {
                      context.push(
                        '${AppRoutes.call}?contactName=Robert F.&phoneNumber=+1 1234567890',
                      );
                    },
                    child: Container(
                      width: 46.w,
                      height: 46.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.brandRed,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brandRed.withOpacity(0.3),
                            blurRadius: 12.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Icon(Icons.call, color: Colors.white, size: 20.w),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Chat Button
                  GestureDetector(
                    onTap: () {
                      context.push(
                        '${AppRoutes.messageDetail}?contactName=Robert F.&contactAvatar=${_TrackOrderPageState._courierAsset}&isOnline=true',
                      );
                    },
                    child: Container(
                      width: 46.w,
                      height: 46.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: AppColors.brandRed,
                          width: 1.w,
                        ),
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline,
                        color: AppColors.brandRed,
                        size: 20.w,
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
}

class _OrderTimeline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step 1: Order Received (Completed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 19.w,
              height: 19.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandRed,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 7.w),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                AppLocalizations.of(
                      context,
                    )?.translate('trackOrderStatusReceived') ??
                    'Your order has been received',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.brandRed,
                ),
              ),
            ),
          ],
        ),
        // Connector Line 1
        Padding(
          padding: EdgeInsets.only(left: 10.w, top: 6.h, bottom: 6.h),
          child: Container(width: 2.w, height: 40.h, color: AppColors.brandRed),
        ),
        // Step 2: Preparing (In Progress)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandRed,
              ),
              child: Center(
                child: SizedBox(
                  width: 11.5.w,
                  height: 11.5.w,
                  child: ThemedLoader(useLightColor: true, strokeWidth: 2.w),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                AppLocalizations.of(
                      context,
                    )?.translate('trackOrderStatusPreparing') ??
                    'The restaurant is preparing your food',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFA0A5BA),
                ),
              ),
            ),
          ],
        ),
        // Connector Line 2
        Padding(
          padding: EdgeInsets.only(left: 10.w, top: 6.h, bottom: 6.h),
          child: Container(
            width: 2.w,
            height: 40.h,
            color: const Color(0xFFA0A5BA),
          ),
        ),
        // Step 3: Picked Up (Pending)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFFA0A5BA), width: 1.w),
              ),
              child: Icon(
                Icons.check,
                color: const Color(0xFFA0A5BA),
                size: 7.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                AppLocalizations.of(
                      context,
                    )?.translate('trackOrderStatusPickedUp') ??
                    'Your order has been picked up for delivery',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFA0A5BA),
                ),
              ),
            ),
          ],
        ),
        // Connector Line 3
        Padding(
          padding: EdgeInsets.only(left: 10.w, top: 0.h, bottom: 0.h),
          child: Container(
            width: 2.w,
            height: 40.h,
            color: const Color(0xFFA0A5BA),
          ),
        ),
        // Step 4: Arriving (Pending)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFFA0A5BA), width: 1.w),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                AppLocalizations.of(
                      context,
                    )?.translate('trackOrderStatusArriving') ??
                    'Order arriving soon!',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFA0A5BA),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
      ],
    );
  }
}

class _TrackRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.66)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.45,
        size.width * 0.55,
        size.height * 0.35,
      )
      ..lineTo(size.width * 0.74, size.height * 0.24);

    final paint = Paint()
      ..color = AppColors.brandRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.w
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(color: AppColors.accentDark, width: 1.w),
        ),
        padding: EdgeInsets.only(
          left: 15.w,
          right: 10.w,
          top: 12.h,
          bottom: 12.h,
        ),
        child: Icon(Icons.arrow_back_ios, color: AppColors.accentDark),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  const _HomeButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 28.w,
        height: 28.w,
        child: SvgPicture.asset(
          'assets/icons/orders/home_icon.svg',
          width: 28.w,
          height: 28.w,
        ),
      ),
    );
  }
}

class _DestinationMarker extends StatelessWidget {
  const _DestinationMarker({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 5.8.w, vertical: 5.8.h),
          decoration: BoxDecoration(
            color: const Color(0xFF818181),
            borderRadius: BorderRadius.circular(4.6.r),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 8.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF3F3F3),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: AppColors.brandRed, width: 2.w),
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/orders/location_icon.svg',
              width: 17.w,
              height: 17.w,
            ),
          ),
        ),
      ],
    );
  }
}

class _CourierMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 49.w,
      height: 49.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Image.asset(
          _TrackOrderPageState._deliveryVehicleAsset,
          width: 49.w,
          height: 49.w,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _RouteLabel extends StatelessWidget {
  const _RouteLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.6.w, vertical: 5.6.h),
      decoration: BoxDecoration(
        color: const Color(0xFF818181),
        borderRadius: BorderRadius.circular(4.5.r),
      ),
      child: Text(
        text,
        style: AppTypography.bodySmall.copyWith(
          fontSize: 7.9.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFF3F3F3),
        ),
      ),
    );
  }
}

class _EtaLabel extends StatelessWidget {
  const _EtaLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.brandRed,
        ),
      ),
    );
  }
}

class _PickupMarker extends StatelessWidget {
  const _PickupMarker({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 5.8.w, vertical: 5.8.h),
          decoration: BoxDecoration(
            color: const Color(0xFF818181),
            borderRadius: BorderRadius.circular(4.6.r),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 8.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF3F3F3),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: 73.w,
          height: 73.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/orders/location_icon.svg',
              width: 17.w,
              height: 17.w,
            ),
          ),
        ),
      ],
    );
  }
}
