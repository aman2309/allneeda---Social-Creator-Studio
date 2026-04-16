import 'package:deepar_flutter_plus/deepar_flutter_plus.dart';
import 'package:flutter/material.dart';

import 'loaders/themed_loader.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/services/deepar_service.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:permission_handler/permission_handler.dart';

/// Reusable widget that displays DeepAR camera preview
/// Handles initialization lifecycle and error states
class DeepARCameraWidget extends StatefulWidget {
  const DeepARCameraWidget({
    super.key,
    this.onInitialized,
    this.onError,
    this.initialEffect,
  });

  /// Callback when DeepAR camera is initialized and ready
  final VoidCallback? onInitialized;

  /// Callback when an error occurs
  final Function(String)? onError;

  /// Initial effect to load (optional)
  final String? initialEffect;

  @override
  State<DeepARCameraWidget> createState() => _DeepARCameraWidgetState();
}

class _DeepARCameraWidgetState extends State<DeepARCameraWidget> {
  final DeepARService _deepARService = DeepARService.instance;
  bool _isInitializing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  /// Initialize DeepAR camera and load initial effect if provided
  Future<void> _initializeCamera() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      // Check camera permission first (no request - use PermissionHelper)
      if (!mounted) return;
      final hasCam = await PermissionHelper.instance.checkForFeature(
        context,
        permission: Permission.camera,
        featureName: 'AR effects',
      );
      if (!hasCam) {
        setState(() {
          _errorMessage = 'Camera permission required';
          _isInitializing = false;
        });
        widget.onError?.call('Camera permission required');
        return;
      }

      // Initialize DeepAR service
      final success = await _deepARService.initialize();

      if (!success) {
        setState(() {
          _errorMessage = 'Failed to initialize DeepAR camera';
          _isInitializing = false;
        });
        widget.onError?.call('Failed to initialize DeepAR camera');
        return;
      }

      // Load initial effect if provided
      if (widget.initialEffect != null && widget.initialEffect!.isNotEmpty) {
        await _deepARService.loadEffect(widget.initialEffect!);
      }

      setState(() {
        _isInitializing = false;
      });

      // Notify parent that camera is ready
      widget.onInitialized?.call();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error initializing camera: $e';
        _isInitializing = false;
      });
      widget.onError?.call('Error initializing camera: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading state
    if (_isInitializing) {
      return _buildLoadingView();
    }

    // Show error state
    if (_errorMessage != null) {
      return _buildErrorView(_errorMessage!);
    }

    // Show DeepAR camera if initialized
    if (_deepARService.isInitialized && _deepARService.controller != null) {
      return DeepArPreviewPlus(
        _deepARService.controller!,
        onViewCreated: () {
          debugPrint('DeepAR camera preview created');
        },
      );
    }

    // Fallback loading view
    return _buildLoadingView();
  }

  /// Build loading view with spinner
  Widget _buildLoadingView() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 50.w,
              height: 50.h,
              child: const ThemedLoader(
                useLightColor: true,
                strokeWidth: 3,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'Initializing AR Camera...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build error view with message
  Widget _buildErrorView(String error) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 60.w,
              ),
              SizedBox(height: 20.h),
              Text(
                'Camera Error',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 30.h),
              ElevatedButton(
                onPressed: _initializeCamera,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2A2A2A),
                  padding:
                      EdgeInsets.symmetric(horizontal: 30.w, vertical: 12.h),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Note: Don't dispose service here as it's a singleton
    // The service will be disposed when the AR page is closed
    super.dispose();
  }
}
