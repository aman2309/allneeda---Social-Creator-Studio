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

  /// Approx height per comment (avatar + 2-line text + padding)
  static const double _compactItemHeight = 48.0;
  static const double _normalItemHeight = 60.0;

  @override
  void initState() {
    super.initState();
    if (widget.comments.isNotEmpty) {
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SocialLiveCommentList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.comments.length != oldWidget.comments.length) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (!widget.scrollable) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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

    final padding = widget.compact ? 6.0 : 12.0;
    final itemHeight = widget.compact ? _compactItemHeight : _normalItemHeight;
    final maxHeight = (widget.visibleItemCount * (itemHeight + padding) * 0.60).h;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.only(bottom: 16.h),
        physics: widget.scrollable
            ? const BouncingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        itemCount: widget.comments.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(bottom: padding.h),
            child: _CommentItem(comment: widget.comments[index], compact: widget.compact),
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
