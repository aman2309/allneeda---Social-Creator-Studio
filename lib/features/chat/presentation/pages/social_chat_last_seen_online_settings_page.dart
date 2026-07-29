import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/contacts_except_bottom_sheet.dart';

/// Last seen & online settings page for social chat privacy
class SocialChatLastSeenOnlineSettingsPage extends StatefulWidget {
  const SocialChatLastSeenOnlineSettingsPage({super.key});

  @override
  State<SocialChatLastSeenOnlineSettingsPage> createState() =>
      _SocialChatLastSeenOnlineSettingsPageState();
}

class _SocialChatLastSeenOnlineSettingsPageState
    extends State<SocialChatLastSeenOnlineSettingsPage> {
  String _selectedLastSeen = 'Nobody';
  String _selectedOnline = 'Same as last seen';
  List<String> _excludedContactIds = [];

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
                    Text(
                      'Confirm current number',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    _PrivacyOptionsList(
                      selectedOption: _selectedLastSeen,
                      onOptionSelected: (option) {
                        setState(() {
                          _selectedLastSeen = option;
                        });
                      },
                      options: [
                        _PrivacyOption(label: 'Everyone', value: 'Everyone'),
                        _PrivacyOption(
                          label: 'My contacts',
                          value: 'My contacts',
                        ),
                        _PrivacyOption(
                          label: 'My contacts except...',
                          value: 'My contacts except...',
                          hasArrow: true,
                          onTap: () async {
                            final result = await ContactsExceptBottomSheet.show(
                              context,
                              initialSelectedContacts: _excludedContactIds,
                            );
                            if (result != null && mounted) {
                              setState(() {
                                _excludedContactIds = result;
                                if (result.isNotEmpty) {
                                  _selectedLastSeen = 'My contacts except...';
                                }
                              });
                            }
                          },
                        ),
                        _PrivacyOption(label: 'Nobody', value: 'Nobody'),
                      ],
                    ),
                    SizedBox(height: 28.h),
                    Text(
                      'Who can see when I\'m online',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    _PrivacyOptionsList(
                      selectedOption: _selectedOnline,
                      onOptionSelected: (option) {
                        setState(() {
                          _selectedOnline = option;
                        });
                      },
                      options: [
                        _PrivacyOption(label: 'Everyone', value: 'Everyone'),
                        _PrivacyOption(
                          label: 'Same as last seen',
                          value: 'Same as last seen',
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Padding(
                      padding: EdgeInsets.only(left: 4.w),
                      child: Text(
                        'If you don\'t share your last seen and online, you won\'t be able to see other people\'s last seen and online.',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF969696),
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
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
            'Last seen & online',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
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

class _PrivacyOptionsList extends StatelessWidget {
  const _PrivacyOptionsList({
    required this.selectedOption,
    required this.onOptionSelected,
    required this.options,
  });

  final String selectedOption;
  final ValueChanged<String> onOptionSelected;
  final List<_PrivacyOption> options;

  @override
  Widget build(BuildContext context) {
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
                  fontSize: 16.sp,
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
              Icon(Icons.check, size: 24.w, color: const Color(0xFF00B545)),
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
