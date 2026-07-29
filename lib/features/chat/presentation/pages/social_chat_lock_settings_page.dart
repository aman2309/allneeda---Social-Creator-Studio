import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Callback for secret code state changes
typedef SecretCodeChanged = void Function(bool enabled, String secretCode);

/// Chat lock settings page for managing chat lock preferences
class SocialChatLockSettingsPage extends StatefulWidget {
  const SocialChatLockSettingsPage({super.key});

  @override
  State<SocialChatLockSettingsPage> createState() =>
      _SocialChatLockSettingsPageState();
}

class _SocialChatLockSettingsPageState
    extends State<SocialChatLockSettingsPage> {
  bool _hideLockedChats = true;
  bool _secretCodeEnabled = false;
  String _secretCode = '';

  void _showSecretCodeBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _SecretCodeBottomSheet(
        enabled: _secretCodeEnabled,
        secretCode: _secretCode,
        onEnabledChanged: (enabled, secretCode) {
          setState(() {
            _secretCodeEnabled = enabled;
            _secretCode = secretCode;
          });
        },
      ),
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
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HideLockedChatsSection(
                      value: _hideLockedChats,
                      onChanged: (value) {
                        setState(() {
                          _hideLockedChats = value;
                        });
                      },
                    ),
                    SizedBox(height: 20.h),
                    _SecretCodeSection(
                      enabled: _secretCodeEnabled,
                      onTap: () {
                        _showSecretCodeBottomSheet(context);
                      },
                    ),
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
          Expanded(
            child: Text(
              'Chat lock settings',
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            width: 40.w,
          ), // Balance for centering (same width as back button)
        ],
      ),
    );
  }
}

class _HideLockedChatsSection extends StatelessWidget {
  const _HideLockedChatsSection({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
                'Hide locked chats',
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
        ),
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.only(left: 0.5.w),
          child: Text(
            'Locked chats won\'t show on your chat list. To see them, enter your secret code into the search bar in your Chats tab.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6A6C6B),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _SecretCodeSection extends StatelessWidget {
  const _SecretCodeSection({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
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
                  'Secret code',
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
                      enabled ? 'On' : 'Off',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 18.w,
                      color: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.only(left: 0.5.w),
          child: Text(
            'Unlock your chats with a secret code instead of your device\'s passcode. You can also open them on some linked devices.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6A6C6B),
              height: 1.5,
            ),
          ),
        ),
      ],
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

class _SecretCodeBottomSheet extends StatefulWidget {
  const _SecretCodeBottomSheet({
    required this.enabled,
    required this.secretCode,
    required this.onEnabledChanged,
  });

  final bool enabled;
  final String secretCode;
  final SecretCodeChanged onEnabledChanged;

  @override
  State<_SecretCodeBottomSheet> createState() => _SecretCodeBottomSheetState();
}

class _SecretCodeBottomSheetState extends State<_SecretCodeBottomSheet> {
  late final TextEditingController _secretCodeController;

  @override
  void initState() {
    super.initState();
    _secretCodeController = TextEditingController(text: widget.secretCode);
  }

  @override
  void dispose() {
    _secretCodeController.dispose();
    super.dispose();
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 14.h),
              // Header with title and close button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Spacer(),

                  Text(
                    'Change secret code',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  Spacer(),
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
                ],
              ),
              SizedBox(height: 15.h),
              // Description text
              Text(
                'A secret code lets you find locked chats in the search bar and open them on some linked devices.',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6A6C6B),
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16.h),
              // Secret code input field
              Container(
                height: 58.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20.5.w),
                child: Center(
                  child: TextField(
                    controller: _secretCodeController,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Secret code',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.5),
                        letterSpacing: 0.2,
                        height: 1.4,
                      ),
                      border: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              // Hint text
              Text(
                'Use a word or emoji, but make it memorable.',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6A6C6B),
                  height: 1.5,
                ),
              ),
              if (widget.enabled) ...[
                SizedBox(height: 16.h),
                // Turned off button - only show when enabled
                InkWell(
                  onTap: () {
                    widget.onEnabledChanged(false, '');
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    height: 58.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF353536),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 18.5.w),
                    child: Center(
                      child: Text(
                        'Turned off',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.brandRed,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 20.h),
              // Next button with gradient
              Center(
                child: Container(
                  width: 172.w,
                  height: 51.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        final secretCode = _secretCodeController.text.trim();
                        // Enable secret code if there's text entered
                        if (secretCode.isNotEmpty) {
                          widget.onEnabledChanged(true, secretCode);
                        }
                        Navigator.of(context).pop();
                      },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Center(
                        child: Text(
                          'Next',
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
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
