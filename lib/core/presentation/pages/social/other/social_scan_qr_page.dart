import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../services/permission_helper.dart';
import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import '../../../../utils/qr_scan_navigation.dart';
import '../../../../utils/qr_scan_payload_parser.dart';

/// Page for scanning QR codes
class SocialScanQrPage extends StatefulWidget {
  const SocialScanQrPage({super.key});

  @override
  State<SocialScanQrPage> createState() => _SocialScanQrPageState();
}

class _SocialScanQrPageState extends State<SocialScanQrPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _hasPermission = false;
  bool _isCheckingPermission = true;
  bool _isHandlingScan = false;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted || status.isLimited || status.isProvisional) {
      if (mounted) {
        setState(() {
          _hasPermission = true;
          _isCheckingPermission = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isCheckingPermission = false);
        final granted = await PermissionHelper.instance.checkForFeature(
          context,
          permission: Permission.camera,
          featureName: 'scanning QR codes',
        );
        if (mounted) {
          setState(() => _hasPermission = granted);
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleQrCode(BarcodeCapture capture) async {
    if (_isHandlingScan) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    final userId = QrScanPayloadParser.parseUserId(rawValue);
    if (userId == null) return;

    _isHandlingScan = true;
    await _controller.stop();

    if (!mounted) return;
    await QrScanNavigation.openScannedUserProfile(
      context,
      rawPayload: rawValue,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background image with blur overlay
          _buildBackground(),
          // Camera view
          if (_hasPermission && !_isCheckingPermission)
            _buildCameraView()
          else if (_isCheckingPermission)
            _buildLoadingView()
          else
            _buildPermissionDeniedView(),
          // Dark overlay with cutout
          if (_hasPermission && !_isCheckingPermission)
            _buildDarkOverlay(),
          // UI Overlay
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            // Try to load a background image if available
            Image.asset(
              'assets/images/misc/background.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
            // Dark overlay for better contrast
            Container(
              color: Colors.black.withOpacity(0.7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    return Positioned.fill(
      child: MobileScanner(
        controller: _controller,
        onDetect: _handleQrCode,
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: ThemedLoader(useLightColor: true),
    );
  }

  Widget _buildPermissionDeniedView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 64.w,
              color: Colors.white.withOpacity(0.6),
            ),
            SizedBox(height: 24.h),
            Text(
              'Camera Permission Required',
              style: AppTypography.h4.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Please grant camera permission to scan QR codes',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton(
              onPressed: () async {
                await openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dashboardPink,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
              ),
              child: Text(
                'Open Settings',
                style: AppTypography.button.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay() {
    return SafeArea(
      child: Column(
        children: [
          SizedBox(height: 18.h),
          // Title
          Text(
            'SCAN QR CODE',
            style: AppTypography.h4.copyWith(
              fontSize: 20.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          // Scan area with corner brackets
          _buildScanArea(),
          const Spacer(),
          // Cancel button
          Padding(
            padding: EdgeInsets.only(bottom: 50.h),
            child: _buildCancelButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildScanArea() {
    return Container(
      width: 354.w,
      height: 217.h,
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(0),
      ),
      child: Stack(
        children: [
          // Corner brackets
          _buildCornerBrackets(),
          // Instruction text
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Show QR Code Here',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.645,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'It will scan automatically',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.645,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDarkOverlay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate scan area position
        final screenHeight = constraints.maxHeight;
        final titleHeight = 18.h + 20.sp + 18.h; // Title + spacing
        final cancelButtonHeight = 50.h + 50.h; // Button + padding
        final availableHeight = screenHeight - titleHeight - cancelButtonHeight;
        final scanAreaTop = titleHeight + (availableHeight - 217.h) / 2;
        final scanAreaLeft = 18.w;

        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: _OverlayPainter(
            scanAreaTop: scanAreaTop,
            scanAreaLeft: scanAreaLeft,
            scanAreaWidth: 354.w,
            scanAreaHeight: 217.h,
          ),
        );
      },
    );
  }

  Widget _buildCornerBrackets() {
    return Stack(
      children: [
        // Top-left corner - horizontal part
        Positioned(
          left: 13.w,
          top: 8.h,
          child: Container(
            width: 63.w,
            height: 18.h,
            color: Colors.white,
          ),
        ),
        // Top-left corner - vertical part
        Positioned(
          left: 13.w,
          top: 26.h,
          child: Container(
            width: 17.w,
            height: 57.h,
            color: Colors.white,
          ),
        ),
        // Top-right corner - horizontal part
        Positioned(
          right: 13.w,
          top: 8.h,
          child: Container(
            width: 63.w,
            height: 18.h,
            color: Colors.white,
          ),
        ),
        // Top-right corner - vertical part
        Positioned(
          right: 13.w,
          top: 26.h,
          child: Container(
            width: 17.w,
            height: 57.h,
            color: Colors.white,
          ),
        ),
        // Bottom-left corner - vertical part
        Positioned(
          left: 13.w,
          bottom: 26.h,
          child: Container(
            width: 17.w,
            height: 57.h,
            color: Colors.white,
          ),
        ),
        // Bottom-left corner - horizontal part
        Positioned(
          left: 13.w,
          bottom: 8.h,
          child: Container(
            width: 63.w,
            height: 18.h,
            color: Colors.white,
          ),
        ),
        // Bottom-right corner - vertical part
        Positioned(
          right: 13.w,
          bottom: 26.h,
          child: Container(
            width: 17.w,
            height: 57.h,
            color: Colors.white,
          ),
        ),
        // Bottom-right corner - horizontal part
        Positioned(
          right: 13.w,
          bottom: 8.h,
          child: Container(
            width: 63.w,
            height: 18.h,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      onTap: () => context.pop(),
      child: Container(
        width: 354.w,
        height: 50.h,
        margin: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.white,
            width: 1.5.w,
          ),
          borderRadius: BorderRadius.circular(6.r),
        ),
        alignment: Alignment.center,
        child: Text(
          'CANCEL',
          style: AppTypography.button.copyWith(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// Custom painter for dark overlay with cutout for scan area
class _OverlayPainter extends CustomPainter {
  _OverlayPainter({
    required this.scanAreaTop,
    required this.scanAreaLeft,
    required this.scanAreaWidth,
    required this.scanAreaHeight,
  });

  final double scanAreaTop;
  final double scanAreaLeft;
  final double scanAreaWidth;
  final double scanAreaHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Cutout for scan area
    final cutoutPath = Path()
      ..addRect(Rect.fromLTWH(
        scanAreaLeft,
        scanAreaTop,
        scanAreaWidth,
        scanAreaHeight,
      ));

    final combinedPath = Path.combine(
      PathOperation.difference,
      path,
      cutoutPath,
    );

    canvas.drawPath(combinedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

