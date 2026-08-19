import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_viewer.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';

/// Bottom sheet listing a live's viewers with a moderator "Remove" action.
/// Shown from [LiveViewerWidget]'s `_showModeratorViewers`, which is
/// responsible for kicking off `provider.getLiveAudience` before showing
/// this sheet.
class ModeratorViewersBottomSheet extends StatelessWidget {
  final String liveId;

  const ModeratorViewersBottomSheet({super.key, required this.liveId});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .72,
        child: Column(
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 58.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Text(
                'Viewers',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: Consumer<SocialMediaLiveProvider>(
                builder: (_, liveProvider, __) {
                  if (liveProvider.isViewerLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final viewers = liveProvider.viewers;
                  if (viewers.isEmpty) {
                    return const Center(
                      child: Text(
                        'No viewers found',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: EdgeInsets.all(20.w),
                    itemCount: viewers.length,
                    separatorBuilder: (_, __) => SizedBox(height: 14.h),
                    itemBuilder: (_, index) => _ViewerTile(
                      viewer: viewers[index],
                      provider: liveProvider,
                      liveId: liveId,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewerTile extends StatelessWidget {
  final LiveViewer viewer;
  final SocialMediaLiveProvider provider;
  final String liveId;

  const _ViewerTile({
    required this.viewer,
    required this.provider,
    required this.liveId,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20.r,
          child: Text(
            viewer.user.firstName.isEmpty ? '?' : viewer.user.firstName[0],
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            viewer.user.fullName,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: provider.isRemovingViewer
              ? null
              : () async {
                  await provider.removeLiveAudience(
                    liveId: liveId,
                    userId: viewer.userId,
                  );
                },
          child: const Text(
            'Remove',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    );
  }
}
