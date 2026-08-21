import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import '../../../../utils/qr_scan_navigation.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class SocialQrCodeDialog extends StatefulWidget {
  const SocialQrCodeDialog({
    super.key,
    this.profileImagePath,
    this.userName,
    this.qrData,
    this.parentContext,
  });

  final String? profileImagePath;
  final String? userName;
  final String? qrData;
  final BuildContext? parentContext;

  static void show(
    BuildContext context, {
    String? profileImagePath,
    String? userName,
    String? qrData,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) => SocialQrCodeDialog(
        profileImagePath: profileImagePath,
        userName: userName,
        qrData: qrData,
        parentContext: context,
      ),
    );
  }

  @override
  State<SocialQrCodeDialog> createState() => _SocialQrCodeDialogState();
}

class _SocialQrCodeDialogState extends State<SocialQrCodeDialog> {
  @override
  void initState() {
    super.initState();

    // Trigger QR code load after first frame to ensure context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      profileProvider.loadQrCodeImage();
    });
  }

  Uint8List? decodeBase64Qr(String? base64String) {
    if (base64String == null || base64String.isEmpty) {
      return null;
    }

    try {
      return base64Decode(base64String);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final userProfile = profileProvider.userProfile;

    // Use API profile data when available, otherwise fallback to provider defaults
    final profileNameFromApi = userProfile != null
        ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
        : null;

    final resolvedUserName =
        widget.userName ?? profileNameFromApi ?? profileProvider.profileName;

    final providerProfileImagePath = profileProvider.profileImagePath;
    final resolvedProfileImagePath =
        widget.profileImagePath ?? providerProfileImagePath;

    final authUserId = userProfile?.userId;
    final profileShareLink = authUserId != null && authUserId > 0
        ? QrScanNavigation.profileShareLinkForUserId(authUserId)
        : null;
    final defaultQrData = widget.qrData ?? profileShareLink ?? '';

    // final qrBytes = _decodeBase64Qr(profileProvider.qrCodeImageBase64);
    final qrBytes = profileProvider.qrImageBytes;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: 355.w,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Stack(
          children: [
            // Close button
            Positioned(
              right: 20.w,
              top: 20.h,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, size: 18.w, color: Colors.white),
                ),
              ),
            ),
            // Content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 37.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 63.h),
                  // Profile picture (from profile provider or fallback asset)
                  Container(
                    width: 73.w,
                    height: 73.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 2.w,
                      ),
                    ),
                    child: ClipOval(
                      child: _buildProfileImage(resolvedProfileImagePath),
                    ),
                  ),
                  SizedBox(height: 17.h),
                  // User name (from API/profile provider)
                  Text(
                    resolvedUserName,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  // QR Code (loaded from backend as Base64 image)
                  Container(
                    width: 163.w,
                    height: 163.w,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: _buildQrImage(
                      isLoading: profileProvider.isLoadingQrCode,
                      qrBytes: qrBytes,
                      error: profileProvider.qrCodeError,
                    ),
                  ),
                  SizedBox(height: 37.h),
                  // Description text
                  Text(
                    'Your QR Code is private. If you share it with someone, they can scan it with their Moneychat Camera to add you as a contact',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.6),
                      height: 1.415,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 22.h),
                  // Action buttons row
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.link,
                          label: 'COPY LINK',
                          onTap: defaultQrData.isEmpty
                              ? null
                              : () => _copyLink(
                                  widget.parentContext ?? context,
                                  defaultQrData,
                                ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.share,
                          label: 'SHARE LINK',
                          onTap: defaultQrData.isEmpty
                              ? null
                              : () => _shareLink(
                                  widget.parentContext ?? context,
                                  defaultQrData,
                                ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 25.h),
                  // Scan Now button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      // Navigate to scan page using parent context or dialog context
                      final navContext = widget.parentContext ?? context;
                      if (navContext.mounted) {
                        navContext.push('/social/scan-qr');
                      }
                    },
                    child: Container(
                      width: 287.w,
                      height: 50.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.dashboardPink,
                            AppColors.dashboardOrange,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'SCAN NOW',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 50.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        color: Colors.grey[300],
        child: Icon(Icons.person, size: 40.w, color: Colors.grey[600]),
      );
    }

    // Support both network and asset profile images
    final bool isNetworkImage =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');

    if (isNetworkImage) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[300],
            child: Icon(Icons.person, size: 40.w, color: Colors.grey[600]),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: ThemedLoader(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              useLightColor: true,
              strokeWidth: 2,
            ),
          );
        },
      );
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: Icon(Icons.person, size: 40.w, color: Colors.grey[600]),
        );
      },
    );
  }

  Widget _buildQrImage({
    required bool isLoading,
    required Uint8List? qrBytes,
    required String? error,
  }) {
    if (isLoading) {
      return const Center(child: ThemedLoader(strokeWidth: 2));
    }

    if (error != null && error.isNotEmpty) {
      return Center(
        child: Icon(Icons.error_outline, color: Colors.red, size: 32.w),
      );
    }

    if (qrBytes == null) {
      return Center(
        child: Icon(Icons.qr_code_2, color: Colors.black54, size: 120.w),
      );
    }

    return Image.memory(
      qrBytes,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Icon(Icons.broken_image, color: Colors.red, size: 32.w),
        );
      },
    );
  }

  void _copyLink(BuildContext context, String link) {
    Clipboard.setData(ClipboardData(text: link));
    _showCopySuccessDialog(context);
  }

  void _showCopySuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Center(
          child: Container(
            width: 283.w,
            height: 66.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19.r),
            ),
            alignment: Alignment.center,
            child: Text(
              'Link Copied',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 22.sp,
                color: Colors.black.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    // Auto-dismiss after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
  }

  Future<void> _shareLink(BuildContext context, String link) async {
    try {
      await Share.share(link, subject: 'Share Profile Link');
    } catch (e) {
      if (context.mounted) {
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(
              'Failed to share link',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          ),
        );
      }
    }
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          height: 50.h,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.dashboardPink, width: 1.w),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24.w, color: AppColors.dashboardPink),
              SizedBox(width: 6.w),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ).createShader(bounds),
                child: Text(
                  label,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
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
