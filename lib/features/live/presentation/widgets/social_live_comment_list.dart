import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';

/// Comment list widget for live streams
/// Per Figma: show 6-7 comments before scroll starts
class SocialLiveCommentList extends StatefulWidget {
  const SocialLiveCommentList({
    super.key,
    required this.comments,
    this.compact = false,
    this.scrollable = true,
    this.visibleItemCount = 5,
    this.isLoading = false,
    this.error,
  });

  final List<LiveComment> comments;
  final bool compact;
  final bool scrollable;
  final bool isLoading;
  final String? error;

  /// Number of comments visible before scroll (Figma: 6-7)
  final int visibleItemCount;

  @override
  State<SocialLiveCommentList> createState() => _SocialLiveCommentListState();
}

class _SocialLiveCommentListState extends State<SocialLiveCommentList> {
  final ScrollController _scrollController = ScrollController();
  bool _isVisible = true;

  /// Approximate height used only to size the scrollable viewport. Individual
  /// comments can grow beyond this when their text wraps onto more lines.
  static const double _compactItemHeight = 48.0;
  static const double _normalItemHeight = 60.0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.comments.isEmpty) {
      return SizedBox(
        height: 40.h,
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white70,
          ),
        ),
      );
    }

    if (widget.error != null && widget.comments.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Text(
          'Failed to load previous comments',
          style: AppTypography.bodySmall.copyWith(
            color: Colors.white54,
            fontSize: 10.sp,
          ),
        ),
      );
    }

    if (widget.comments.isEmpty) {
      return const SizedBox.shrink();
    }

    final padding = widget.compact ? 8.0 : 12.0;
    final itemHeight = widget.compact ? _compactItemHeight : _normalItemHeight;
    final preferredHeight =
        (widget.visibleItemCount * (itemHeight + padding)).h;
    final availableScreenHeight = MediaQuery.sizeOf(context).height;
    final maxHeight = preferredHeight
        .clamp(120.h, availableScreenHeight * 0.45)
        .toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isVisible = !_isVisible;
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            margin: EdgeInsets.only(bottom: 8.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white,
                  size: 14.w,
                ),
                SizedBox(width: 6.w),
                Text(
                  _isVisible ? 'Hide Comments' : 'Show Comments',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isVisible)
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              shrinkWrap: true,
              padding: EdgeInsets.only(bottom: 4.h),
              physics: widget.scrollable
                  ? const BouncingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              // reverse: true means index 0 is at the bottom of the
              // viewport, so index i maps to the i-th most recent comment
              // (comments.last is newest). Indexing directly instead of
              // materializing a reversed copy keeps this O(1) per visible
              // item instead of an O(n) list copy on every rebuild.
              itemCount: widget.comments.length,
              itemBuilder: (context, index) {
                final comment =
                    widget.comments[widget.comments.length - 1 - index];
                return Padding(
                  padding: EdgeInsets.only(bottom: padding.h),
                  child: _CommentItem(
                    comment: comment,
                    compact: widget.compact,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

String _formatGiftMessage(String? giftType) {
  if (giftType == null || giftType.isEmpty) return 'sent a gift 🎁';
  final name = giftType.length > 1
      ? '${giftType[0].toUpperCase()}${giftType.substring(1)}'
      : giftType.toUpperCase();
  final emoji = switch (giftType.toLowerCase()) {
    'rose' => '🌹',
    'diamond' => '💎',
    _ => '🎁',
  };
  return 'sent $name gift $emoji';
}

/// Individual comment item widget
class _CommentItem extends StatelessWidget {
  const _CommentItem({required this.comment, this.compact = false});

  final LiveComment comment;
  final bool compact;

  String _fixUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var u = url.trim();
    if (u.startsWith('http://') || u.startsWith('https://')) return u;
    const bucket = 'amani-dev';
    if (u.contains('digitaloceanspaces.com/$bucket/')) {
      final afterBucket = u.replaceFirst(
        'digitaloceanspaces.com/$bucket/',
        'digitaloceanspaces.com/',
      );
      return 'https://$bucket.$afterBucket';
    }
    return 'https://$bucket.$u';
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = compact ? 26.w : 36.w;
    final fontSize = compact ? 13.sp : 15.sp;
    final subFontSize = compact ? 12.sp : 14.sp;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child:
              comment.userAvatarUrl != null && comment.userAvatarUrl!.isNotEmpty
              ? ClipOval(
                  child: AppCachedNetworkImage(
                    imageUrl: _fixUrl(comment.userAvatarUrl!),
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        _buildAvatarPlaceholder(avatarSize),
                  ),
                )
              : _buildAvatarPlaceholder(avatarSize),
        ),
        SizedBox(width: compact ? 6.w : 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                softWrap: true,
                overflow: TextOverflow.clip,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${_truncateUserName(comment.userName)} ',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    TextSpan(
                      text: switch (comment.type) {
                        LiveInteractionType.heart => 'sent a heart ❤️',
                        LiveInteractionType.gift => _formatGiftMessage(
                          comment.giftType,
                        ),
                        LiveInteractionType.sticker => 'sent a sticker',
                        LiveInteractionType.comment => comment.message,
                      },
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: subFontSize,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              if (comment.type == LiveInteractionType.sticker &&
                  comment.stickerUrl != null)
                Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: AppCachedNetworkImage(
                      imageUrl: _fixUrl(comment.stickerUrl!),
                      width: 60.w,
                      height: 60.w,
                      fit: BoxFit.contain,
                      placeholder: (context, url) => Container(
                        width: 60.w,
                        height: 60.w,
                        color: Colors.white10,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarPlaceholder(double size) {
    return Center(
      child: Icon(Icons.person, color: Colors.white, size: size * 0.6),
    );
  }

  /// Guards against a single unbroken long name (no spaces to wrap at)
  /// pushing the layout wider than the available width.
  String _truncateUserName(String name) {
    const maxLength = 24;
    if (name.length <= maxLength) return name;
    return '${name.substring(0, maxLength)}…';
  }
}
