import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Social chat notification settings page
class SocialChatNotificationSettingsPage extends StatefulWidget {
  const SocialChatNotificationSettingsPage({super.key});

  @override
  State<SocialChatNotificationSettingsPage> createState() =>
      _SocialChatNotificationSettingsPageState();
}

class _SocialChatNotificationSettingsPageState
    extends State<SocialChatNotificationSettingsPage> {
  bool _messageNotificationsEnabled = true;
  bool _messageReactionsEnabled = true;
  bool _groupNotificationsEnabled = true;
  bool _groupReactionsEnabled = true;
  bool _groupShowPreviewEnabled = true;
  String _selectedAlertTone = 'NOTE ( Default )';

  Future<void> _showSoundBottomSheet() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _SoundSelectionBottomSheet(initialTone: _selectedAlertTone);
      },
    );

    if (result != null && mounted) {
      setState(() {
        _selectedAlertTone = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _Header(),
            SizedBox(height: 12.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    Text(
                      'Message Notifications',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.475,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _NotificationToggleCard(
                      title: 'Show Notifications',
                      value: _messageNotificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _messageNotificationsEnabled = value;
                        });
                      },
                    ),
                    SizedBox(height: 10.h),
                    _NotificationSoundCard(
                      selectedTone: _selectedAlertTone,
                      onTap: _showSoundBottomSheet,
                    ),
                    SizedBox(height: 10.h),
                    _NotificationToggleCard(
                      title: 'Reaction Notifications',
                      value: _messageReactionsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _messageReactionsEnabled = value;
                        });
                      },
                    ),
                    SizedBox(height: 28.h),
                    Text(
                      'Group Notifications',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.475,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _NotificationToggleCard(
                      title: 'Show Notifications',
                      value: _groupNotificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _groupNotificationsEnabled = value;
                        });
                      },
                    ),
                    SizedBox(height: 10.h),
                    _NotificationSoundCard(
                      selectedTone: _selectedAlertTone,
                      onTap: _showSoundBottomSheet,
                    ),
                    SizedBox(height: 10.h),
                    _NotificationToggleCard(
                      title: 'Reaction Notifications',
                      value: _groupReactionsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _groupReactionsEnabled = value;
                        });
                      },
                    ),
                    SizedBox(height: 10.h),
                    _NotificationToggleCard(
                      title: 'Show Preview',
                      value: _groupShowPreviewEnabled,
                      onChanged: (value) {
                        setState(() {
                          _groupShowPreviewEnabled = value;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Preview message text inside new message notifications.',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        color: Colors.white.withOpacity(0.6),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Reset all notification settings, including custom notification settings for your chats.',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.6),
                        height: 1.415,
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 24.h),
              child: SizedBox(
                width: double.infinity,
                height: 51.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ),
                  ),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed: () {
                      // TODO: Connect reset behaviour when backend is available
                    },
                    child: Text(
                      'Reset Notification Settings',
                      style: AppTypography.bodyMedium.copyWith(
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

class _Header extends StatelessWidget {
  const _Header();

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
            'Notifications',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationToggleCard extends StatelessWidget {
  const _NotificationToggleCard({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.5.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.4,
              ),
            ),
          ),
          _NotificationToggleSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _NotificationSoundCard extends StatelessWidget {
  const _NotificationSoundCard({
    required this.selectedTone,
    required this.onTap,
  });

  final String selectedTone;
  final VoidCallback onTap;

  String _formatToneDisplay(String tone) {
    if (tone.contains('(')) {
      final parts = tone.split('(');
      if (parts.isNotEmpty) {
        return parts[0].trim();
      }
    }
    return tone;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 62.h,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.5.w),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Sound',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
            Text(
              _formatToneDisplay(selectedTone),
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16.w,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationToggleSwitch extends StatelessWidget {
  const _NotificationToggleSwitch({
    required this.value,
    required this.onChanged,
  });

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
          color: const Color(0xFF4F4F4F),
          borderRadius: BorderRadius.circular(60.r),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 32.w : 2.w,
              top: 1.h,
              child: Container(
                width: 28.w,
                height: 28.w,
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

class _SoundSelectionBottomSheet extends StatefulWidget {
  const _SoundSelectionBottomSheet({required this.initialTone});

  final String initialTone;

  @override
  State<_SoundSelectionBottomSheet> createState() =>
      _SoundSelectionBottomSheetState();
}

class _SoundSelectionBottomSheetState
    extends State<_SoundSelectionBottomSheet> {
  late String _selectedTone;

  final List<String> _tones = [
    'NONE',
    'Aurora',
    'Bamboo',
    'NOTE ( Default )',
    'CHord',
    'Circles',
    'Complete',
    'Hello',
    'Input',
    'Keys',
  ];

  @override
  void initState() {
    super.initState();
    _selectedTone = widget.initialTone;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 24.h,
        bottom: 24.h + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Default Message Timer',
                    style: AppTypography.h3.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, size: 22.w, color: Colors.white),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Container(
              height: 1.h,
              width: double.infinity,
              color: Colors.white.withOpacity(0.3),
            ),
            SizedBox(height: 16.h),
            Text(
              'ALERT TONES',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF4A4A4A).withOpacity(0.9),
                    const Color(0xFF111111),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _tones.length,
                  separatorBuilder: (_, __) => Container(
                    height: 1.h,
                    color: Colors.white.withOpacity(0.12),
                  ),
                  itemBuilder: (context, index) {
                    final tone = _tones[index];
                    final isSelected = tone == _selectedTone;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedTone = tone;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 14.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                tone,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check,
                                size: 18.w,
                                color: const Color(0xFF00B545),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.r),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardOrange,
                    ],
                  ),
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(_selectedTone);
                  },
                  child: Text(
                    'SAVE CHANGES',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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
