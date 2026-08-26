import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/contacts_except_bottom_sheet.dart';

/// Profile photo privacy settings page
class SocialProfilePhotoPrivacyPage extends StatefulWidget {
  const SocialProfilePhotoPrivacyPage({super.key});

  @override
  State<SocialProfilePhotoPrivacyPage> createState() =>
      _SocialProfilePhotoPrivacyPageState();
}

class _SocialProfilePhotoPrivacyPageState
    extends State<SocialProfilePhotoPrivacyPage> {
  String _selectedOption = 'Nobody';
  List<String> _excludedContactIds = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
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
                    Text(
                      'Who can see my profile photo',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    _PrivacyOptionsList(
                      selectedOption: _selectedOption,
                      excludedContactIds: _excludedContactIds,
                      onOptionSelected: (option) {
                        setState(() {
                          _selectedOption = option;
                        });
                      },
                      onContactsExceptTap: () async {
                        final result = await ContactsExceptBottomSheet.show(
                          context,
                          initialSelectedContacts: _excludedContactIds,
                        );
                        if (result != null && mounted) {
                          setState(() {
                            _excludedContactIds = result;
                            if (result.isNotEmpty) {
                              _selectedOption = 'My contacts except...';
                            }
                          });
                        }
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
                color: const Color(0xFF2A2A2A),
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
            'Profile photo',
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

class _PrivacyOptionsList extends StatelessWidget {
  const _PrivacyOptionsList({
    required this.selectedOption,
    required this.onOptionSelected,
    required this.excludedContactIds,
    required this.onContactsExceptTap,
  });

  final String selectedOption;
  final ValueChanged<String> onOptionSelected;
  final List<String> excludedContactIds;
  final VoidCallback onContactsExceptTap;

  @override
  Widget build(BuildContext context) {
    final options = [
      _PrivacyOption(label: 'Everyone', value: 'Everyone'),
      _PrivacyOption(label: 'My contacts', value: 'My contacts'),
      _PrivacyOption(
        label: 'My contacts except...',
        value: 'My contacts except...',
        hasArrow: true,
        onTap: onContactsExceptTap,
      ),
      _PrivacyOption(label: 'Nobody', value: 'Nobody'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          for (int i = 0; i < options.length; i++) ...[
            _PrivacyOptionItem(
              option: options[i],
              isSelected: selectedOption == options[i].value,
              onTap: () {
                if (options[i].hasArrow && options[i].onTap != null) {
                  options[i].onTap?.call();
                } else {
                  onOptionSelected(options[i].value);
                }
              },
            ),
            if (i < options.length - 1) _Divider(),
          ],
        ],
      ),
    );
  }
}

class _PrivacyOption {
  const _PrivacyOption({
    required this.label,
    required this.value,
    this.hasArrow = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool hasArrow;
  final VoidCallback? onTap;
}

class _PrivacyOptionItem extends StatelessWidget {
  const _PrivacyOptionItem({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _PrivacyOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.64.w, vertical: 13.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ),
            if (option.hasArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18.w,
                color: Colors.white,
              )
            else if (isSelected)
              SvgPicture.asset(
                'assets/icons/social/profile_photo_check_tick.svg',
                width: 24.w,
                height: 24.w,
              ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.h,
      margin: EdgeInsets.symmetric(horizontal: 12.64.w),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1)),
    );
  }
}
