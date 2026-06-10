import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/services/restream_oauth_service.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Bottom sheet for configuring Restream via OAuth
/// Allows users to authenticate with Restream.io for broadcasting to social media
class RestreamSettingsBottomSheet extends StatefulWidget {
  const RestreamSettingsBottomSheet({
    super.key,
    this.initialRtmpUrl,
    this.initialStreamKey,
    this.isEnabled = false,
  });

  final String? initialRtmpUrl;
  final String? initialStreamKey;
  final bool isEnabled;

  @override
  State<RestreamSettingsBottomSheet> createState() =>
      _RestreamSettingsBottomSheetState();

  /// Shows the Restream settings bottom sheet
  static Future<RestreamSettings?> show(
    BuildContext context, {
    String? initialRtmpUrl,
    String? initialStreamKey,
    bool isEnabled = false,
  }) {
    return showModalBottomSheet<RestreamSettings>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RestreamSettingsBottomSheet(
        initialRtmpUrl: initialRtmpUrl,
        initialStreamKey: initialStreamKey,
        isEnabled: isEnabled,
      ),
    );
  }
}

class _RestreamSettingsBottomSheetState
    extends State<RestreamSettingsBottomSheet> {
  late bool _isEnabled;
  bool _isAuthenticating = false;
  bool _isAuthenticated = false;
  String? _streamKey;
  String? _userEmail;

  final RestreamOAuthService _oauthService = RestreamOAuthService.instance;

  // Restream default RTMP URL
  static const String restreamRtmpUrl = 'rtmp://live.restream.io/live';

  @override
  void initState() {
    super.initState();
    _isEnabled = widget.isEnabled;
    _isAuthenticated = _oauthService.isAuthenticated;

    // If already authenticated, load stream key
    if (_isAuthenticated) {
      _loadUserInfo();
    }
  }

  Future<void> _loadUserInfo() async {
    final profile = await _oauthService.getUserProfile();
    final streamKey = await _oauthService.getStreamKey();

    if (mounted) {
      setState(() {
        _userEmail = profile?['email'] as String?;
        _streamKey = streamKey;
      });
    }
  }

  Future<void> _authenticate() async {
    setState(() {
      _isAuthenticating = true;
    });

    try {
      final success = await _oauthService.authenticate();

      if (success) {
        // Get stream key after authentication
        final streamKey = await _oauthService.getStreamKey();
        final profile = await _oauthService.getUserProfile();

        if (mounted) {
          setState(() {
            _isAuthenticated = true;
            _streamKey = streamKey;
            _userEmail = profile?['email'] as String?;
            _isEnabled = true; // Auto-enable after successful auth
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Successfully connected to Restream!',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to authenticate with Restream',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Authentication error: $e',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }
  }

  void _disconnect() {
    _oauthService.logout();
    setState(() {
      _isAuthenticated = false;
      _streamKey = null;
      _userEmail = null;
      _isEnabled = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Disconnected from Restream',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _saveSettings() {
    if (_isEnabled && !_isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please connect to Restream first',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      RestreamSettings(
        rtmpUrl: restreamRtmpUrl,
        streamKey: _streamKey ?? '',
        isEnabled: _isEnabled && _isAuthenticated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                children: [
                  Icon(
                    Icons.share,
                    color: Colors.white,
                    size: 24.w,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Broadcast to Social Media',
                    style: GoogleFonts.poppins(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ],
              ),
            ),

            Divider(
              color: Colors.white.withOpacity(0.1),
              thickness: 1,
              height: 1,
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Enable/Disable toggle
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Enable Social Broadcasting',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Stream to YouTube, Facebook, LinkedIn via Restream',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isEnabled && _isAuthenticated,
                          onChanged: _isAuthenticated
                              ? (value) {
                                  setState(() {
                                    _isEnabled = value;
                                  });
                                }
                              : null,
                          activeColor: Colors.blue,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Info box
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: Colors.blue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue,
                          size: 20.w,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Connect your Restream account to broadcast to multiple social media platforms simultaneously',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withOpacity(0.8),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Authentication status or button
                  if (!_isAuthenticated) ...[
                    // Connect button
                    ElevatedButton(
                      onPressed: _isAuthenticating ? null : _authenticate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: _isAuthenticating
                          ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: const ThemedLoader(
                                useLightColor: true,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.login, size: 20.w),
                                SizedBox(width: 8.w),
                                Text(
                                  'Connect with Restream',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ] else ...[
                    // Connected status
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 24.w,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Connected to Restream',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          if (_userEmail != null) ...[
                            SizedBox(height: 8.h),
                            Text(
                              _userEmail!,
                              style: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                          SizedBox(height: 12.h),
                          TextButton.icon(
                            onPressed: _disconnect,
                            icon: Icon(
                              Icons.logout,
                              color: Colors.red,
                              size: 18.w,
                            ),
                            label: Text(
                              'Disconnect',
                              style: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.red,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 24.h),

                  // Save button
                  ElevatedButton(
                    onPressed: _saveSettings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Save Settings',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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

/// Data class for Restream settings
class RestreamSettings {
  final String rtmpUrl;
  final String streamKey;
  final bool isEnabled;

  const RestreamSettings({
    required this.rtmpUrl,
    required this.streamKey,
    required this.isEnabled,
  });

  @override
  String toString() {
    return 'RestreamSettings(rtmpUrl: $rtmpUrl, streamKey: [HIDDEN], isEnabled: $isEnabled)';
  }
}
