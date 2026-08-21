import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/user_profile/data/datasources/user_profile_remote_data_source.dart';

class SocialScanQrPageNew extends StatefulWidget {
  const SocialScanQrPageNew({super.key});

  @override
  State<SocialScanQrPageNew> createState() => _SocialScanQrPageNewState();
}

class _SocialScanQrPageNewState extends State<SocialScanQrPageNew> {
  late final MobileScannerController _scannerController;

  final UserProfileRemoteDataSource _remoteDataSource =
      sl<UserProfileRemoteDataSource>();

  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();

    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      detectionTimeoutMs: 800,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    String? scannedCode;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();

      if (value != null && value.isNotEmpty) {
        scannedCode = value;
        break;
      }
    }

    if (scannedCode == null || scannedCode.isEmpty) {
      return;
    }

    if (!_isValidAllneedaQr(scannedCode)) {
      await _showError('Invalid Alneeda QR code');
      return;
    }

    _isProcessing = true;

    await _scannerController.stop();

    if (mounted) {
      setState(() {});
    }

    try {
      final response = await _remoteDataSource.scanUserQrCode(scannedCode);

      if (!mounted) return;

      final success = response['success'] == true;

      if (!success) {
        final message = response['message']?.toString().trim();

        throw Exception(
          message != null && message.isNotEmpty
              ? message
              : 'Unable to retrieve profile',
        );
      }

      final rawData = response['data'];

      if (rawData is! Map) {
        throw Exception('Invalid profile response');
      }

      final profile = Map<String, dynamic>.from(rawData);

      final userId = _resolveUserId(profile);

      if (userId.isEmpty) {
        throw Exception('Profile ID is missing');
      }

      final firstName = _stringValue(profile['firstName']);

      final lastName = _stringValue(profile['lastName']);

      final userName = '$firstName $lastName'.trim();

      final userAvatar = _stringValue(
        profile['user_image'] ??
            profile['userImage'] ??
            profile['profileImage'] ??
            profile['profile_image'],
      );

      final userBio = _stringValue(profile['Bio'] ?? profile['bio']);

      final userPersona = _stringValue(
        profile['personType'] ?? profile['persona'],
      );

      final isInfluencer =
          profile['CreatorType'] != null ||
          profile['creatorType'] != null ||
          profile['influencer'] == true;

      final isFollowed =
          profile['isFollowedByMe'] == true || profile['isFollowed'] == true;

      await _openProfile(
        userId: userId,
        userName: userName,
        userAvatar: userAvatar,
        userBio: userBio,
        userPersona: userPersona,
        isInfluencer: isInfluencer,
        isFollowed: isFollowed,
      );
    } catch (e) {
      if (!mounted) return;

      final message = _cleanErrorMessage(e);

      setState(() {
        _isProcessing = false;
      });

      await _showError(message, restartScanner: true);
    }
  }

  String _resolveUserId(Map<String, dynamic> profile) {
    final candidates = [
      profile['user_id'],
      profile['userId'],
      profile['id'],
      profile['_id'],
    ];

    for (final value in candidates) {
      if (value == null) continue;

      final result = value.toString().trim();

      if (result.isNotEmpty) {
        return result;
      }
    }

    return '';
  }

  String _stringValue(dynamic value) {
    if (value == null) return '';

    return value.toString().trim();
  }

  bool _isValidAllneedaQr(String code) {
    final normalized = code.trim().toLowerCase();

    // Deep link:
    // allneeda://profile/53
    if (normalized.startsWith('allneeda://profile/')) {
      return true;
    }

    // HTTP profile link:
    // http://localhost:3000/profile/53
    // https://your-domain/profile/53
    try {
      final uri = Uri.tryParse(code);

      if (uri != null) {
        final path = uri.path.toLowerCase();

        if (path.startsWith('/profile/')) {
          return true;
        }
      }
    } catch (_) {
      // Ignore invalid URI.
    }

    return false;
  }

  Future<void> _openProfile({
    required String userId,
    required String userName,
    required String userAvatar,
    required String userBio,
    required String userPersona,
    required bool isInfluencer,
    required bool isFollowed,
  }) async {
    if (!mounted) return;

    final extra = <String, dynamic>{
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'userBio': userBio.isEmpty ? null : userBio,
      'userPersona': userPersona.isEmpty ? null : userPersona,
      'isInfluencer': isInfluencer,
      'isFollowed': isFollowed,
      'isOwnProfile': false,
    };

    context.pushReplacement(AppRoutes.socialUserProfile, extra: extra);
  }

  String _cleanErrorMessage(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();

    if (message.isEmpty) {
      return 'Unable to scan QR code';
    }

    return message;
  }

  Future<void> _showError(String message, {bool restartScanner = false}) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          title: Text(
            'QR Code',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14.sp,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (restartScanner && mounted) {
      _isProcessing = false;

      setState(() {});

      await _scannerController.start();
    }
  }

  void _toggleFlash() {
    _scannerController.toggleTorch();
  }

  void _switchCamera() {
    _scannerController.switchCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Camera
            MobileScanner(
              controller: _scannerController,
              fit: BoxFit.cover,
              onDetect: _onDetect,
            ),

            // Dark overlay
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _QrScannerOverlayPainter()),
              ),
            ),

            // Top bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                child: Row(
                  children: [
                    _CircleButton(
                      icon: Icons.arrow_back,
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        }
                      },
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Text(
                        'Scan QR Code',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _CircleButton(
                      icon: Icons.flash_on_outlined,
                      onTap: _toggleFlash,
                    ),
                  ],
                ),
              ),
            ),

            // Scanner frame
            Center(
              child: SizedBox(
                width: 270.w,
                height: 270.w,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: _QrFramePainter()),
                    ),

                    if (_isProcessing)
                      const Center(child: ThemedLoader(strokeWidth: 3)),
                  ],
                ),
              ),
            ),

            // Instruction
            Positioned(
              left: 32.w,
              right: 32.w,
              bottom: 150.h,
              child: Column(
                children: [
                  Text(
                    _isProcessing
                        ? 'Retrieving profile...'
                        : 'Scan an Alneeda QR code',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    _isProcessing
                        ? 'Please wait'
                        : 'Place the QR code inside the frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // Camera switch
            Positioned(
              bottom: 45.h,
              left: 0,
              right: 0,
              child: Center(
                child: _CircleButton(
                  icon: Icons.cameraswitch_outlined,
                  size: 58.w,
                  onTap: _switchCamera,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white, size: size * 0.48),
        ),
      ),
    );
  }
}

class _QrFramePainter extends CustomPainter {
  const _QrFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.0;
    const cornerLength = 34.0;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final left = 2.0;
    final top = 2.0;
    final right = size.width - 2.0;
    final bottom = size.height - 2.0;

    // Top-left
    canvas.drawLine(Offset(left, top + cornerLength), Offset(left, top), paint);

    canvas.drawLine(Offset(left, top), Offset(left + cornerLength, top), paint);

    // Top-right
    canvas.drawLine(
      Offset(right - cornerLength, top),
      Offset(right, top),
      paint,
    );

    canvas.drawLine(
      Offset(right, top),
      Offset(right, top + cornerLength),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(left, bottom - cornerLength),
      Offset(left, bottom),
      paint,
    );

    canvas.drawLine(
      Offset(left, bottom),
      Offset(left + cornerLength, bottom),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(right - cornerLength, bottom),
      Offset(right, bottom),
      paint,
    );

    canvas.drawLine(
      Offset(right, bottom - cornerLength),
      Offset(right, bottom),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _QrScannerOverlayPainter extends CustomPainter {
  const _QrScannerOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.52);

    final fullRect = Offset.zero & size;

    final scanSize = size.width < size.height
        ? size.width * 0.72
        : size.height * 0.45;

    final left = (size.width - scanSize) / 2;

    final top = (size.height - scanSize) / 2;

    final scanRect = Rect.fromLTWH(left, top, scanSize, scanSize);

    final path = Path()
      ..addRect(fullRect)
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(18)));

    canvas.drawPath(path, overlayPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
