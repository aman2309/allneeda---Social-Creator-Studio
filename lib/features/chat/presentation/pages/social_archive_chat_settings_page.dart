import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Archive chat settings page
class SocialArchiveChatSettingsPage extends StatefulWidget {
  const SocialArchiveChatSettingsPage({super.key});

  @override
  State<SocialArchiveChatSettingsPage> createState() =>
      _SocialArchiveChatSettingsPageState();
}

class _SocialArchiveChatSettingsPageState
    extends State<SocialArchiveChatSettingsPage> {
  bool _saveToPhotos = true;
  bool _instantVideoMessages = true;
  bool _keepsChatsArchived = true;

  Future<void> _exportChat(BuildContext context) async {
    try {
      // TODO: Generate actual chat export data
      const chatExportText =
          'Chat Export\n\n[Chat messages will be exported here]';
      await Share.share(chatExportText, subject: 'Chat Export');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export chat: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showClearAllChatsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _ClearAllChatsBottomSheet(),
    );
  }

  void _showDeleteAllChatsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _DeleteAllChatsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SettingsItem(
                      label: 'Chat Wallpaper',
                      onTap: () {
                        context.push(AppRoutes.socialChatWallpaper);
                      },
                    ),
                    SizedBox(height: 8.h),
                    _SettingsItemWithToggle(
                      label: 'Save to Photos',
                      value: _saveToPhotos,
                      onChanged: (value) {
                        setState(() {
                          _saveToPhotos = value;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    _DescriptionText(
                      text:
                          'Automatically save photos and videos you receive to your Photos.',
                    ),
                    SizedBox(height: 8.h),
                    _SettingsItem(
                      label: 'Chat Backup',
                      onTap: () {
                        context.push(AppRoutes.socialChatBackup);
                      },
                    ),
                    SizedBox(height: 8.h),
                    _SettingsItem(
                      label: 'Export Chat',
                      onTap: () {
                        _exportChat(context);
                      },
                    ),
                    SizedBox(height: 8.h),
                    _SettingsItemWithToggle(
                      label: 'Instant Video Messages',
                      value: _instantVideoMessages,
                      onChanged: (value) {
                        setState(() {
                          _instantVideoMessages = value;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    _DescriptionText(
                      text:
                          'Lets you tap to switch between using voice and video messages',
                    ),
                    SizedBox(height: 8.h),
                    _SettingsItemWithToggle(
                      label: 'Keeps Chats Archived',
                      value: _keepsChatsArchived,
                      onChanged: (value) {
                        setState(() {
                          _keepsChatsArchived = value;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    _DescriptionText(
                      text:
                          'Archived chats will remain archived when you receive a new message',
                    ),
                    SizedBox(height: 8.h),
                    _TransferChatsSection(),
                    SizedBox(height: 8.h),
                    _ArchiveActionsSection(
                      onClearAllChats: () =>
                          _showClearAllChatsBottomSheet(context),
                      onDeleteAllChats: () =>
                          _showDeleteAllChatsBottomSheet(context),
                    ),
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
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Chats',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 58.h,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 12.5.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.2,
                height: 1.4,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18.w,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsItemWithToggle extends StatelessWidget {
  const _SettingsItemWithToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.5.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
          _ToggleSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ToggleSwitch extends StatelessWidget {
  const _ToggleSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 60.w,
        height: 30.h,
        decoration: BoxDecoration(
          color: value ? const Color(0xFF00B545) : const Color(0xFF6A6C6B),
          borderRadius: BorderRadius.circular(60.r),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 30.w : 0,
              right: value ? 0 : 30.w,
              top: 0,
              bottom: 0,
              child: Container(
                margin: EdgeInsets.all(1.w),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  const _DescriptionText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF6A6C6B),
          height: 1.5,
        ),
      ),
    );
  }
}

class _TransferChatsSection extends StatelessWidget {
  const _TransferChatsSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              context.push(
                AppRoutes.socialTransferChats,
                extra: 'Move chats to Android',
              );
            },
            child: Container(
              height: 46.h,
              padding: EdgeInsets.symmetric(horizontal: 13.5.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Move chats to Android',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF00B545),
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 13.5.w),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
          ),
          InkWell(
            onTap: () {
              context.push(
                AppRoutes.socialTransferChats,
                extra: 'Transfer chats to iPhone',
              );
            },
            child: Container(
              height: 46.h,
              padding: EdgeInsets.symmetric(horizontal: 13.5.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Transfer chats to iPhone',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF00B545),
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchiveActionsSection extends StatelessWidget {
  const _ArchiveActionsSection({
    required this.onClearAllChats,
    required this.onDeleteAllChats,
  });

  final VoidCallback onClearAllChats;
  final VoidCallback onDeleteAllChats;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              // TODO: Implement archive all chats
            },
            child: Container(
              height: 46.h,
              padding: EdgeInsets.symmetric(horizontal: 13.5.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Archive all chats',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF00B545),
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 13.5.w),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
          ),
          InkWell(
            onTap: onClearAllChats,
            child: Container(
              height: 46.h,
              padding: EdgeInsets.symmetric(horizontal: 13.5.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Clear all chats',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFCF2027),
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 13.5.w),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
          ),
          InkWell(
            onTap: onDeleteAllChats,
            child: Container(
              height: 46.h,
              padding: EdgeInsets.symmetric(horizontal: 13.5.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Delete all chats',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFCF2027),
                    letterSpacing: 0.4,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClearAllChatsBottomSheet extends StatelessWidget {
  const _ClearAllChatsBottomSheet();

  @override
  Widget build(BuildContext context) {
    // TODO: Get actual contact name from context or state
    const contactName = 'Jhonsmith';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(23.r),
          topRight: Radius.circular(23.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(19.w, 32.h, 19.w, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Clear "$contactName" All Chats ?',
                  style: AppTypography.h3.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Icon(Icons.close, color: Colors.white, size: 24.w),
              ),
            ],
          ),
          SizedBox(height: 34.h),
          Text(
            'This chat will be empty but will remain in your chat list.',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.5),
              height: 1.4,
            ),
          ),
          SizedBox(height: 122.h),
          InkWell(
            onTap: () {
              // TODO: Implement clear all chats action
              Navigator.of(context).pop();
            },
            child: Container(
              height: 32.h,
              padding: EdgeInsets.only(left: 19.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Clear All',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFFF0006),
                    ),
                  ),
                  Icon(
                    Icons.warning_amber_rounded,
                    color: const Color(0xFFFF0006),
                    size: 32.w,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }
}

class _DeleteAllChatsBottomSheet extends StatelessWidget {
  const _DeleteAllChatsBottomSheet();

  @override
  Widget build(BuildContext context) {
    // TODO: Get actual contact name from context or state
    const contactName = 'Jhonsmith';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(23.r),
          topRight: Radius.circular(23.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(19.w, 32.h, 19.w, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Delete "$contactName" All Chats ?',
                  style: AppTypography.h3.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Icon(Icons.close, color: Colors.white, size: 24.w),
              ),
            ],
          ),
          SizedBox(height: 34.h),
          Text(
            'All chats will be deleted.',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.5),
              height: 1.4,
            ),
          ),
          SizedBox(height: 122.h),
          InkWell(
            onTap: () {
              // TODO: Implement delete all chats action
              Navigator.of(context).pop();
            },
            child: Container(
              height: 32.h,
              padding: EdgeInsets.only(left: 19.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Delete All',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFFF0006),
                    ),
                  ),
                  Icon(
                    Icons.warning_amber_rounded,
                    color: const Color(0xFFFF0006),
                    size: 32.w,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }
}
