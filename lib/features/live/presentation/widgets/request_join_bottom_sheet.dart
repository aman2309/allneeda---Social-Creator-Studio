import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';

/// Bottom sheet offering a viewer the option to request a guest seat on a
/// live. Shown from [LiveViewerWidget]'s `_showRequestJoinSheet`.
class RequestJoinBottomSheet extends StatelessWidget {
  final String? hostAvatar;
  final String? userAvatar;
  final String liveId;
  final VoidCallback onTapRequest;

  const RequestJoinBottomSheet({
    super.key,
    this.hostAvatar,
    this.userAvatar,
    required this.liveId,
    required this.onTapRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 30.h),
            SizedBox(
              height: 60.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 50.w,
                    child: _buildAvatar(userAvatar),
                  ),
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 10.w,
                    child: _buildAvatar(hostAvatar),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'Request to join as a guest',
              style: AppTypography.h4.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Grab the chance to be the next guest!',
              style: AppTypography.bodyMedium.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            Consumer<SocialMediaLiveProvider>(
              builder: (context, provider, child) {
                final isLoading = provider.isRequestingToJoin;
                final isRequested = provider.hasRequested(liveId);
                return GestureDetector(
                  onTap: (isLoading || isRequested) ? null : onTapRequest,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25.r),
                      gradient: (isLoading || isRequested)
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF27A7FF), Color(0xFFFF2F7B)],
                            ),
                      color: (isLoading || isRequested)
                          ? Colors.grey.withOpacity(0.3)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? SizedBox(
                            height: 20.h,
                            width: 20.h,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isRequested ? 'Requested' : 'Request',
                            style: AppTypography.h6.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                );
              },
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String? url) {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: url != null && url.isNotEmpty
          ? ClipOval(child: Image.network(url, fit: BoxFit.cover))
          : const CircleAvatar(
              backgroundColor: Color(0xFF2A2A2A),
              child: Icon(Icons.person, color: Colors.white70),
            ),
    );
  }
}
