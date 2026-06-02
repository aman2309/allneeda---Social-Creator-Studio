import 'dart:io';

import 'package:ant_media_flutter/ant_media_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/services/ant_media_service.dart';
import 'package:mr_amani_customer_app/core/widgets/ant_media_preview.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Video or audio content for Ant Media playback. Used inside LiveViewerWidget
/// when useAntMediaStream is true. When [isAudioOnly], shows avatar overlay (same as Agora audio).
class AntMediaVideoContent extends StatefulWidget {
  const AntMediaVideoContent({
    super.key,
    required this.streamId,
    this.isAudioOnly = false,
    this.hostAvatarUrl,
    this.liveThumbnailUrl,
  });

  final String streamId;
  final bool isAudioOnly;
  final String? hostAvatarUrl;
  final String? liveThumbnailUrl;

  @override
  State<AntMediaVideoContent> createState() => _AntMediaVideoContentState();
}

class _AntMediaVideoContentState extends State<AntMediaVideoContent> {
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
    if (_hasError) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.white54, size: 64.w),
              SizedBox(height: 16.h),
              Text(
                _errorMessage ?? 'Stream unavailable',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16.sp),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              TextButton(
                onPressed: _startPlaying,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isConnecting) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ThemedLoader(useLightColor: true),
              SizedBox(height: 16.h),
              Text(
                widget.isAudioOnly ? 'Joining audio live...' : 'Joining live stream...',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 18.sp),
              ),
            ],
          ),
        ),
      );
    }

    if (_remoteStream != null) {
      final videoView = AntMediaPreview(mediaStream: _remoteStream);
      if (widget.isAudioOnly) {
        return Stack(
          fit: StackFit.expand,
          children: [
            videoView,
            _buildAudioOnlyOverlay(),
          ],
        );
      }
      return videoView;
    }

    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.live_tv, color: Colors.white54, size: 64.w),
            SizedBox(height: 16.h),
            Text(
              'Connection lost',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 18.sp),
            ),
            SizedBox(height: 4.h),
            Text(
              'Tap Retry to rejoin',
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 14.sp),
            ),
            SizedBox(height: 24.h),
            TextButton(
              onPressed: _startPlaying,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioOnlyOverlay() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 200.w,
              height: 200.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFF467E),
                  width: 3.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF467E).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipOval(
                child: _buildAvatarImage(),
              ),
            ),
            Positioned(
              bottom: 8.h,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mic, color: Colors.white, size: 14.w),
                    SizedBox(width: 4.w),
                    Text(
                      'LIVE',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarImage() {
    final url = widget.liveThumbnailUrl ?? widget.hostAvatarUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: 200.w,
        height: 200.w,
        errorBuilder: (_, __, ___) => _buildAvatarPlaceholder(),
      );
    }
    return _buildAvatarPlaceholder();
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Icon(
        Icons.person,
        color: Colors.white.withOpacity(0.7),
        size: 80.w,
      ),
    );
  }
}
