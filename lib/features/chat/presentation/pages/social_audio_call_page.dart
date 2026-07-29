import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import '../widgets/chat_profile_image.dart';
import 'social_call_args.dart';

class SocialAudioCallPage extends StatelessWidget {
  const SocialAudioCallPage({super.key, required this.args});

  final SocialCallPageArgs args;

  String get _avatar =>
      args.avatarAsset ?? 'assets/images/social/social_audio_call_avatar.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Stack(
              children: [
                _buildAvatar(),
                _buildContactName(),
                _buildTopButtons(context),
                _buildBottomControls(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(color: Colors.black),
        Positioned.fill(
          child: ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Colors.transparent,
              BlendMode.softLight,
            ),
            child: Image.asset(
              'assets/images/social/social_audio_call_background.png',
              fit: BoxFit.cover,
              repeat: ImageRepeat.repeat,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    return Positioned(
      left: 108.w,
      top: 0,
      bottom: 0,
      child: Center(
        child: Container(
          width: 174.w,
          height: 174.w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: ClipOval(
            child: ChatProfileImage(
              source: _avatar,
              displayName: args.contactName,
              width: 174.w,
              height: 174.w,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactName() {
    return Positioned(
      left: 0,
      right: 0,
      top: 0.h,
      child: Center(
        child: Text(
          args.contactName,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildTopButtons(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 18.w,
          top: 0.h,
          child: _TopButton(
            iconPath: 'assets/icons/social/social_call_close.png',
            onPressed: () => Navigator.of(context).pop(),
            fallbackIcon: Icons.close,
          ),
        ),
        Positioned(
          right: 18.w,
          top: 0.h,
          child: _TopButton(
            iconPath: 'assets/icons/social/social_call_add_user.png',
            onPressed: () => _showAddParticipantSheet(context),
            fallbackIcon: Icons.person_add,
          ),
        ),
      ],
    );
  }

  void _showAddParticipantSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _AddParticipantBottomSheet(),
    );
  }

  Widget _buildBottomControls(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 60.h,
      child: Center(
        child: Container(
          width: 301.w,
          height: 60.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ControlButton(
                iconPath: 'assets/icons/social/social_call_video.png',
                onPressed: () {
                  context.pushReplacement(
                    AppRoutes.socialVideoCall,
                    extra: args,
                  );
                  // context.push(AppRoutes.socialVideoCall, extra: args);
                },
                fallbackIcon: Icons.videocam_outlined,
              ),
              _ControlButton(
                iconPath: 'assets/icons/social/social_call_speaker.png',
                onPressed: () {},
                fallbackIcon: Icons.volume_up,
              ),
              _ControlButton(
                iconPath: 'assets/icons/social/social_call_mic_off.png',
                onPressed: () {},
                fallbackIcon: Icons.mic_off,
              ),
              _ControlButton(
                iconPath: 'assets/icons/social/social_call_end.png',
                onPressed: () => Navigator.of(context).pop(),
                fallbackIcon: Icons.call_end,
                backgroundColor: const Color(0xFFCF2027),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({
    required this.iconPath,
    required this.onPressed,
    required this.fallbackIcon,
  });

  final String iconPath;
  final VoidCallback onPressed;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Image.asset(
            iconPath,
            width: 24.w,
            height: 24.w,
            errorBuilder: (context, error, stackTrace) {
              return Icon(fallbackIcon, size: 24.w, color: Colors.white);
            },
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.iconPath,
    required this.onPressed,
    required this.fallbackIcon,
    this.backgroundColor,
  });

  final String iconPath;
  final VoidCallback onPressed;
  final IconData fallbackIcon;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Colors.white.withValues(alpha: 0.23);

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        child: Center(
          child: Image.asset(
            iconPath,
            width: 28.w,
            height: 28.w,
            color: Colors.white,
            errorBuilder: (context, error, stackTrace) {
              return Icon(fallbackIcon, size: 28.w, color: Colors.white);
            },
          ),
        ),
      ),
    );
  }
}

class _AddParticipantBottomSheet extends StatefulWidget {
  @override
  State<_AddParticipantBottomSheet> createState() =>
      _AddParticipantBottomSheetState();
}

class _AddParticipantBottomSheetState
    extends State<_AddParticipantBottomSheet> {
  final Set<int> _selectedContacts = {};

  final List<_ContactItem> _contacts = [
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: '11:45 AM',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: 'Yesterday',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: 'Yesterday',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: 'Yesterday',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: 'Yesterday',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: 'Yesterday',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _ContactItem(
      name: 'John Smith',
      message: 'Heyy Man, It\'s been a while',
      time: 'Yesterday',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 602.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Participant',
                  style: AppTypography.h4.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, color: Colors.white, size: 24.w),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              itemCount: _contacts.length,
              separatorBuilder: (context, index) => SizedBox(height: 14.h),
              itemBuilder: (context, index) {
                final contact = _contacts[index];
                final isSelected = _selectedContacts.contains(index);
                return _ContactListItem(
                  contact: contact,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedContacts.remove(index);
                      } else {
                        _selectedContacts.add(index);
                      }
                    });
                  },
                );
              },
            ),
          ),
          if (_selectedContacts.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(18.w),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffff467e),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                  ),
                  child: Text(
                    'Add ${_selectedContacts.length} Participant${_selectedContacts.length > 1 ? 's' : ''}',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

class _ContactItem {
  final String name;
  final String message;
  final String time;
  final String avatarPath;

  _ContactItem({
    required this.name,
    required this.message,
    required this.time,
    required this.avatarPath,
  });
}

class _ContactListItem extends StatelessWidget {
  const _ContactListItem({
    required this.contact,
    required this.isSelected,
    required this.onTap,
  });

  final _ContactItem contact;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: ClipOval(
                child: Image.asset(
                  contact.avatarPath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[800],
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
            SizedBox(width: 12.w),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.name,
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          contact.message,
                          style: GoogleFonts.poppins(
                            fontSize: 10.sp,
                            color: Color(0xff6a6c6b),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        contact.time,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff6a6c6b),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      GestureDetector(
                        onTap: onTap,
                        child: Container(
                          width: 18.w,
                          height: 18.w,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color(0xffff467e),
                              width: 1.w,
                            ),
                            borderRadius: BorderRadius.circular(4.r),
                            color: isSelected
                                ? Color(0xffff467e)
                                : Colors.transparent,
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check,
                                  size: 12.w,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        Container(
          height: 1.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xffff467e), Color(0xffff6b9d)],
            ),
          ),
        ),
      ],
    );
  }
}
