import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'social_chat_detail_page.dart';

/// Arguments passed to the social contact info page.
class SocialContactInfoArgs {
  const SocialContactInfoArgs({
    required this.contactName,
    this.conversationId,
    this.otherUserId,
    this.avatarAsset,
    this.phoneNumber,
  });

  final String contactName;
  final int? conversationId;
  final int? otherUserId;
  final String? avatarAsset;
  final String? phoneNumber;
}

/// Contact info page showing profile details and chat settings.
class SocialContactInfoPage extends StatefulWidget {
  const SocialContactInfoPage({
    super.key,
    required this.contactName,
    this.conversationId,
    this.otherUserId,
    this.avatarAsset,
    this.phoneNumber,
  });

  final String contactName;
  final int? conversationId;
  final int? otherUserId;
  final String? avatarAsset;
  final String? phoneNumber;

  @override
  State<SocialContactInfoPage> createState() => _SocialContactInfoPageState();
}

class _SocialContactInfoPageState extends State<SocialContactInfoPage> {
  bool _unreadEnabled = false;
  bool _archiveEnabled = false;
  bool _lockChatEnabled = false;
  String _disappearingMessageDuration = 'Off';
  final String _muteNotificationDuration = 'No';
  bool _loadedConversationState = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedConversationState) return;
    _loadedConversationState = true;
    final id = widget.conversationId;
    if (id == null) return;
    final provider = context.read<ChatProvider>();
    for (final conversation in provider.conversations) {
      if (conversation.conversationId == id) {
        _archiveEnabled = conversation.isArchived;
        _lockChatEnabled = conversation.isLocked;
        _unreadEnabled = conversation.unreadCount > 0;
        break;
      }
    }
  }

  Future<void> _setArchived(bool value) async {
    final id = widget.conversationId;
    if (id == null) return;
    setState(() => _archiveEnabled = value);
    final provider = context.read<ChatProvider>();
    final success = await provider.setConversationArchived(id, value);
    if (!mounted || success) return;
    setState(() => _archiveEnabled = !value);
    _showActionError(provider.error?.message ?? 'Archive was not updated.');
  }

  Future<void> _setLocked(bool value) async {
    final id = widget.conversationId;
    if (id == null) return;
    setState(() => _lockChatEnabled = value);
    final provider = context.read<ChatProvider>();
    final success = await provider.setConversationLocked(id, value);
    if (!mounted || success) return;
    setState(() => _lockChatEnabled = !value);
    _showActionError(provider.error?.message ?? 'Chat lock was not updated.');
  }

  void _showActionError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showMuteNotificationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _MuteNotificationBottomSheet(),
    );
  }

  void _showBlockBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _BlockBottomSheet(contactName: widget.contactName),
    );
  }

  void _showReportBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _ReportBottomSheet(contactName: widget.contactName),
    );
  }

  void _showDisappearingMessagesBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _DisappearingMessagesBottomSheet(
        selectedDuration: _disappearingMessageDuration,
        onDurationSelected: (duration) {
          setState(() {
            _disappearingMessageDuration = duration;
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showCreateGroupBottomSheet(BuildContext context) {
    final userId = widget.otherUserId;
    context.push(
      AppRoutes.socialCreateGroup,
      extra: userId == null
          ? null
          : ChatParticipant(
              userId: userId,
              name: widget.contactName,
              avatar: widget.avatarAsset,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final backgroundColor = isLightMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            // Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Profile section
                    _buildProfileSection(context),
                    SizedBox(height: 20.h),
                    // Action buttons
                    _buildActionButtons(context),
                    SizedBox(height: 20.h),
                    // Chat settings with toggles
                    _buildChatSettingsSection(context),
                    SizedBox(height: 20.h),
                    // More settings
                    _buildMoreSettingsSection(context),
                    SizedBox(height: 20.h),
                    // Groups in common
                    _buildGroupsSection(context),
                    SizedBox(height: 20.h),
                    // Share contact section
                    _buildShareContactSection(context),
                    SizedBox(height: 20.h),
                    // Block/Report section
                    _buildBlockReportSection(context),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Container(
      padding: EdgeInsets.only(
        left: 18.w,
        right: 18.w,
        top: 12.h,
        bottom: 12.h,
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: isLightMode ? Colors.white : const Color(0xFF111111),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/social/contact_back_arrow.svg',
                  width: 20.w,
                  height: 20.w,
                  colorFilter: ColorFilter.mode(
                    isLightMode ? Colors.black : Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Title
          Text(
            'Contact info',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: isLightMode ? Colors.black : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Padding(
      padding: EdgeInsets.only(top: 7.5.h),
      child: Column(
        children: [
          // Profile picture
          Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            child: ClipOval(
              child: Image.asset(
                widget.avatarAsset ??
                    'assets/images/profile/profile_abhishek_raj.webp',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.withValues(alpha: 0.3),
                    child: Icon(Icons.person, size: 50.w, color: Colors.white),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 8.h),
          // Name
          Text(
            widget.contactName,
            style: GoogleFonts.inter(
              fontSize: 22.sp,
              fontWeight: FontWeight.w600,
              color: isLightMode ? Colors.black : Colors.white,
            ),
          ),
          SizedBox(height: 4.h),
          // Phone number
          Text(
            widget.phoneNumber ?? '+1 77845 12369',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF969696),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ActionButton(
          label: 'Search',
          iconAsset: 'assets/icons/social/contact_search.svg',
          onTap: () {
            context.push(
              AppRoutes.socialMessageDetail,
              extra: SocialChatDetailArgs(
                contactName: widget.contactName,
                conversationId: widget.conversationId,
                otherUserId: widget.otherUserId,
                avatarAsset: widget.avatarAsset,
                showSearchBar: true,
              ),
            );
          },
          isLightMode: isLightMode,
        ),
      ],
    );
  }

  Widget _buildChatSettingsSection(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 12.5.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isLightMode ? const Color(0xFFF5F5F5) : const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          // Unread toggle
          _ToggleSettingItem(
            iconAsset: 'assets/icons/social/contact_mail_unread.svg',
            title: 'Unread',
            subtitle: 'Lorem Ipsum is simply dummy text.',
            value: _unreadEnabled,
            onChanged: (value) {
              final id = widget.conversationId;
              if (id == null) return;
              setState(() => _unreadEnabled = value);
              if (!value) context.read<ChatProvider>().markRead(id);
            },
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          // Archive toggle
          _ToggleSettingItem(
            iconAsset: 'assets/icons/social/contact_archive.svg',
            title: 'Archive',
            value: _archiveEnabled,
            onChanged: _setArchived,
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          // Lock chat toggle
          _ToggleSettingItem(
            iconAsset: 'assets/icons/social/contact_lock.svg',
            title: 'Lock chat',
            subtitle: 'Lorem Ipsum is simply dummy text.',
            value: _lockChatEnabled,
            onChanged: _setLocked,
            isLightMode: isLightMode,
          ),
        ],
      ),
    );
  }

  Widget _buildMoreSettingsSection(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 12.5.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isLightMode ? const Color(0xFFF5F5F5) : const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          // Disappearing messages
          _NavigationSettingItem(
            iconAsset: 'assets/icons/social/contact_clock.svg',
            title: 'Disappearing messages',
            value: _disappearingMessageDuration,
            onTap: () {
              _showDisappearingMessagesBottomSheet(context);
            },
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          // Mute notification
          _NavigationSettingItem(
            iconAsset: 'assets/icons/social/contact_bell_notification.svg',
            title: 'Mute notification',
            value: _muteNotificationDuration,
            onTap: () {
              _showMuteNotificationBottomSheet(context);
            },
            isLightMode: isLightMode,
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsSection(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Text(
            '2 Groups in common',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: isLightMode ? Colors.black : Colors.white,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 18.w),
          padding: EdgeInsets.symmetric(horizontal: 13.14.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: isLightMode
                ? const Color(0xFFF5F5F5)
                : const Color(0xFF353536),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            children: [
              // Create group button
              _GroupItem(
                iconAsset: 'assets/icons/social/contact_create_group.svg',
                title: 'Create group with ${widget.contactName}',
                onTap: () {
                  _showCreateGroupBottomSheet(context);
                },
                isLightMode: isLightMode,
              ),
              _buildDivider(),
              // Group 1
              _GroupItem(
                avatarAsset: 'assets/images/profile/profile_abhishek_raj.webp',
                title: 'Lorem Ipsum Group',
                subtitle: 'John, Nina, Lisa, You',
                onTap: () {
                  // Handle group navigation
                },
                isLightMode: isLightMode,
              ),
              _buildDivider(),
              // Group 2
              _GroupItem(
                avatarAsset: 'assets/images/profile/profile_abhishek_raj.webp',
                title: 'Lorem Ipsum Group',
                subtitle: 'John, Nina, Lisa, You',
                onTap: () {
                  // Handle group navigation
                },
                isLightMode: isLightMode,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShareContactSection(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 13.5.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isLightMode ? const Color(0xFFF5F5F5) : const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TextActionItem(
            title: 'Share contact',
            onTap: () {
              // Handle add to favorites
            },
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          _TextActionItem(
            title: 'Add to Favourites',
            onTap: () {
              // Handle add to favorites
            },
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          _TextActionItem(
            title: 'Export chat',
            onTap: () {
              // Handle export chat
            },
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          _TextActionItem(
            title: 'Clear chat',
            onTap: () {
              // Handle clear chat
            },
            isLightMode: isLightMode,
          ),
        ],
      ),
    );
  }

  Widget _buildBlockReportSection(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 13.5.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isLightMode ? const Color(0xFFF5F5F5) : const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TextActionItem(
            title: 'Block ${widget.contactName}',
            textColor: AppColors.brandRed,
            onTap: () {
              _showBlockBottomSheet(context);
            },
            isLightMode: isLightMode,
          ),
          _buildDivider(),
          _TextActionItem(
            title: 'Report ${widget.contactName}',
            textColor: AppColors.brandRed,
            onTap: () {
              _showReportBottomSheet(context);
            },
            isLightMode: isLightMode,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Center(
      child: Container(
        height: 1.h,
        width: 329.w,
        decoration: BoxDecoration(
          color: const Color(0xFF969696).withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.iconAsset,
    required this.onTap,
    required this.isLightMode,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 15.w),
        decoration: BoxDecoration(
          color: isLightMode
              ? const Color(0xFFF5F5F5)
              : const Color(0xFF353536),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 24.w,
              height: 24.w,
              colorFilter: ColorFilter.mode(
                isLightMode ? Colors.black : Colors.white,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: isLightMode ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleSettingItem extends StatelessWidget {
  const _ToggleSettingItem({
    required this.iconAsset,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    required this.isLightMode,
  });

  final String iconAsset;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          SvgPicture.asset(
            iconAsset,
            width: 20.w,
            height: 20.w,
            colorFilter: ColorFilter.mode(
              isLightMode ? Colors.black : Colors.white,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(width: 18.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: isLightMode ? Colors.black : Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle!,
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF969696),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.promotionGreen,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFF4F4F4F),
          ),
        ],
      ),
    );
  }
}

class _NavigationSettingItem extends StatelessWidget {
  const _NavigationSettingItem({
    required this.iconAsset,
    required this.title,
    required this.value,
    required this.onTap,
    required this.isLightMode,
  });

  final String iconAsset;
  final String title;
  final String value;
  final VoidCallback onTap;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 11.h),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 20.w,
              height: 20.w,
              colorFilter: ColorFilter.mode(
                isLightMode ? Colors.black : Colors.white,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 18.w),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: isLightMode ? Colors.black : Colors.white,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 10.sp,
                fontWeight: FontWeight.w400,
                color: isLightMode ? Colors.black : Colors.white,
              ),
            ),
            SizedBox(width: 8.w),
            SvgPicture.asset(
              'assets/icons/social/contact_arrow.svg',
              width: 18.w,
              height: 18.w,
              colorFilter: ColorFilter.mode(
                isLightMode ? Colors.black : Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupItem extends StatelessWidget {
  const _GroupItem({
    this.iconAsset,
    this.avatarAsset,
    required this.title,
    this.subtitle,
    required this.onTap,
    required this.isLightMode,
  }) : assert(
         (iconAsset != null) != (avatarAsset != null),
         'Either iconAsset or avatarAsset must be provided',
       );

  final String? iconAsset;
  final String? avatarAsset;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.5.h),
        child: Row(
          children: [
            if (iconAsset != null)
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: SvgPicture.asset(iconAsset!, width: 40.w, height: 40.w),
              )
            else if (avatarAsset != null)
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    avatarAsset!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.withValues(alpha: 0.3),
                        child: Icon(
                          Icons.group,
                          size: 20.w,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: isLightMode ? Colors.black : Colors.white,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      subtitle!,
                      style: GoogleFonts.inter(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF969696),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextActionItem extends StatelessWidget {
  const _TextActionItem({
    required this.title,
    required this.onTap,
    this.textColor,
    required this.isLightMode,
  });

  final String title;
  final VoidCallback onTap;
  final Color? textColor;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 15.5.h),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: textColor ?? (isLightMode ? Colors.black : Colors.white),
          ),
        ),
      ),
    );
  }
}

class _MuteNotificationBottomSheet extends StatelessWidget {
  const _MuteNotificationBottomSheet();

  @override
  Widget build(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final backgroundColor = isLightMode
        ? const Color(0xFF111111)
        : const Color(0xFF111111);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 18.w,
            right: 18.w,
            top: 14.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header with title and close button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: SizedBox()),
                  // Title
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Mute notification',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Close button
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 30.w,
                          height: 30.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF38383A),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/icons/social/social_call_close.svg',
                              width: 12.75.w,
                              height: 12.75.w,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              // Info box
              Container(
                width: 354.w,
                padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  'All new messages in this chat will disappear after the selected duration',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.5),
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              // Options list
              Container(
                width: 354.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MuteOptionItem(
                      title: '8 Hours',
                      onTap: () {
                        Navigator.of(context).pop('8 Hours');
                      },
                    ),
                    _buildMuteDivider(),
                    _MuteOptionItem(
                      title: '1 Week',
                      onTap: () {
                        Navigator.of(context).pop('1 Week');
                      },
                    ),
                    _buildMuteDivider(),
                    _MuteOptionItem(
                      title: '4 Weeks',
                      onTap: () {
                        Navigator.of(context).pop('4 Weeks');
                      },
                    ),
                    _buildMuteDivider(),
                    _MuteOptionItem(
                      title: 'Always',
                      onTap: () {
                        Navigator.of(context).pop('Always');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMuteDivider() {
    return Container(
      height: 1.h,
      margin: EdgeInsets.symmetric(horizontal: 19.w),
      color: Colors.white.withValues(alpha: 0.3),
    );
  }
}

class _MuteOptionItem extends StatelessWidget {
  const _MuteOptionItem({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 16.h),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _DisappearingMessagesBottomSheet extends StatelessWidget {
  const _DisappearingMessagesBottomSheet({
    required this.selectedDuration,
    required this.onDurationSelected,
  });

  final String selectedDuration;
  final ValueChanged<String> onDurationSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(left: 0, right: 0, top: 14.h, bottom: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header with title and close button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 13.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Spacer to center the title
                    SizedBox(width: 30.w),
                    // Title
                    Expanded(
                      child: Text(
                        'Disappearing messages',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // Close button
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 30.w,
                        height: 30.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFF38383A),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/social/contact_cross.svg',
                            width: 12.75.w,
                            height: 12.75.w,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              // Info box
              Container(
                width: 354.w,
                padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  'All new messages in this chat will disappear after the selected duration',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.5),
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              // Options list
              Container(
                width: 354.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _DisappearingMessageOptionItem(
                      title: '24 Hours',
                      isSelected: selectedDuration == '24 Hours',
                      onTap: () => onDurationSelected('24 Hours'),
                    ),
                    _buildDisappearingDivider(),
                    _DisappearingMessageOptionItem(
                      title: '7 Days',
                      isSelected: selectedDuration == '7 Days',
                      onTap: () => onDurationSelected('7 Days'),
                    ),
                    _buildDisappearingDivider(),
                    _DisappearingMessageOptionItem(
                      title: '90 Days',
                      isSelected: selectedDuration == '90 Days',
                      onTap: () => onDurationSelected('90 Days'),
                    ),
                    _buildDisappearingDivider(),
                    _DisappearingMessageOptionItem(
                      title: 'Off',
                      isSelected: selectedDuration == 'Off',
                      onTap: () => onDurationSelected('Off'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisappearingDivider() {
    return Container(
      height: 1.h,
      margin: EdgeInsets.symmetric(horizontal: 19.w),
      color: Colors.white.withValues(alpha: 0.3),
    );
  }
}

class _DisappearingMessageOptionItem extends StatelessWidget {
  const _DisappearingMessageOptionItem({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 16.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ),
            if (isSelected)
              SvgPicture.asset(
                'assets/icons/social/contact_check_tick.svg',
                width: 24.w,
                height: 24.w,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF00B545),
                  BlendMode.srcIn,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BlockBottomSheet extends StatelessWidget {
  const _BlockBottomSheet({required this.contactName});

  final String contactName;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(23.r),
          topRight: Radius.circular(23.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 19.w,
            right: 19.w,
            top: 35.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title
                  Expanded(
                    child: Text(
                      'Block "$contactName" ?',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 32.3.w,
                      height: 32.3.w,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/contact_cross.svg',
                          width: 17.w,
                          height: 17.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 34.h),
              // First paragraph
              Text(
                'The last 5 messages from this group will be forwarded to moneychat. no one in this group will be notified',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 37.h),
              // Second paragraph
              Text(
                'If you report and exit , your chat with this group will be deleted from this device only.',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 48.h),
              // Action button row
              Row(
                children: [
                  // Block button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      // Handle block action
                    },
                    child: Text(
                      'Block',
                      style: GoogleFonts.inter(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.brandRed,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Warning icon
                  SvgPicture.asset(
                    'assets/icons/social/contact_warning.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.brandRed,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportBottomSheet extends StatelessWidget {
  const _ReportBottomSheet({required this.contactName});

  final String contactName;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(23.r),
          topRight: Radius.circular(23.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 19.w,
            right: 19.w,
            top: 35.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title
                  Expanded(
                    child: Text(
                      'Report "$contactName" ?',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 32.3.w,
                      height: 32.3.w,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/contact_cross.svg',
                          width: 17.w,
                          height: 17.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 34.h),
              // First paragraph
              Text(
                'The last 5 messages from this group will be forwarded to moneychat. no one in this group will be notified',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 37.h),
              // Second paragraph
              Text(
                'If you report and exit , your chat with this group will be deleted from this device only.',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 48.h),
              // Action button row
              Row(
                children: [
                  // Report button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      // Handle report action
                    },
                    child: Text(
                      'Report',
                      style: GoogleFonts.inter(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.brandRed,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Warning icon
                  SvgPicture.asset(
                    'assets/icons/social/contact_warning.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.brandRed,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreateGroupBottomSheet extends StatefulWidget {
  const CreateGroupBottomSheet({super.key});

  @override
  State<CreateGroupBottomSheet> createState() => _CreateGroupBottomSheetState();
}

class _CreateGroupBottomSheetState extends State<CreateGroupBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedContactIds = {};
  final ScrollController _scrollController = ScrollController();

  // Mock data - in a real app, this would come from a provider/state
  final List<_GroupContactData> _frequentlyContacted = [
    _GroupContactData(
      id: '1',
      name: 'Mira Rosser',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '2',
      name: 'Lydia Kenter',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '3',
      name: 'Giana Bator',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
  ];

  final List<_GroupContactData> _allContacts = [
    _GroupContactData(
      id: '4',
      name: 'Abram Korsgaard',
      subtitle: 'Urgent calls only',
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '5',
      name: 'Kaiya Rhiel Madsen',
      subtitle: 'Busy',
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '6',
      name: 'Erin Lipshutz',
      subtitle: 'Battery about to die',
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '7',
      name: 'Carla Dorwart',
      subtitle: 'Only messages',
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '8',
      name: 'Lindsey Baptista',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '9',
      name: 'Jakob Philips',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '10',
      name: 'Roger Franci',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '11',
      name: 'Emerson Geidt',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '12',
      name: 'Zain Culhane',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
    _GroupContactData(
      id: '13',
      name: 'Lindsey Dokidis',
      subtitle: "Heyy Man, It's been a while",
      avatar: 'assets/images/profile/profile_abhishek_raj.webp',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleContactSelection(String contactId) {
    setState(() {
      if (_selectedContactIds.contains(contactId)) {
        _selectedContactIds.remove(contactId);
      } else {
        _selectedContactIds.add(contactId);
        // Scroll to top to show selected contacts
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  void _removeSelectedContact(String contactId) {
    setState(() {
      _selectedContactIds.remove(contactId);
    });
  }

  List<_GroupContactData> get _selectedContacts {
    final allContacts = [..._frequentlyContacted, ..._allContacts];
    return allContacts
        .where((contact) => _selectedContactIds.contains(contact.id))
        .toList();
  }

  List<_GroupContactData> get _filteredFrequentlyContacted {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      return _frequentlyContacted;
    }
    return _frequentlyContacted
        .where(
          (contact) =>
              contact.name.toLowerCase().contains(query) ||
              (contact.subtitle != null &&
                  contact.subtitle!.toLowerCase().contains(query)),
        )
        .toList();
  }

  List<_GroupContactData> get _filteredAllContacts {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      return _allContacts;
    }
    return _allContacts
        .where(
          (contact) =>
              contact.name.toLowerCase().contains(query) ||
              (contact.subtitle != null &&
                  contact.subtitle!.toLowerCase().contains(query)),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.sh * 0.9,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.only(
                left: 18.w,
                right: 18.w,
                top: 29.h,
                bottom: 20.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Spacer to center the title
                  SizedBox(width: 30.w),
                  // Title
                  Expanded(
                    child: Text(
                      'Add new group',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF38383A),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/contact_cross.svg',
                          width: 12.75.w,
                          height: 12.75.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Search bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Container(
                height: 52.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search name or number',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF696969),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 19.w,
                      vertical: 13.h,
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 19.w),
                      child: Icon(
                        Icons.search,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            // Selected contacts section
            if (_selectedContacts.isNotEmpty)
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 18.w),
                padding: EdgeInsets.symmetric(
                  horizontal: 13.5.w,
                  vertical: 12.h,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _selectedContacts.map((contact) {
                      return Padding(
                        padding: EdgeInsets.only(right: 10.w),
                        child: _SelectedContactChip(
                          contact: contact,
                          onRemove: () => _removeSelectedContact(contact.id),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            if (_selectedContacts.isNotEmpty) SizedBox(height: 14.h),
            // Contacts list
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Frequently contacted section
                    if (_filteredFrequentlyContacted.isNotEmpty) ...[
                      Text(
                        'Frequently contacted',
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      _GroupContactList(
                        contacts: _filteredFrequentlyContacted,
                        selectedContactIds: _selectedContactIds,
                        onContactTap: _toggleContactSelection,
                      ),
                      SizedBox(height: 30.h),
                    ],
                    // All contacts section
                    if (_filteredAllContacts.isNotEmpty) ...[
                      Text(
                        'All contacts',
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      _GroupContactList(
                        contacts: _filteredAllContacts,
                        selectedContactIds: _selectedContactIds,
                        onContactTap: _toggleContactSelection,
                      ),
                    ],
                    SizedBox(height: 100.h), // Space for bottom button
                  ],
                ),
              ),
            ),
            // Next button
            Padding(
              padding: EdgeInsets.only(left: 18.w, right: 18.w, bottom: 19.h),
              child: GestureDetector(
                onTap: () {
                  // Show add new group bottom sheet with selected contacts
                  Navigator.of(context).pop();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (context) => _AddNewGroupBottomSheet(
                      selectedContacts: _selectedContacts,
                    ),
                  );
                },
                child: Container(
                  width: 354.w,
                  height: 51.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Text(
                      'Next',
                      style: GoogleFonts.inter(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddNewGroupBottomSheet extends StatefulWidget {
  const _AddNewGroupBottomSheet({required this.selectedContacts});

  final List<_GroupContactData> selectedContacts;

  @override
  State<_AddNewGroupBottomSheet> createState() =>
      _AddNewGroupBottomSheetState();
}

class _AddNewGroupBottomSheetState extends State<_AddNewGroupBottomSheet> {
  final TextEditingController _groupNameController = TextEditingController();
  String _disappearingMessageDuration = 'Off';
  final List<String> _memberIds = [];

  @override
  void initState() {
    super.initState();
    _memberIds.addAll(widget.selectedContacts.map((c) => c.id));
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  void _showDisappearingMessagesBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _DisappearingMessagesBottomSheet(
        selectedDuration: _disappearingMessageDuration,
        onDurationSelected: (duration) {
          setState(() {
            _disappearingMessageDuration = duration;
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showGroupPermissionsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _GroupPermissionsBottomSheet(),
    );
  }

  void _removeMember(String memberId) {
    setState(() {
      _memberIds.remove(memberId);
    });
  }

  List<_GroupContactData> get _members {
    return widget.selectedContacts
        .where((contact) => _memberIds.contains(contact.id))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with title and dismiss button
            Padding(
              padding: EdgeInsets.only(left: 13.w, right: 13.w, top: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: 30.w),
                  Expanded(
                    child: Text(
                      'Add new group',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF38383A),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/contact_cross.svg',
                          width: 12.75.w,
                          height: 12.75.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30.h),
            // Group name input field
            Container(
              width: 354.w,
              height: 92.h,
              margin: EdgeInsets.symmetric(horizontal: 18.w),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  SizedBox(width: 18.w),
                  // Avatar with camera icon
                  GestureDetector(
                    onTap: () {
                      // Handle camera tap
                    },
                    child: Container(
                      width: 60.w,
                      height: 60.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF38383A),
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 18.w),
                  // Group name input
                  Expanded(
                    child: TextField(
                      controller: _groupNameController,
                      style: GoogleFonts.inter(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        height: 1.4,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Group name (optional)',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.5),
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                        border: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(right: 10.w),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 20.w,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        prefixIconConstraints: BoxConstraints(
                          minWidth: 20.w,
                          minHeight: 20.w,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 18.w),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            // Settings section
            Container(
              width: 354.w,
              margin: EdgeInsets.symmetric(horizontal: 18.w),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Disappearing messages row
                  GestureDetector(
                    onTap: _showDisappearingMessagesBottomSheet,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 19.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Disappearing messages',
                            style: GoogleFonts.inter(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                _disappearingMessageDuration,
                                style: GoogleFonts.inter(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 18.w,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Divider
                  Container(
                    height: 1.h,
                    margin: EdgeInsets.symmetric(horizontal: 19.w),
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  // Group permissions row
                  GestureDetector(
                    onTap: _showGroupPermissionsBottomSheet,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 19.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Group permissions',
                            style: GoogleFonts.inter(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 18.w,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            // Members section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Members: ${_members.length}',
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _members.map((member) {
                        return Padding(
                          padding: EdgeInsets.only(right: 30.w),
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  Container(
                                    width: 60.w,
                                    height: 60.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      image: DecorationImage(
                                        image: AssetImage(member.avatar),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () => _removeMember(member.id),
                                      child: Container(
                                        width: 18.w,
                                        height: 18.w,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: 12.w,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                member.name.split(' ').first,
                                style: GoogleFonts.inter(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            // Create button
            Padding(
              padding: EdgeInsets.only(left: 18.w, right: 18.w, bottom: 16.h),
              child: GestureDetector(
                onTap: () {
                  // Show success dialog
                  showDialog(
                    context: context,
                    barrierColor: Colors.black.withValues(alpha: 0.5),
                    barrierDismissible: false,
                    builder: (context) => const _GroupCreatedSuccessDialog(),
                  );
                  // Close dialog and bottom sheet after 3 seconds, then navigate to social main navigation with index 2
                  Future.delayed(const Duration(seconds: 3), () {
                    if (context.mounted) {
                      Navigator.of(context).pop(); // Close dialog
                      Navigator.of(context).pop(); // Close bottom sheet
                      // Navigate to social main navigation page with index 2 (messages tab)
                      context.go('${AppRoutes.socialNavigation}?index=1');
                    }
                  });
                },
                child: Container(
                  width: 354.w,
                  height: 51.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Text(
                      'Create',
                      style: GoogleFonts.inter(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupContactData {
  const _GroupContactData({
    required this.id,
    required this.name,
    this.subtitle,
    required this.avatar,
  });

  final String id;
  final String name;
  final String? subtitle;
  final String avatar;
}

class _SelectedContactChip extends StatelessWidget {
  const _SelectedContactChip({required this.contact, required this.onRemove});

  final _GroupContactData contact;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 51.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar with close button overlay
          SizedBox(
            width: 51.w,
            height: 51.w,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Avatar
                Container(
                  width: 51.w,
                  height: 51.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      contact.avatar,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.withValues(alpha: 0.3),
                          child: Icon(
                            Icons.person,
                            size: 25.w,
                            color: Colors.white,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Close button positioned at top-right
                Positioned(
                  top: -4.h,
                  right: -4.w,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF111111),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/contact_cross.svg',
                          width: 8.w,
                          height: 8.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            contact.name.split(' ').first,
            style: GoogleFonts.inter(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GroupContactList extends StatelessWidget {
  const _GroupContactList({
    required this.contacts,
    required this.selectedContactIds,
    required this.onContactTap,
  });

  final List<_GroupContactData> contacts;
  final Set<String> selectedContactIds;
  final ValueChanged<String> onContactTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < contacts.length; i++) ...[
          _GroupContactItem(
            contact: contacts[i],
            isSelected: selectedContactIds.contains(contacts[i].id),
            onTap: () => onContactTap(contacts[i].id),
          ),
          if (i < contacts.length - 1)
            Container(
              height: 1.h,
              margin: EdgeInsets.symmetric(horizontal: 0),
              color: Colors.white.withValues(alpha: 0.3),
            ),
        ],
      ],
    );
  }
}

class _GroupContactItem extends StatelessWidget {
  const _GroupContactItem({
    required this.contact,
    required this.isSelected,
    required this.onTap,
  });

  final _GroupContactData contact;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              child: ClipOval(
                child: Image.asset(
                  contact.avatar,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.withValues(alpha: 0.3),
                      child: Icon(
                        Icons.person,
                        size: 30.w,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  if (contact.subtitle != null) ...[
                    SizedBox(height: 10.h),
                    Text(
                      contact.subtitle!,
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6A6C6B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 10.w),
            // Checkbox
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: 18.w,
                height: 18.w,
                decoration: BoxDecoration(
                  color: isSelected ? null : Colors.transparent,
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                        )
                      : null,
                  border: isSelected
                      ? null
                      : Border.all(color: const Color(0xFFFF467E), width: 1.w),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: isSelected
                    ? Icon(Icons.check, size: 12.w, color: Colors.white)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupCreatedSuccessDialog extends StatelessWidget {
  const _GroupCreatedSuccessDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Container(
        width: 300.w,
        height: 200.h,
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Checkmark icon
            SizedBox(
              child: Image.asset(
                'assets/images/dialogs/creator_success_check_3d.png',
                width: 150.w,
                height: 150.w,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to a checkmark icon if image fails to load
                  return Container(
                    width: 150.w,
                    height: 150.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      size: 100.w,
                      color: const Color(0xFF4CAF50),
                    ),
                  );
                },
              ),
            ),
            // Success message
            Text(
              'You has been successfully created a new group.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.0,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    offset: Offset(0, 4.h),
                    blurRadius: 4.r,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class _GroupPermissionsBottomSheet extends StatefulWidget {
  const _GroupPermissionsBottomSheet();

  @override
  State<_GroupPermissionsBottomSheet> createState() =>
      _GroupPermissionsBottomSheetState();
}

class _GroupPermissionsBottomSheetState
    extends State<_GroupPermissionsBottomSheet> {
  bool _editGroupSettings = true;
  bool _sendNewMessages = true;
  bool _addOtherMembers = true;
  bool _inviteViaLink = false;
  bool _approveNewMembers = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              left: 0,
              right: 0,
              top: 14.h,
              bottom: 20.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with title and dismiss button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 13.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(width: 30.w),
                      Expanded(
                        child: Text(
                          'Group permissions',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 30.w,
                          height: 30.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF38383A),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/icons/social/contact_cross.svg',
                              width: 12.75.w,
                              height: 12.75.w,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30.h),
                // Members can section
                Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: Text(
                    'Members can',
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                // Members can permissions container
                Container(
                  width: 367.w,
                  margin: EdgeInsets.symmetric(horizontal: 12.w),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF353536),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit group settings
                      _PermissionItem(
                        iconPath:
                            'assets/icons/social/group_permissions_edit.svg',
                        title: 'Edit group settings',
                        description:
                            'This includes the group name, icon, description, disappearing message timer, advanced chat privacy, and the ability to pin, keep or unkeep messages',
                        value: _editGroupSettings,
                        onChanged: (value) {
                          setState(() {
                            _editGroupSettings = value;
                          });
                        },
                      ),
                      // Divider
                      Container(
                        height: 1.h,
                        margin: EdgeInsets.symmetric(horizontal: 18.5.w),
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      SizedBox(height: 20.h),
                      // Send new messages
                      _PermissionItem(
                        iconPath:
                            'assets/icons/social/group_permissions_message.svg',
                        title: 'Send new messages',
                        value: _sendNewMessages,
                        onChanged: (value) {
                          setState(() {
                            _sendNewMessages = value;
                          });
                        },
                      ),
                      // Divider
                      Container(
                        height: 1.h,
                        margin: EdgeInsets.symmetric(horizontal: 18.5.w),
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      SizedBox(height: 20.h),
                      // Add other members
                      _PermissionItem(
                        iconPath:
                            'assets/icons/social/group_permissions_user_add.svg',
                        title: 'Add other members',
                        value: _addOtherMembers,
                        onChanged: (value) {
                          setState(() {
                            _addOtherMembers = value;
                          });
                        },
                      ),
                      // Divider
                      Container(
                        height: 1.h,
                        margin: EdgeInsets.symmetric(horizontal: 18.5.w),
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      SizedBox(height: 20.h),
                      // Invite via link or QR code
                      _PermissionItem(
                        iconPath:
                            'assets/icons/social/group_permissions_link.svg',
                        title: 'Invite via link or QR code',
                        value: _inviteViaLink,
                        onChanged: (value) {
                          setState(() {
                            _inviteViaLink = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                // Info text
                Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: Text(
                    'Turning off these settings means that only group admins can perform this action.',
                    style: GoogleFonts.inter(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                // Admin can section
                Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: Text(
                    'Admin can',
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                // Admin can permissions container
                Container(
                  width: 367.w,
                  margin: EdgeInsets.symmetric(horizontal: 12.w),
                  padding: EdgeInsets.symmetric(vertical: 17.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF353536),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: _PermissionItem(
                    iconPath:
                        'assets/icons/social/group_permissions_user_cog.svg',
                    title: 'Approve new members',
                    value: _approveNewMembers,
                    onChanged: (value) {
                      setState(() {
                        _approveNewMembers = value;
                      });
                    },
                  ),
                ),
                SizedBox(height: 20.h),
                // Info text
                Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: Text(
                    'When turned on, admins approve anyone who wants to join this group.',
                    style: GoogleFonts.inter(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionItem extends StatelessWidget {
  const _PermissionItem({
    required this.iconPath,
    required this.title,
    this.description,
    required this.value,
    required this.onChanged,
  });

  final String iconPath;
  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.5.w),
      child: Row(
        children: [
          SvgPicture.asset(
            iconPath,
            width: 20.w,
            height: 20.w,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          SizedBox(width: 18.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
                if (description != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    description!,
                    style: GoogleFonts.inter(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.promotionGreen,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFF4F4F4F),
          ),
        ],
      ),
    );
  }
}
