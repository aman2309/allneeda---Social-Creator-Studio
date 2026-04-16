import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_typography.dart';

/// Profile edit page for social chat settings
class SocialChatProfileEditPage extends StatefulWidget {
  const SocialChatProfileEditPage({super.key});

  @override
  State<SocialChatProfileEditPage> createState() =>
      _SocialChatProfileEditPageState();
}

class _SocialChatProfileEditPageState
    extends State<SocialChatProfileEditPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _aboutController;
  bool _isAboutExpanded = false;

  final List<String> _aboutOptions = [
    'Available',
    'Busy',
    'At work',
    'In a meeting',
    'Battery about to die',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'John Smith');
    _phoneController = TextEditingController(text: '78945 12369');
    _aboutController = TextEditingController(
      text: 'Status lorem ipsum sfsefs gfhgfj......',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 5.h),
                    _ProfilePictureSection(),
                    SizedBox(height: 20.h),
                    _NameField(controller: _nameController),
                    SizedBox(height: 20.h),
                    _PhoneNumberField(controller: _phoneController),
                    SizedBox(height: 20.h),
                    _AboutSection(
                      controller: _aboutController,
                      options: _aboutOptions,
                      isExpanded: _isAboutExpanded,
                      onHeaderTap: () {
                        setState(() {
                          _isAboutExpanded = !_isAboutExpanded;
                        });
                      },
                      onOptionTap: (value) {
                        setState(() {
                          _aboutController.text = value;
                          _isAboutExpanded = false;
                        });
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
            'Profile',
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

class _ProfilePictureSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            // TODO: Implement image picker
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100.r),
            child: Image.asset(
              'assets/images/profile/profile_edit_avatar.png',
              width: 100.w,
              height: 100.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 100.w,
                  height: 100.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    size: 50.w,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: 13.h),
        GestureDetector(
          onTap: () {
            // TODO: Implement image picker
          },
          child: Text(
            'Edit',
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Name',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 53.h,
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(16.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.75.w),
          child: TextField(
            controller: controller,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneNumberField extends StatelessWidget {
  const _PhoneNumberField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phone Number',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 53.h,
          decoration: BoxDecoration(
            color: const Color(0xFF353536),
            borderRadius: BorderRadius.circular(16.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.75.w),
          child: Row(
            children: [
              Text(
                '+1',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
              SizedBox(width: 12.5.w),
              Container(
                width: 1.w,
                height: 19.h,
                color: Colors.white.withOpacity(0.3),
              ),
              SizedBox(width: 12.5.w),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({
    required this.controller,
    required this.options,
    required this.isExpanded,
    required this.onHeaderTap,
    required this.onOptionTap,
  });

  final TextEditingController controller;
  final List<String> options;
  final bool isExpanded;
  final VoidCallback onHeaderTap;
  final ValueChanged<String> onOptionTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            letterSpacing: 0.2,
            height: 1.4,
          ),
        ),
        SizedBox(height: 12.h),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onHeaderTap,
              child: Container(
                height: 53.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: isExpanded
                      ? BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        )
                      : BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.75.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.text,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.arrow_forward_ios_rounded,
                      size: isExpanded ? 18.w : 9.73.w,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded)
              Container(
                width: 1.sw,
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16.r),
                    bottomRight: Radius.circular(16.r),
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.75.w,
                  vertical: 12.h,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: options
                      .map(
                        (option) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child: GestureDetector(
                            onTap: () => onOptionTap(option),
                            child: Text(
                              option,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: 0.2,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

