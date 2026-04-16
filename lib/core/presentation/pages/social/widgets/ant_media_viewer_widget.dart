import 'dart:io';

import 'package:ant_media_flutter/ant_media_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/services/ant_media_service.dart';
import 'package:mr_amani_customer_app/core/widgets/ant_media_preview.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Viewer widget for watching Ant Media live streams
class AntMediaViewerWidget extends StatefulWidget {
  const AntMediaViewerWidget({
    super.key,
    required this.streamId,
    required this.streamTitle,
    required this.hostName,
    this.onClose,
  });

  final String streamId;
  final String streamTitle;
  final String hostName;
  final VoidCallback? onClose;

  @override
  State<AntMediaViewerWidget> createState() => _AntMediaViewerWidgetState();
}

class _AntMediaViewerWidgetState extends State<AntMediaViewerWidget> {
  final AntMediaService _antMediaService = AntMediaService.instance;

  dynamic _remoteStream;
  bool _isConnecting = true;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startPlaying();
  }

  Future<void> _startPlaying() async {
    setState(() {
      _isConnecting = true;
      _hasError = false;
      _errorMessage = null;
    });

    if (Platform.isAndroid) {
      AntMediaFlutter.startForegroundService();
    }
    // Permissions requested centrally in permissions flow; AntMediaService.initialize() will request if needed

    _antMediaService.play(
      streamId: widget.streamId,
      onAddRemoteStream: (stream) {
        if (mounted) {
          setState(() {
            _remoteStream = stream;
            _isConnecting = false;
          });
        }
      },
      onStateChange: (state) {
        if (!mounted) return;
        switch (state) {
          case HelperState.CallStateNew:
            setState(() => _isConnecting = false);
            break;
          case HelperState.CallStateBye:
            setState(() {
              _remoteStream = null;
              _isConnecting = false;
            });
            break;
          case HelperState.ConnectionError:
            setState(() {
              _hasError = true;
              _errorMessage = 'Connection error';
              _isConnecting = false;
            });
            break;
          case HelperState.ConnectionClosed:
            setState(() {
              _remoteStream = null;
              _isConnecting = false;
            });
            break;
          default:
            break;
        }
      },
      onRemoveRemoteStream: (stream) {
        if (mounted) {
          setState(() => _remoteStream = null);
        }
      },
    );
  }

  @override
  void dispose() {
    _antMediaService.stopPlaying();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Video content
          Positioned.fill(child: _buildVideoContent()),

          // Top overlay with close and host info
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16.h,
                left: 16.w,
                right: 16.w,
                bottom: 12.h,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.70),
                    Colors.black.withOpacity(0.0),
                  ],
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onClose ?? () => Navigator.of(context).pop(),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 24.w),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.hostName,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.streamTitle.isNotEmpty)
                          Text(
                            widget.streamTitle,
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 14.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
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

  Widget _buildVideoContent() {
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.white54, size: 64.w),
            SizedBox(height: 16.h),
            Text(
              _errorMessage ?? 'Stream unavailable',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            TextButton(onPressed: _startPlaying, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_isConnecting) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ThemedLoader(useLightColor: true),
            SizedBox(height: 16.h),
            Text(
              'Connecting to stream...',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      );
    }

    if (_remoteStream != null) {
      return AntMediaPreview(mediaStream: _remoteStream);
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.live_tv, color: Colors.white54, size: 64.w),
          SizedBox(height: 16.h),
          Text(
            'Stream has ended',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 18.sp),
          ),
        ],
      ),
    );
  }
}
