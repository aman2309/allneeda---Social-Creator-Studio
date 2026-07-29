import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/contacts_except_bottom_sheet.dart';

/// Groups privacy settings page (Who can add me to groups)
class SocialChatGroupPrivacySettingsPage extends StatefulWidget {
  const SocialChatGroupPrivacySettingsPage({super.key});

  @override
  State<SocialChatGroupPrivacySettingsPage> createState() =>
      _SocialChatGroupPrivacySettingsPageState();
}

class _SocialChatGroupPrivacySettingsPageState
    extends State<SocialChatGroupPrivacySettingsPage> {
  String _selectedOption = 'everyone';
  List<String> _excludedContactIds = [];

  void _onOptionSelected(String option) {
    setState(() {
      _selectedOption = option;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                      'Who can add me to groups',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _GroupsOptionsCard(
                      selectedOption: _selectedOption,
                      excludedContactIds: _excludedContactIds,
                      onOptionSelected: _onOptionSelected,
                      onContactsExceptTap: () async {
                        final result = await ContactsExceptBottomSheet.show(
                          context,
                          initialSelectedContacts: _excludedContactIds,
                        );
                        if (result != null && mounted) {
                          setState(() {
                            _excludedContactIds = result;
                            if (result.isNotEmpty) {
                              _selectedOption = 'contactsExcept';
                            }
                          });
                        }
                      },
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Lorem Ipsum is simply dummy text of the printing and typesetting industry.',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        color: const Color(0xFF969696),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.",
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        color: const Color(0xFF969696),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 32.h),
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
            'Groups',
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

class _GroupsOptionsCard extends StatelessWidget {
  const _GroupsOptionsCard({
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _GroupsOptionTile(
            label: 'Everyone',
            value: 'everyone',
            isSelected: selectedOption == 'everyone',
            onTap: () => onOptionSelected('everyone'),
          ),
          _Divider(),
          _GroupsOptionTile(
            label: 'My contacts',
            value: 'contacts',
            isSelected: selectedOption == 'contacts',
            onTap: () => onOptionSelected('contacts'),
          ),
          _Divider(),
          _GroupsOptionTile(
            label: 'My contacts except...',
            value: 'contactsExcept',
            isSelected: false,
            showArrow: true,
            onTap: onContactsExceptTap,
          ),
        ],
      ),
    );
  }
}

class _GroupsOptionTile extends StatelessWidget {
  const _GroupsOptionTile({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
    this.showArrow = false,
  });

  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showArrow;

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
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
            if (isSelected)
              SvgPicture.asset(
                'assets/icons/social/profile_photo_check_tick.svg',
                width: 20.w,
                height: 20.w,
              )
            else if (showArrow)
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

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.h,
      margin: EdgeInsets.symmetric(horizontal: 12.64.w),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1)),
    );
  }
}
