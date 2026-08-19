part of 'dashboard_page.dart';

class _CreatorChip extends StatefulWidget {
  const _CreatorChip({
    required this.avatarAsset,
    required this.creatorName,
    required this.creatorSubtitle,
    required this.followLabel,
    this.creatorId,
    this.createdAt,
    this.onTap,
    this.initialFollowed = false,
    this.reelId,
    this.isCompact = false,
    this.creatorMongoId,
    this.followButtonKey,
  });

  final String avatarAsset;
  final String creatorName;
  final String creatorSubtitle;
  final String followLabel;
  final String? creatorId;
  final String? creatorMongoId;
  final DateTime? createdAt;
  final VoidCallback? onTap;
  final bool initialFollowed;
  final int? reelId;
  final bool isCompact;

  /// Coach-mark target for the Follow button (first post only).
  final Key? followButtonKey;

  @override
  State<_CreatorChip> createState() => _CreatorChipState();
}

class _CreatorChipState extends State<_CreatorChip> {
  late bool _isFollowed;

  bool _isFollowRequestInProgress = false;
  bool _showFollowedText = false;
  Timer? _followedTimer;

  @override
  void initState() {
    super.initState();
    _isFollowed = widget.initialFollowed;
  }

  @override
  void didUpdateWidget(covariant _CreatorChip oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialFollowed != widget.initialFollowed) {
      _syncLocalFollowState(widget.initialFollowed);
    }
  }

  void _syncLocalFollowState(bool isFollowed) {
    _isFollowed = isFollowed;
    if (!isFollowed) {
      _showFollowedText = false;
      _isFollowRequestInProgress = false;
      _followedTimer?.cancel();
    }
  }

  static String _parseCreatorNameFirst(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : '';
  }

  static String _parseCreatorNameLast(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  @override
  void dispose() {
    _followedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    final reelProvider = context.watch<SocialReelProvider>();
    final friendProvider = context.watch<FriendRequestProvider>();
    final currentUserId = profileProvider.userProfile?.userId.toString();
    final isOwnPost =
        currentUserId != null &&
        widget.creatorId != null &&
        widget.creatorId == currentUserId;

    final creatorId = widget.creatorId;
    final isFollowedFromProvider =
        creatorId != null &&
        creatorId.isNotEmpty &&
        (reelProvider.isCreatorFollowed(creatorId) ||
            friendProvider.friends.any(
              (f) =>
                  f.userId.toString() == creatorId ||
                  f.userMongoId == creatorId,
            ));
    final isFollowedFromSource =
        widget.initialFollowed || isFollowedFromProvider;
    final isFollowed = isFollowedFromSource || _isFollowed;

    // Reset stale local state after unfollow on profile (or elsewhere).
    if (!isFollowedFromSource && _isFollowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncLocalFollowState(false);
        setState(() {});
      });
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.isCompact ? 16.r : 20.r),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            padding: EdgeInsets.all(widget.isCompact ? 3.w : 5.w),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(
                widget.isCompact ? 16.r : 20.r,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: widget.avatarAsset.isEmpty
                      ? UserInitialsAvatar(
                          size: widget.isCompact ? 45.w : 32.w,
                          imageUrl: null,
                          firstName: _parseCreatorNameFirst(widget.creatorName),
                          lastName: _parseCreatorNameLast(widget.creatorName),
                        )
                      : (widget.avatarAsset.startsWith('http://') ||
                            widget.avatarAsset.startsWith('https://'))
                      ? UserInitialsAvatar(
                          size: widget.isCompact ? 45.w : 32.w,
                          imageUrl: widget.avatarAsset,
                          firstName: _parseCreatorNameFirst(widget.creatorName),
                          lastName: _parseCreatorNameLast(widget.creatorName),
                        )
                      : Image.asset(
                          widget.avatarAsset,
                          width: widget.isCompact ? 40.w : 32.w,
                          height: widget.isCompact ? 40.w : 32.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              UserInitialsAvatar(
                                size: widget.isCompact ? 34.w : 32.w,
                                imageUrl: null,
                                firstName: _parseCreatorNameFirst(
                                  widget.creatorName,
                                ),
                                lastName: _parseCreatorNameLast(
                                  widget.creatorName,
                                ),
                              ),
                        ),
                ),
                SizedBox(width: widget.isCompact ? 5.w : 8.w),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.creatorName
                            .split(' ')
                            .map(
                              (e) => e.isNotEmpty
                                  ? '${e[0].toUpperCase()}${e.substring(1).toLowerCase()}'
                                  : '',
                            )
                            .join(' '),
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: widget.isCompact ? 13.sp : 14.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!isOwnPost) ...[
                        SizedBox(height: 2.h),
                        if (widget.createdAt != null)
                          Text(
                            _formatTimeAgo(widget.createdAt!),
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: widget.isCompact ? 10.sp : 10.sp,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w400,
                            ),
                          )
                        else
                          Text(
                            widget.creatorSubtitle,
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: widget.isCompact ? 9.sp : 10.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ],
                  ),
                ),
                if (!isOwnPost && !isFollowed) ...[
                  SizedBox(width: widget.isCompact ? 6.w : 8.w),
                  GestureDetector(
                    key: widget.followButtonKey,
                    onTap: _isFollowRequestInProgress
                        ? null
                        : () async {
                            final creatorId =
                                widget.creatorMongoId ?? widget.creatorId;
                            if (creatorId == null || creatorId.isEmpty) {
                              return;
                            }

                            /// SHOW FOLLOWED INSTANTLY
                            setState(() {
                              _isFollowRequestInProgress = true;
                              _showFollowedText = true;
                            });

                            final friendRequestProvider =
                                Provider.of<FriendRequestProvider>(
                                  context,
                                  listen: false,
                                );
                            final reelProvider = context
                                .read<SocialReelProvider>();

                            final success = await friendRequestProvider
                                .sendRequest(creatorId);

                            if (!mounted) return;
                            final alreadySent = friendRequestProvider
                                .isFriendRequestAlreadySent;

                            if (success || alreadySent) {
                              final creatorIds = <String>{
                                creatorId,
                                if (widget.creatorId?.isNotEmpty == true)
                                  widget.creatorId!,
                                if (widget.creatorMongoId?.isNotEmpty == true)
                                  widget.creatorMongoId!,
                              };
                              for (final id in creatorIds) {
                                reelProvider.updateCreatorFollowed(id, true);
                              }
                              if (widget.reelId != null) {
                                reelProvider.updateReelFollowStatus(
                                  widget.reelId!,
                                  true,
                                );
                              }
                              setState(() => _isFollowed = true);

                              if (alreadySent) {
                                AppSnackbar.showInfo(
                                  friendRequestProvider
                                      .sendRequestFailureMessage,
                                  context: context,
                                );
                              }

                              /// KEEP FOLLOWED FOR 5 SEC then hide button
                              _followedTimer?.cancel();

                              _followedTimer = Timer(
                                const Duration(seconds: 5),
                                () {
                                  if (!mounted) return;
                                  setState(() {
                                    _showFollowedText = false;
                                    _isFollowRequestInProgress = false;
                                  });
                                },
                              );
                            } else {
                              /// API FAIL
                              setState(() {
                                _showFollowedText = false;
                                _isFollowRequestInProgress = false;
                              });
                              AppSnackbar.showError(
                                friendRequestProvider.sendRequestFailureMessage,
                                context: context,
                              );
                            }
                          },

                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999.r),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          height: 32.h,
                          constraints: BoxConstraints(minWidth: 88.w),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999.r),

                            color: Colors.white.withValues(
                              alpha: _showFollowedText ? 0.08 : 0.14,
                            ),

                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                              width: 1,
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),

                          alignment: Alignment.center,

                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),

                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },

                            child: Text(
                              _showFollowedText
                                  ? (AppLocalizations.of(
                                          context,
                                        )?.translate('dashboardFollowed') ??
                                        'Followed')
                                  : widget.followLabel,

                              key: ValueKey(_showFollowedText),

                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),

                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
