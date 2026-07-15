import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Comment list widget for live streams
/// Per Figma: show 6-7 comments before scroll starts
class SocialLiveCommentList extends StatelessWidget {
  const SocialLiveCommentList({
    super.key,
    required this.comments,
    this.compact = false,
    this.scrollable = true,
    this.visibleItemCount = 5,
  });

  final List<LiveComment> comments;
  final bool compact;
  final bool scrollable;

  /// Number of comments visible before scroll (Figma: 6-7)
  final int visibleItemCount;

  /// Approx height per comment (avatar + 2-line text + padding)
  static const double _compactItemHeight = 48.0;
  static const double _normalItemHeight = 60.0;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return const SizedBox.shrink();
    }

    final padding = compact ? 6.0 : 12.0;
    final itemHeight = compact ? _compactItemHeight : _normalItemHeight;
    final maxHeight = (visibleItemCount * (itemHeight + padding) * 0.60).h;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListView.builder(
        padding: EdgeInsets.only(bottom: 16.h),
        physics: scrollable
            ? const BouncingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        itemCount: comments.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(bottom: padding.h),
            child: _CommentItem(comment: comments[index], compact: compact),
          );
        },
      ),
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

  @override
  Widget build(BuildContext context) {
    final avatarSize = compact ? 24.w : 32.w;
    final fontSize = compact ? 11.sp : 13.sp;
    final subFontSize = compact ? 10.sp : 12.sp;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child:
              comment.userAvatarUrl != null && comment.userAvatarUrl!.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    comment.userAvatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildAvatarPlaceholder(avatarSize),
                  ),
                )
              : _buildAvatarPlaceholder(avatarSize),
        ),
        SizedBox(width: compact ? 6.w : 8.w),
        Expanded(
          child: RichText(
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${comment.userName} ',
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
                    LiveInteractionType.comment => comment.message,
                  },
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: subFontSize,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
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
}
