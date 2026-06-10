import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../localization/app_localizations.dart';
import '../../../../themes/app_typography.dart';
import 'social_call_args.dart';

class SocialVideoCallPage extends StatefulWidget {
  const SocialVideoCallPage({super.key, required this.args});

  final SocialCallPageArgs args;

  @override
  State<SocialVideoCallPage> createState() => _SocialVideoCallPageState();
}

class _SocialVideoCallPageState extends State<SocialVideoCallPage> {
  bool _isPipMode = true;

  String get _mainBackground =>
      widget.args.backgroundAsset ??
      widget.args.avatarAsset ??
      'assets/images/social/social_video_call_main.png';

  String get _pipBackground =>
      widget.args.avatarAsset ??
      'assets/images/social/social_video_call_pip.png';

  void _togglePipMode() {
    setState(() {
      _isPipMode = !_isPipMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Color(0xff111111),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              _isPipMode ? _mainBackground : _pipBackground,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xff111111),
                  child: Center(
                    child: Icon(
                      Icons.person,
                      color: Colors.white.withOpacity(0.3),
                      size: 100.w,
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isPipMode)
            Positioned(
              left: 1.sw * 0.5 + 107.w - 70.w,
              top: 1.sh * 0.5 + 194.h - 100.h,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20.r),
                    child: Image.asset(
                      _pipBackground,
                      width: 140.w,
                      height: 200.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 140.w,
                          height: 200.h,
                          color: const Color(0xff111111),
                          child: Center(
                            child: Icon(
                              Icons.person,
                              color: Colors.white.withOpacity(0.3),
                              size: 50.w,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    left: 8.w,
                    top: 8.h,
                    child: GestureDetector(
                      onTap: _togglePipMode,
                      child: Container(
                        width: 27.w,
                        height: 27.w,
                        decoration: const BoxDecoration(
                          color: Color(0xff2a2a2a),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Transform.rotate(
                            angle: 3.14159,
                            child: Transform.scale(
                              scaleY: -1,
                              child: SvgPicture.asset(
                                'assets/icons/social/social_call_maximize.svg',
                                width: 20.w,
                                height: 20.w,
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
                  ),
                ],
              ),
            ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x33000000),
                  Color(0x99000000),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
              child: Column(
                children: [
                  _buildTopBar(context),
                  const Spacer(),
                  _ControlBar(localizations: localizations),
                ],
              ),
            ),
          ),
        ],
      ),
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

  Widget _buildTopBar(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _RoundIconButton(
              iconAsset: 'assets/icons/social/social_call_close.svg',
              onPressed: () => Navigator.of(context).pop(),
            ),
            Text(
              widget.args.contactName,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            _RoundIconButton(
              iconAsset: 'assets/icons/social/social_call_add_user.svg',
              onPressed: () => _showAddParticipantSheet(context),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Align(
          alignment: Alignment.centerRight,
          child: _RoundIconButton(
            iconAsset: 'assets/icons/social/social_create_camera_switch.svg',
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _ControlBar extends StatelessWidget {
  const _ControlBar({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 301.w,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Color(0xff2a2a2a),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ControlButton(
            iconAsset: 'assets/icons/social/social_call_video.svg',
            isDisabled: true,
          ),
          SizedBox(width: 20.w),
          _ControlButton(
            iconAsset: 'assets/icons/social/social_call_speaker.svg',
            isActive: true,
          ),
          SizedBox(width: 20.w),
          _ControlButton(
            iconAsset: 'assets/icons/social/social_call_mic_off.svg',
          ),
          SizedBox(width: 20.w),
          _EndVideoButton(),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.iconAsset,
    this.isActive = false,
    this.isDisabled = false,
  });

  final String iconAsset;
  final bool isActive;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50.w,
      height: 50.w,
      decoration: BoxDecoration(
        color: isActive
            ? Colors.white
            : Colors.white.withOpacity(isDisabled ? 0.23 : 0.23),
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Center(
        child: SvgPicture.asset(
          iconAsset,
          width: 28.w,
          height: 28.w,
          colorFilter: ColorFilter.mode(
            isActive
                ? Colors.black
                : (isDisabled ? Colors.white.withOpacity(0.3) : Colors.white),
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

class _EndVideoButton extends StatelessWidget {
  const _EndVideoButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          color: Color(0xffcf2027),
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: Center(
          child: SvgPicture.asset(
            'assets/icons/social/social_call_end.svg',
            width: 28.w,
            height: 28.w,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.iconAsset, required this.onPressed});

  final String iconAsset;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: Color(0xff2a2a2a),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Center(
          child: SvgPicture.asset(
            iconAsset,
            width: 24.w,
            height: 24.w,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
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
        color: const Color(0xff1e1e1e),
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
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          contact.message,
                          style: TextStyle(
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
                        style: TextStyle(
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
