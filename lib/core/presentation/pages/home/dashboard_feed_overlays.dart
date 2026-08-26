part of 'dashboard_page.dart';

/// Large heart overlay for double-tap like: fades in 200ms, fades out 400ms
class _DoubleTapHeartOverlay extends StatefulWidget {
  const _DoubleTapHeartOverlay({required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<_DoubleTapHeartOverlay> createState() => _DoubleTapHeartOverlayState();
}

class _DoubleTapHeartOverlayState extends State<_DoubleTapHeartOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 2,
      ),
    ]).animate(_controller);
    _controller.forward().then((_) {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return IgnorePointer(
          child: Center(
            child: Opacity(
              opacity: _opacity.value,
              child: Icon(
                Icons.favorite,
                color: const Color(0xFFFF4081),
                size: 120.w,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ignore: unused_element
class _HighlightBadge extends StatelessWidget {
  const _HighlightBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(color: Colors.transparent),
              child: Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.dashboardHighlightYellow,
                size: 18.w,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dashboardHighlightYellow,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Location chip shown on top left of reel when post has location.
/// Tapping opens Google Maps app.
class _LocationChip extends StatelessWidget {
  const _LocationChip({
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String label;
  final double lat;
  final double lng;

  Future<void> _openInGoogleMaps(BuildContext context) async {
    final hasLocation = await PermissionHelper.instance.checkLocationForFeature(
      context,
      featureName: 'opening post location',
    );
    if (!hasLocation) return;

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: PermissionHelper.instance.isLocationPermissionAllowed(),
      builder: (context, snapshot) {
        if (snapshot.data != true) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () => _openInGoogleMaps(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    LocationAddressFormatter.formatForDisplay(label),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
