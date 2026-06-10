import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class FriendSelectionBottomSheet extends StatefulWidget {
  const FriendSelectionBottomSheet({
    super.key,
    required this.onUserSelected,
  });

  final void Function(String?) onUserSelected;

  @override
  State<FriendSelectionBottomSheet> createState() =>
      _FriendSelectionBottomSheetState();
}

class _FriendSelectionBottomSheetState
    extends State<FriendSelectionBottomSheet> {
  final List<FriendData> _friends = [
    const FriendData(
      name: 'Jenny Wilson',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    const FriendData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    const FriendData(
      name: 'Rohan Mehta',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    const FriendData(
      name: 'Aditya Birla',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    const FriendData(
      name: 'Ramesh Yadav',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final title =
        localizations?.translate('socialLiveRoomAddFriend') ?? 'Add Friend';

    return Container(
      height: 1.sh * 0.5,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          Container(
            height: 60.h,
            padding: EdgeInsets.symmetric(horizontal: 23.w),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              border: Border(
                bottom: BorderSide(color: const Color(0xFF696969), width: 1.w),
              ),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: AppTypography.h3.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: SvgPicture.asset(
                    'assets/icons/social/close_icon.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.close, color: Colors.white, size: 24.w),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: _friends.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: const Color(0xFF696969),
                thickness: 1.w,
              ),
              itemBuilder: (context, index) {
                final friend = _friends[index];
                return FriendItem(
                  data: friend,
                  onTap: () {
                    widget.onUserSelected(friend.name);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              margin: EdgeInsets.only(bottom: 6.h),
              width: 124.w,
              height: 6.h,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FriendItem extends StatelessWidget {
  const FriendItem({
    super.key,
    required this.data,
    required this.onTap,
  });

  final FriendData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: const Color(0xFF151515),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 16.h),
          child: Row(
            children: [
              Container(
                width: 39.w,
                height: 39.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    data.avatarPath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey,
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 20.w,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  data.name,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FriendData {
  const FriendData({
    required this.name,
    required this.avatarPath,
  });

  final String name;
  final String avatarPath;
}
