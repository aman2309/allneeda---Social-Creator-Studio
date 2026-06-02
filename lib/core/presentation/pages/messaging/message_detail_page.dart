import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_call_args.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

/// Message detail page showing chat interface
class MessageDetailPage extends StatefulWidget {
  final String contactName;
  final String contactAvatar;
  final bool isOnline;

  const MessageDetailPage({
    super.key,
    required this.contactName,
    required this.contactAvatar,
    this.isOnline = false,
  });

  @override
  State<MessageDetailPage> createState() => _MessageDetailPageState();
}

class _ActionCircleButton extends StatelessWidget {
  const _ActionCircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: const Color(0xFF303030), size: 16.w),
        onPressed: onPressed,
      ),
    );
  }
}

class _MessageDetailPageState extends State<MessageDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      'isSent': false,
      'time': '14:25',
      'date': 'Aug 5, 2025',
    },
    {
      'text': 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      'isSent': true,
      'time': '14:25',
      'isRead': true,
    },
    {
      'text': 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      'isSent': false,
      'time': '14:25',
    },
    {
      'text': 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      'isSent': true,
      'time': '14:25',
      'isRead': false,
      'date': 'Today',
    },
    {
      'text': 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      'isSent': false,
      'time': '14:25',
    },
    {
      'text': 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      'isSent': true,
      'time': '14:25',
      'isRead': true,
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // App Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF910D0D).withOpacity(0.15),
                  blurRadius: 14.8.r,
                  offset: Offset(2.w, 4.h),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: ServicesAppBar(
                  useSliver: false,
                  locationName: 'New York',
                ),
              ),
            ),
          ),

          // Chat Header
          Container(
            height: 58.h,
            color: const Color(0xFF303030),
            padding: EdgeInsets.symmetric(horizontal: 9.w),
            child: Row(
              children: [
                // Back button
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white, size: 24.w),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),

                SizedBox(width: 6.w),

                // Avatar
                Container(
                  width: 47.w,
                  height: 47.w,
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.restaurant,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ),

                SizedBox(width: 10.w),

                // Contact info
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.contactName,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.22,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.isOnline ? 'Online' : 'Offline',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: widget.isOnline
                              ? const Color(0xFF00EE77)
                              : Colors.grey,
                          height: 1.22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Call button
                _ActionCircleButton(
                  icon: Icons.call,
                  onPressed: () => _openSocialAudioCall(context),
                ),

                SizedBox(width: 10.w),

                // Video button
                _ActionCircleButton(
                  icon: Icons.videocam_rounded,
                  onPressed: () => _openSocialVideoCall(context),
                ),

                SizedBox(width: 10.w),

                // Block button
                Container(
                  height: 32.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.block,
                        size: 12.w,
                        color: const Color(0xFF303030),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Block',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF303030),
                          height: 1.22,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Messages list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 20.h),
              itemCount: _messages.length + 2, // +2 for date separators
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildDateSeparator('Aug 5, 2025');
                }
                if (index == 4) {
                  return _buildDateSeparator('Today');
                }

                final messageIndex = index > 4 ? index - 2 : index - 1;
                if (messageIndex >= _messages.length)
                  return const SizedBox.shrink();

                final message = _messages[messageIndex];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // Input field
          Container(
            padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 12.h),
            child: Container(
              height: 52.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                border: Border.all(color: const Color(0xFFB4B4B4), width: 1.w),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type Your Message',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          color: const Color(0xFF3F3F3F),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.send,
                      color: AppColors.brandRed,
                      size: 24.w,
                    ),
                    onPressed: () {
                      // TODO: Send message
                    },
                  ),
                ],
              ),
            ),
          ),

          // Bottom Navigation Bar
          BottomNavBar(currentIndex: 1, inactiveColor: Colors.black),
        ],
      ),
    );
  }

  SocialCallPageArgs _buildSocialCallArgs() {
    return SocialCallPageArgs(
      contactName: widget.contactName,
      phoneNumber: widget.isOnline ? '+1 234 567 890' : '+1 987 654 321',
      avatarAsset: widget.contactAvatar.isNotEmpty
          ? widget.contactAvatar
          : null,
    );
  }

  void _openSocialAudioCall(BuildContext context) {
    context.push(AppRoutes.socialAudioCall, extra: _buildSocialCallArgs());
  }

  void _openSocialVideoCall(BuildContext context) {
    context.push(AppRoutes.socialVideoCall, extra: _buildSocialCallArgs());
  }

  Widget _buildDateSeparator(String date) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          date,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1D1D1D).withOpacity(0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isSent = message['isSent'] as bool;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        mainAxisAlignment: isSent
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isSent) ...[
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Icon(Icons.restaurant, color: Colors.white, size: 16.w),
            ),
            SizedBox(width: 11.w),
          ],
          if (isSent) ...[Spacer()],
          Flexible(
            child: Column(
              crossAxisAlignment: isSent
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(maxWidth: 218.w),
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: isSent ? Colors.white : const Color(0xFF323232),
                    border: isSent
                        ? Border.all(color: const Color(0xFF9D9D9D), width: 1.w)
                        : null,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(4.r),
                      topRight: Radius.circular(19.r),
                      bottomLeft: Radius.circular(isSent ? 4.r : 4.r),
                      bottomRight: Radius.circular(19.r),
                    ),
                  ),
                  child: Text(
                    message['text'] as String,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: isSent ? const Color(0xFF1D1D1D) : Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message['time'] as String,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 7.sp,
                        fontWeight: FontWeight.w500,
                        color: isSent
                            ? const Color(0xFF1D1D1D).withOpacity(0.5)
                            : Colors.white,
                      ),
                    ),
                    if (isSent && message['isRead'] != null) ...[
                      SizedBox(width: 4.w),
                      Icon(
                        message['isRead'] as bool
                            ? Icons.done_all
                            : Icons.check,
                        size: 12.w,
                        color: const Color(0xFF1D1D1D).withOpacity(0.5),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!isSent) Spacer(),
        ],
      ),
    );
  }
}
