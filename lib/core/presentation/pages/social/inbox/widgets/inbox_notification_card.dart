import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Action button style for inbox notification cards (Figma design).
enum InboxActionStyle {
  /// Filled purple primary CTA (Follow Back, Remix, Become an influencer).
  primary,

  /// Outlined white border (Decline, Re-Echo).
  outline,

  /// Filled darker purple for "Following" state.
  following,
}

/// Single action shown on an inbox notification card.
class InboxNotificationAction {
  const InboxNotificationAction({
    required this.label,
    required this.style,
    this.onPressed,
  });

  final String label;
  final InboxActionStyle style;
  final VoidCallback? onPressed;
}

/// Reusable notification card matching Figma Inbox design.
/// Uses theme tokens: [AppColors.inboxCardBackground], [AppColors.inboxPrimaryAction],
/// [AppColors.inboxFollowingBg], [AppColors.inboxAvatarBackground].
class InboxNotificationCard extends StatelessWidget {
  const InboxNotificationCard({
    super.key,
    required this.avatarInitials,
    required this.message,
    required this.timeAgo,
    this.actions = const [],
    this.onKebabTap,
    this.onCardTap,
    this.onAvatarTap,
    this.isLoading = false,
  });

  /// Two-letter initials for the avatar (e.g. "AB").
  final String avatarInitials;

  /// Main notification text (e.g. "Ashwin Bose follow you").
  final String message;

  /// Elapsed time label (e.g. "2m").
  final String timeAgo;

  /// Optional list of action buttons below the message.
  final List<InboxNotificationAction> actions;

  /// Optional callback for the kebab (three dots) menu.
  final VoidCallback? onKebabTap;

  /// When set, the message area is tappable (opens post, comments, etc.).
  final VoidCallback? onCardTap;

  /// When set, tapping the avatar circle opens the sender profile.
  final VoidCallback? onAvatarTap;

  /// Shows overlay and blocks repeat taps while navigation resolves.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final cardBody = Padding(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAvatar(),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            message,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textPrimaryDark,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                        if (actions.isEmpty)
                          GestureDetector(
                            onTap: isLoading ? null : onKebabTap,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.all(4.r),
                              child: Icon(
                                Icons.more_horiz,
                                size: 20.r,
                                color: AppColors.textSecondaryDark,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (actions.isEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: isLoading
                            ? SizedBox(
                                width: 18.r,
                                height: 18.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.inboxPrimaryAction,
                                ),
                              )
                            : Text(
                                timeAgo,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondaryDark,
                                  fontSize: 12.sp,
                                ),
                              ),
                      ),
                    if (actions.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          for (
                            var index = 0;
                            index < actions.length;
                            index++
                          ) ...[
                            if (index > 0) SizedBox(width: 10.w),
                            Expanded(
                              child: _InboxActionButton(
                                label: actions[index].label,
                                style: actions[index].style,
                                onPressed: isLoading
                                    ? null
                                    : actions[index].onPressed,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final decorated = Container(
      decoration: BoxDecoration(
        color: AppColors.inboxCardBackground,
        borderRadius: BorderRadius.circular(12.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: onCardTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isLoading ? null : onCardTap,
                child: cardBody,
              ),
            )
          : cardBody,
    );

    if (!isLoading) return decorated;

    return Stack(
      children: [
        decorated,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    final initials = avatarInitials.length >= 2
        ? avatarInitials.substring(0, 2).toUpperCase()
        : avatarInitials.toUpperCase();
    final avatar = Container(
      width: 48.r,
      height: 48.r,
      decoration: const BoxDecoration(
        color: AppColors.inboxAvatarBackground,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppTypography.labelLarge.copyWith(
          color: Colors.black,
          fontWeight: FontWeight.w600,
          fontSize: 16.sp,
        ),
      ),
    );

    if (onAvatarTap == null) return avatar;

    return GestureDetector(
      onTap: isLoading ? null : onAvatarTap,
      behavior: HitTestBehavior.opaque,
      child: avatar,
    );
  }
}

class _InboxActionButton extends StatelessWidget {
  const _InboxActionButton({
    required this.label,
    required this.style,
    this.onPressed,
  });

  final String label;
  final InboxActionStyle style;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case InboxActionStyle.primary:
        return _FilledButton(
          label: label,
          // backgroundColor: AppColors.inboxPrimaryAction,
          backgroundColor: const Color(0xFFFF1B6D),
          onPressed: onPressed,
        );
      case InboxActionStyle.outline:
        return _OutlineButton(label: label, onPressed: onPressed);
      case InboxActionStyle.following:
        return _FilledButton(
          label: label,
          // backgroundColor: AppColors.inboxFollowingBg,
          backgroundColor: const Color(0xFFFF1B6D),
          onPressed: onPressed,
        );
    }
  }
}

class _FilledButton extends StatelessWidget {
  const _FilledButton({
    required this.label,
    required this.backgroundColor,
    this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24.r),
        child: SizedBox(
          height: 44.h,
          child: Center(
            child: Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          height: 44.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: const Color(0xFF3A3A3A)),
          ),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
            ),
          ),
        ),
      ),
    );
  }
}
