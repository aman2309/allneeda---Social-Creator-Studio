import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Chat backup page
class SocialChatBackupPage extends StatefulWidget {
  const SocialChatBackupPage({super.key});

  @override
  State<SocialChatBackupPage> createState() => _SocialChatBackupPageState();
}

class _SocialChatBackupPageState extends State<SocialChatBackupPage> {
  bool _includeVideos = true;
  String _backupFrequency = 'Daily';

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
                    _BackupInfoCard(
                      onBackupNow: () {
                        // TODO: Implement backup now functionality
                      },
                    ),
                    SizedBox(height: 16.h),
                    _SettingsItem(
                      label: 'Chat Backup',
                      value: _backupFrequency,
                      onTap: () {
                        _showBackupFrequencyBottomSheet(context);
                      },
                    ),
                    SizedBox(height: 8.h),
                    _SettingsItemWithToggle(
                      label: 'Include Videos',
                      value: _includeVideos,
                      onChanged: (value) {
                        setState(() {
                          _includeVideos = value;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    _DescriptionText(
                      text:
                          'To avoid excessive data charges, connect your phone to Wi-Fi or disable cellular data for iCloud : iPhone Settings > Cellular > iCloud Drive > OFF',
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

  void _showBackupFrequencyBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _BackupFrequencyBottomSheet(
        currentFrequency: _backupFrequency,
        onFrequencySelected: (frequency) {
          setState(() {
            _backupFrequency = frequency;
          });
          Navigator.of(context).pop();
        },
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
          Expanded(
            child: Text(
              'Chat Backup',
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _BackupInfoCard extends StatelessWidget {
  const _BackupInfoCard({required this.onBackupNow});

  final VoidCallback onBackupNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 82.w,
                height: 82.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.asset(
                    'assets/images/social/chat_backup_icon.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Backup : DD/MM/YYYY',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Total Size :  75 GB',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            'Back up your chat history and media to Drive so if you lose your phone or switch to a new one, your chat history is safe. You can restore your chat history and media when you reinstall Moneychat',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6A6C6B),
              height: 1.5,
            ),
          ),
          SizedBox(height: 16.h),
          _BackupNowButton(onTap: onBackupNow),
        ],
      ),
    );
  }
}

class _BackupNowButton extends StatelessWidget {
  const _BackupNowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 50.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(6.r),
        ),
        alignment: Alignment.center,
        child: Text(
          'BACKUP NOW',
          style: AppTypography.bodyLarge.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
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
            Row(
              children: [
                Text(
                  value,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
                SizedBox(width: 8.w),
                SvgPicture.asset(
                  'assets/icons/social/chat_backup_arrow.svg',
                  width: 18.w,
                  height: 18.h,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ],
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

class _BackupFrequencyBottomSheet extends StatelessWidget {
  const _BackupFrequencyBottomSheet({
    required this.currentFrequency,
    required this.onFrequencySelected,
  });

  final String currentFrequency;
  final ValueChanged<String> onFrequencySelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BottomSheetHeader(onClose: () => Navigator.of(context).pop()),
          _FrequencyOptionsList(
            currentFrequency: currentFrequency,
            onFrequencySelected: onFrequencySelected,
          ),
          SizedBox(height: 16.h),
          _DisclaimerSection(),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

class _BottomSheetHeader extends StatelessWidget {
  const _BottomSheetHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 14.h, 13.w, 29.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Auto Backup',
              textAlign: TextAlign.center,
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 30.w,
              height: 30.h,
              decoration: BoxDecoration(
                color: const Color(0xFF38383A),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/social/chat_backup_close.svg',
                  width: 12.75.w,
                  height: 12.75.h,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FrequencyOptionsList extends StatelessWidget {
  const _FrequencyOptionsList({
    required this.currentFrequency,
    required this.onFrequencySelected,
  });

  final String currentFrequency;
  final ValueChanged<String> onFrequencySelected;

  @override
  Widget build(BuildContext context) {
    final frequencies = ['Daily', 'Weekly', 'Monthly', 'Off'];

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          for (int i = 0; i < frequencies.length; i++) ...[
            _FrequencyOption(
              label: frequencies[i],
              isSelected: currentFrequency == frequencies[i],
              onTap: () => onFrequencySelected(frequencies[i]),
            ),
            if (i < frequencies.length - 1)
              Container(
                height: 1.h,
                margin: EdgeInsets.symmetric(horizontal: 19.w),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
              ),
          ],
        ],
      ),
    );
  }
}

class _FrequencyOption extends StatelessWidget {
  const _FrequencyOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44.h,
        padding: EdgeInsets.symmetric(horizontal: 19.w),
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
            if (isSelected)
              SvgPicture.asset(
                'assets/icons/social/chat_backup_check.svg',
                width: 24.w,
                height: 24.h,
              ),
          ],
        ),
      ),
    );
  }
}

class _DisclaimerSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        'To avoid excessive data charges, connect your phone to Wi-Fi or disable cellular data for iCloud : iPhone Settings > Cellular > iCloud Drive > OFF',
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.5),
          letterSpacing: 0.2,
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
