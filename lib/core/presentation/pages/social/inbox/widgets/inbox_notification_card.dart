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
    this.onAvatarTap,
  });

  /// Two-letter initials for the avatar (e.g. "AB").
  final String avatarInitials;
  /// Optional callback when avatar is tapped (navigate to user profile).
  final VoidCallback? onAvatarTap;
  /// Main notification text (e.g. "Ashwin Bose follow you").
  final String message;
  /// Elapsed time label (e.g. "2m").
  final String timeAgo;
  /// Optional list of action buttons below the message.
  final List<InboxNotificationAction> actions;
  /// Optional callback for the kebab (three dots) menu.
  final VoidCallback? onKebabTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.inboxCardBackground,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onAvatarTap,
                behavior: HitTestBehavior.opaque,
                child: _buildAvatar(),
              ),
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
                        GestureDetector(
                          onTap: onKebabTap,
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
                    // SizedBox(height: 2.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        timeAgo,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondaryDark,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty) ...[
                      // SizedBox(height: 12.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: actions
                            .map((a) => _InboxActionButton(
                                  label: a.label,
                                  style: a.style,
                                  onPressed: a.onPressed,
                                ))
                            .toList(),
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
  }

  Widget _buildAvatar() {
    final initials = avatarInitials.length >= 2
        ? avatarInitials.substring(0, 2).toUpperCase()
        : avatarInitials.toUpperCase();
    return Container(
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
          backgroundColor: Color(0xFF880084),
          onPressed: onPressed,
        );
      case InboxActionStyle.outline:
        return _OutlineButton(label: label, onPressed: onPressed);
      case InboxActionStyle.following:
        return _FilledButton(
          label: label,
          // backgroundColor: AppColors.inboxFollowingBg,
          backgroundColor: Color(0xFF880084),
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
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12.sp,
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: Colors.white,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12.sp,
            ),
          ),
        ),
      ),
    );
  }
}
