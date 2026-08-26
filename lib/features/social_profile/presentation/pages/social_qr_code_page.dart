import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/referral_program/widgets/invite_friends_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class SocialQrCodePage extends StatefulWidget {
  const SocialQrCodePage({super.key});

  @override
  State<SocialQrCodePage> createState() => _SocialQrCodePageState();
}

class _SocialQrCodePageState extends State<SocialQrCodePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );

      profileProvider.loadQrCodeImage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050018),
      body: SafeArea(
        child: Consumer<ProfileProvider>(
          builder: (context, profileProvider, _) {
            final user = profileProvider.userProfile;

            final firstName = user?.firstName ?? '';
            final lastName = user?.lastName ?? '';

            final fullName = '$firstName $lastName'.trim().isNotEmpty
                ? '$firstName $lastName'.trim()
                : profileProvider.profileName;

            final profileImage =
                user?.userImage ?? profileProvider.profileImagePath;

            final userId = user?.userId;

            final profileUrl = userId != null && userId > 0
                ? 'http://localhost:3000/profile/$userId'
                : '';

            return Stack(
              fit: StackFit.expand,
              children: [
                // ----------------------------------------------------------
                // BACKGROUND
                // ----------------------------------------------------------
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/social/qr_bg.png',
                    fit: BoxFit.cover,
                  ),
                ),

                // ----------------------------------------------------------
                // DARK OVERLAY
                // ----------------------------------------------------------
                Positioned.fill(
                  child: Container(color: Colors.black.withValues(alpha: 0.10)),
                ),

                // ----------------------------------------------------------
                // CONTENT
                // ----------------------------------------------------------
                Column(
                  children: [
                    SizedBox(height: 12.h),

                    // ------------------------------------------------------
                    // TOP BAR
                    // ------------------------------------------------------
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _TopIconButton(
                            icon: Icons.arrow_back,
                            onTap: () => Navigator.of(context).pop(),
                          ),

                          _TopIconButton(
                            icon: Icons.qr_code_scanner_rounded,
                            onTap: () {
                              context.push(AppRoutes.socialScanQrNew);
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 80.h),

                    // ------------------------------------------------------
                    // QR CARD
                    // ------------------------------------------------------
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 20.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ------------------------------------------------
                            // PROFILE IMAGE
                            // ------------------------------------------------
                            Transform.translate(
                              offset: Offset(0, -38.h),
                              child: Container(
                                width: 76.w,
                                height: 76.w,
                                padding: EdgeInsets.all(3.w),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF171717),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.20),
                                    width: 1.w,
                                  ),
                                ),
                                child: ClipOval(
                                  child: _buildProfileImage(profileImage),
                                ),
                              ),
                            ),

                            // ------------------------------------------------
                            // USER NAME
                            // ------------------------------------------------
                            Transform.translate(
                              offset: Offset(0, -20.h),
                              child: Text(
                                fullName.isEmpty ? 'User' : fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            SizedBox(height: 2.h),

                            // ------------------------------------------------
                            // QR CODE
                            // ------------------------------------------------
                            Container(
                              width: 235.w,
                              height: 235.w,
                              padding: EdgeInsets.all(0.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: _buildQrImage(
                                isLoading: profileProvider.isLoadingQrCode,
                                qrBytes: profileProvider.qrImageBytes,
                                error: profileProvider.qrCodeError,
                              ),
                            ),

                            SizedBox(height: 16.h),

                            // ------------------------------------------------
                            // ALLNEEDA LOGO
                            // ------------------------------------------------
                            Image.asset(
                              'assets/images/social/allneeda_logo.png',
                              width: 82.w,
                              height: 30.h,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 10),

                    // const Spacer(),

                    // ------------------------------------------------------
                    // BOTTOM ACTIONS
                    // ------------------------------------------------------
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: _QrActionButton(
                              icon: Icons.share_rounded,
                              label: 'Share link',
                              enabled: profileUrl.isNotEmpty,
                              onTap: profileUrl.isEmpty
                                  ? null
                                  : () => _shareProfile(
                                      context,
                                      profileUrl,
                                      fullName,
                                    ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _QrActionButton(
                              icon: Icons.link_rounded,
                              label: 'Copy link',
                              enabled: profileUrl.isNotEmpty,
                              onTap: profileUrl.isEmpty
                                  ? null
                                  : () => _copyProfileLink(context, profileUrl),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _shareProfile(
    BuildContext context,
    String profileUrl,
    String userName,
  ) async {
    if (profileUrl.trim().isEmpty) return;

    final name = userName.trim().isEmpty ? 'my' : userName.trim();

    final message = 'Check out $name\'s profile on Alneeda:\n$profileUrl';

    await InviteFriendsBottomSheet.show(
      context,
      shareText: message,
      title: 'Share Profile',
    );
  }

  Future<void> _copyProfileLink(BuildContext context, String link) async {
    if (link.trim().isEmpty) return;

    try {
      await Clipboard.setData(ClipboardData(text: link));

      if (!context.mounted) return;
    } catch (e) {
      if (!context.mounted) return;
    }
  }
  // ========================================================================
  // PROFILE IMAGE
  // ========================================================================

  Widget _buildProfileImage(String? imagePath) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return Container(
        color: const Color(0xFF222222),
        alignment: Alignment.center,
        child: Icon(Icons.person_rounded, size: 38.w, color: Colors.white54),
      );
    }

    final isNetworkImage =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');

    if (isNetworkImage) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            color: const Color(0xFF222222),
            alignment: Alignment.center,
            child: Icon(
              Icons.person_rounded,
              size: 38.w,
              color: Colors.white54,
            ),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }

          return Center(
            child: ThemedLoader(
              strokeWidth: 2,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
      );
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          color: const Color(0xFF222222),
          alignment: Alignment.center,
          child: Icon(Icons.person_rounded, size: 38.w, color: Colors.white54),
        );
      },
    );
  }

  // ========================================================================
  // QR IMAGE
  // ========================================================================

  Widget _buildQrImage({
    required bool isLoading,
    required dynamic qrBytes,
    required String? error,
  }) {
    if (isLoading) {
      return const Center(child: ThemedLoader(strokeWidth: 2));
    }

    if (error != null && error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red, size: 32.w),
            SizedBox(height: 8.h),
            Text(
              'Unable to load QR',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (qrBytes == null) {
      return Center(
        child: Icon(
          Icons.qr_code_2_rounded,
          color: Colors.black54,
          size: 130.w,
        ),
      );
    }

    return Image.memory(
      qrBytes,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) {
        return Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Colors.red,
            size: 32.w,
          ),
        );
      },
    );
  }
}

// ============================================================================
// TOP ICON BUTTON
// ============================================================================

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.w,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 20.w),
        ),
      ),
    );
  }
}

// ============================================================================
// QR ACTION BUTTON
// ============================================================================

class _QrActionButton extends StatelessWidget {
  const _QrActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(18.r),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled ? 1.0 : 0.45,
          child: Container(
            height: 70.h,
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1.w,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 23.w),
                SizedBox(height: 5.h),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
