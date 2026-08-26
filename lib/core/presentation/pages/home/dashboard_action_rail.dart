part of 'dashboard_page.dart';

/// Small "swipe for more" hint shown on the first reel card only, and used
/// as a coach-mark target for the first-run home tour: a solid white circle
/// followed by three down chevrons inside a soft fading capsule.
class _ScrollHintIndicator extends StatelessWidget {
  const _ScrollHintIndicator();

  @override
  Widget build(BuildContext context) {
    Widget chevron() =>
        Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 22.sp);

    return Container(
      width: 64.w,
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32.r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: .28),
            Colors.white.withValues(alpha: .0),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(height: 12.h),
          chevron(),
          SizedBox(height: 6.h),
          chevron(),
          SizedBox(height: 6.h),
          chevron(),
        ],
      ),
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.data,
    required this.numberFormat,
    this.onRemakeTap,
    this.onSaveTap,
    this.onLikeTap,
    this.onShareTap,
    this.onRemixTap,
    this.onCommentTap,
    this.onMoreTap,
    this.onMusicTap,
    this.musicRotation,
    this.isLiked = false,
    this.currentLikes,
    this.currentComments,
    this.currentShares,
    this.currentSaves,
    this.currentRemix,
    this.isSaved = false,
    this.isReposted = false, // ✅ ADD THIS
  });

  final DashboardFeedItemData data;
  final NumberFormat numberFormat;
  final VoidCallback? onRemakeTap;
  final VoidCallback? onSaveTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onRemixTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onMoreTap;
  final VoidCallback? onMusicTap;
  final Animation<double>? musicRotation;
  final bool isLiked;
  final int? currentLikes;
  final int? currentComments;
  final int? currentShares;
  final int? currentSaves;
  final int? currentRemix;
  final bool isSaved;
  final bool isReposted;

  static const double _iconSize = 30.0;
  static const double _spacing = 7.0;

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final bool isOwnPost =
        currentUserId != null &&
        data.creatorId != null &&
        data.creatorId == currentUserId;
    final bool hasMusic =
        (data.trackId != null && data.trackId!.isNotEmpty) ||
        data.songLabelKey.trim().isNotEmpty;

    // Match the reference rail while retaining every existing action.
    final List<Widget> items = [
      _SideActionButton(
        iconAsset: 'assets/icons/social/home_feed/ic_heart.webp',
        filledIconPath: 'assets/icons/social/home_feed/ic_heart_fill.webp',
        label: numberFormat.format(currentLikes ?? data.likes),
        onTap: onLikeTap ?? () {},
        isLiked: isLiked,
        iconSize: _iconSize.w,
        likedIconSize: _iconSize.w,
      ),
      if (data.allowComments)
        _ActionMetric(
          iconAsset: 'assets/icons/social/home_feed/ic_comment.webp',
          value: numberFormat.format(currentComments ?? data.comments),
          onTap: onCommentTap,
          iconSize: _iconSize.w,
        ),
      _ActionMetric(
        iconAsset: 'assets/icons/social/home_feed/ic_remake.webp',
        value: 'Remake',
        onTap: onRemakeTap,
        iconSize: _iconSize.w,
      ),
      _ActionMetric(
        iconAsset: 'assets/icons/social/home_feed/ic_share.webp',
        value: numberFormat.format(currentShares ?? data.shares),
        onTap: onShareTap,
        iconSize: _iconSize.w,
      ),
      _SaveActionMetric(
        value: numberFormat.format(currentSaves ?? data.saves),
        isSaved: isSaved,
        onTap: onSaveTap,
        iconSize: _iconSize.w,
      ),
    ];

    // More (3 dots)
    items.add(
      _ActionMetric(
        iconAsset: 'assets/icons/social/home_feed/ic_threedot.webp',
        value: '',
        isIconOnly: true,
        iconSize: _iconSize.w,
        onTap: onMoreTap,
      ),
    );

    // Rotating music disc at bottom (below 3 dots) when has track
    if (hasMusic && onMusicTap != null && musicRotation != null) {
      items.add(
        GestureDetector(
          onTap: onMusicTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.all(2.w),
            child: SizedBox(
              width: _iconSize.w,
              height: _iconSize.w,
              child: RotationTransition(
                turns: musicRotation!,
                child: Image.asset(
                  'assets/icons/social/music_disc.webp',
                  width: _iconSize.w,
                  height: _iconSize.w,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Repost sits below comments, matching the supplied feed design.
    if (!isOwnPost) {
      items.insert(
        data.allowComments ? 2 : 1,
        GestureDetector(
          onTap: onRemixTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(3.w),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Image.asset(
                    'assets/icons/social/home_feed/ic_repost.webp',
                    fit: BoxFit.contain,
                    key: ValueKey(isReposted),
                    width: _iconSize.w,
                    height: _iconSize.w,
                    color: isReposted ? const Color(0xFFFF4081) : Colors.white,
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                numberFormat.format(currentRemix ?? data.remix),
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final List<Widget> columnChildren = [];
    for (var i = 0; i < items.length; i++) {
      columnChildren.add(items[i]);
      if (i < items.length - 1) {
        columnChildren.add(SizedBox(height: _spacing.h));
      }
    }
    return Column(mainAxisSize: MainAxisSize.min, children: columnChildren);
  }
}

class _ActionMetric extends StatelessWidget {
  const _ActionMetric({
    required this.iconAsset,
    required this.value,
    this.isIconOnly = false,
    this.iconSize,
    this.onTap,
  }) : iconColor = Colors.white;

  final String iconAsset;
  final String value;
  final Color iconColor;
  final bool isIconOnly;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = iconSize ?? 32.w;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(2.w),
            child: _FeedActionAsset(
              assetPath: iconAsset,
              size: size,
              color: iconColor,
            ),
          ),
          SizedBox(height: 1.h),
          if (!isIconOnly && value.isNotEmpty) ...[
            Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 10.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Save/bookmark action with filled state when saved by current user.
class _SaveActionMetric extends StatelessWidget {
  const _SaveActionMetric({
    required this.value,
    required this.isSaved,
    this.iconSize,
    this.onTap,
  });

  final String value;
  final bool isSaved;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = iconSize ?? 32.w;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(2.w),
            child: isSaved
                ? _FeedActionAsset(
                    assetPath: 'assets/icons/social/home_feed/ic_fav_fill.webp',
                    size: size,
                  )
                : _FeedActionAsset(
                    assetPath: 'assets/icons/social/home_feed/ic_fav.webp',
                    size: size,
                  ),
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SideActionButton extends StatelessWidget {
  const _SideActionButton({
    required this.iconAsset,
    this.label,
    required this.onTap,
    this.isLiked = false,
    this.filledIconPath,
    this.iconSize,
    this.likedIconSize,
  }) : iconColor = Colors.white;

  final String iconAsset;
  final String? label;
  final Color iconColor;
  final VoidCallback onTap;
  final bool isLiked;
  final String? filledIconPath;
  final double? iconSize;

  /// Smaller size for filled heart when liked (avoids oversized appearance)
  final double? likedIconSize;

  @override
  Widget build(BuildContext context) {
    final baseSize = iconSize ?? 32.w;
    final size = isLiked && filledIconPath != null
        ? (likedIconSize ?? baseSize * 0.8)
        : baseSize;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(3.w),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: _FeedActionAsset(
                assetPath: isLiked && filledIconPath != null
                    ? filledIconPath!
                    : iconAsset,
                size: size,
                // Preserve the supplied filled heart's native pink.
                color: isLiked ? null : iconColor,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          if (label != null) ...[
            Text(
              label!,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeedActionAsset extends StatelessWidget {
  const _FeedActionAsset({
    required this.assetPath,
    required this.size,
    this.color = Colors.white,
  });

  final String assetPath;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (assetPath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        assetPath,
        width: size,
        height: size,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      );
    }
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }
}

class RepeatedWordPattern extends StatelessWidget {
  const RepeatedWordPattern({super.key, required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -30 * (math.pi / 180),
      child: Wrap(
        spacing: 40.w,
        runSpacing: 32.h,
        children: List.generate(
          18,
          (_) => Text(
            word,
            style: AppTypography.labelLarge.copyWith(
              color: Colors.white.withValues(alpha: 0.18),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2.sp,
            ),
          ),
        ),
      ),
    );
  }
}
