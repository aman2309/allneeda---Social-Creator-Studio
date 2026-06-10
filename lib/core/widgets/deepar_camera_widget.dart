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

  final VoidCallback? onInitialized;
  final Function(String)? onError;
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

  @override
  void didUpdateWidget(DeepARCameraWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newEffect = widget.initialEffect;
    final oldEffect = oldWidget.initialEffect;
    if (newEffect != null &&
        newEffect.isNotEmpty &&
        newEffect != oldEffect &&
        _deepARService.isInitialized &&
        !_deepARService.isDisposing) {
      _applyEffect(newEffect);
    }
  }

  Future<void> _applyEffect(String effectId) async {
    try {
      await _deepARService.loadEffect(effectId);
    } catch (e) {
      widget.onError?.call('Failed to load AR effect: $e');
    }
  }

  Future<void> _initializeCamera() async {
    if (!mounted || _isInitializing || _deepARService.isDisposing) return;

    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      final hasCam = await PermissionHelper.instance.checkForFeature(
        context,
        permission: Permission.camera,
        featureName: 'AR effects',
      );
      if (!hasCam) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Camera permission required';
          _isInitializing = false;
        });
        widget.onError?.call('Camera permission required');
        return;
      }

      if (_deepARService.isDisposing) {
        await Future.delayed(const Duration(milliseconds: 550));
      }

      if (_deepARService.isInitialized) {
        if (widget.initialEffect != null && widget.initialEffect!.isNotEmpty) {
          await _applyEffect(widget.initialEffect!);
        }
        if (!mounted) return;
        setState(() => _isInitializing = false);
        if (_deepARService.isPreviewReady) {
          _onPreviewViewCreated();
        }
        return;
      }

      final success = await _deepARService.initialize();
      if (!mounted) return;

      if (!success) {
        setState(() {
          _errorMessage = 'Failed to initialize DeepAR camera';
          _isInitializing = false;
        });
        widget.onError?.call('Failed to initialize DeepAR camera');
        return;
      }

      if (widget.initialEffect != null && widget.initialEffect!.isNotEmpty) {
        await _applyEffect(widget.initialEffect!);
      }

      if (!mounted) return;
      setState(() => _isInitializing = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error initializing camera: $e';
        _isInitializing = false;
      });
      widget.onError?.call('Error initializing camera: $e');
    }
  }

  void _onPreviewViewCreated() {
    if (_deepARService.isDisposing) return;
    _deepARService.markPreviewReady();
    widget.onInitialized?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing || _deepARService.isDisposing) {
      return _buildLoadingView();
    }

    if (_errorMessage != null) {
      return _buildErrorView(_errorMessage!);
    }

    if (_deepARService.isInitialized && _deepARService.controller != null) {
      return DeepArPreviewPlus(
        _deepARService.controller!,
        onViewCreated: _onPreviewViewCreated,
      );
    }

    return _buildLoadingView();
  }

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
    super.dispose();
  }
}
