import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SocialRemixPage extends StatefulWidget {
  const SocialRemixPage({super.key});

  @override
  State<SocialRemixPage> createState() => _SocialRemixPageState();
}

class _SocialRemixPageState extends State<SocialRemixPage> {
  static const _remixImagePath = 'assets/images/social/remix_image_54.png';
  static const _remixImage55Path = 'assets/images/social/remix_image_55.png';
  static const _remixImage56Path = 'assets/images/social/remixs_image_56.png';
  static const _remixCompositeImagePath =
      'assets/images/social/remix_composite_image.png';
  static const _uploadIconPath = 'assets/icons/social/upload_icon.svg';
  static const _avatarEllipsePath =
      'assets/images/social/remix_avatar_ellipse.png';

  bool _showFilterView = false;
  bool _showFilterEditing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    SizedBox(height: 2.h),
                    _buildRemixContainer(context),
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 24.w,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Remix',
            style: AppTypography.h3.copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemixContainer(BuildContext context) {
    if (_showFilterEditing) {
      return _buildFilterEditingView(context);
    }
    if (_showFilterView) {
      return _buildFilterView(context);
    }

    return Container(
      width: 354.w,
      padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 32.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image with close button
          Container(
            width: 324.w,
            height: 347.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              image: const DecorationImage(
                image: AssetImage(_remixImagePath),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 16.h,
                  right: 16.w,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF525252),
                        borderRadius: BorderRadius.circular(1000.r),
                      ),
                      child: Icon(Icons.close, size: 24.w, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 40.h),
          // Buttons section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upload Video/Photo button
              Center(child: _buildUploadButton()),
              SizedBox(height: 20.h),
              // Invite Friend button
              _buildInviteFriendButton(context),
              SizedBox(height: 20.h),
              // Continue button
              _buildContinueButton(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterView(BuildContext context) {
    return Container(
      width: 354.w,
      padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 32.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Stacked images container
          Column(
            children: [
              // Top image
              Container(
                width: 320.w,
                height: 250.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(14.r),
                    topRight: Radius.circular(14.r),
                  ),
                  image: const DecorationImage(
                    image: AssetImage(_remixImagePath),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Bottom image
              Container(
                width: 320.w,
                height: 250.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(14.r),
                    bottomRight: Radius.circular(14.r),
                  ),
                  image: const DecorationImage(
                    image: AssetImage(_remixImage55Path),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 68.h),
          // Add Filter button
          _buildAddFilterButton(context),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    return GestureDetector(
      onTap: () {
        // Handle upload video/photo
      },
      child: Container(
        width: 148.w,
        height: 87.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                    image: const DecorationImage(
                      image: AssetImage(_avatarEllipsePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SvgPicture.asset(
                  _uploadIconPath,
                  width: 16.667.w,
                  height: 14.75.h,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Upload Video/Photo',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFA4A4A4),
                fontFamily: 'Inter',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showFriendRequestsBottomSheet(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    if (localizations == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) =>
          _FriendRequestsBottomSheet(localizations: localizations),
    );
  }

  Widget _buildInviteFriendButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFriendRequestsBottomSheet(context),
      child: Container(
        width: double.infinity,
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: Text(
            'Invite Friend',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 19.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showFilterView = true;
        });
      },
      child: Container(
        width: double.infinity,
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: Text(
            'Continue',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 19.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFamily: 'Be Vietnam Pro',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddFilterButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showFilterEditing = true;
        });
      },
      child: Container(
        width: double.infinity,
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: Text(
            'Add Filter',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFamily: 'Be Vietnam Pro',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterEditingView(BuildContext context) {
    return Container(
      width: 354.w,
      height: 734.h,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: Stack(
        children: [
          // Background image (image 56)
          Positioned(
            left: 24.w,
            top: 72.h,
            child: Container(
              width: 308.026.w,
              height: 467.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                image: const DecorationImage(
                  image: AssetImage(_remixImage56Path),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Overlaid image 54
          Positioned(
            left: (354.w - 252.231.w) / 2,
            top: 134.76.h,
            child: Container(
              width: 252.231.w,
              height: 269.494.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                image: const DecorationImage(
                  image: AssetImage(_remixImagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Overlaid image 55
          Positioned(
            left: 52.5.w,
            top: 304.58.h,
            child: Container(
              width: 251.958.w,
              height: 188.277.h,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage(_remixImage55Path),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Filter buttons row at top
          Positioned(
            top: 5.h,
            left: 40.w,
            right: 40.w,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFilterButton(
                  iconPath: 'assets/icons/social/remix_filter_text.svg',
                  onTap: () {},
                ),
                SizedBox(width: 24.w),
                _buildFilterButton(
                  iconPath: 'assets/icons/social/remix_filter_music.svg',
                  onTap: () {},
                ),
                SizedBox(width: 24.w),
                _buildFilterButton(
                  iconPath: 'assets/icons/social/remix_filter_person_add.svg',
                  onTap: () {},
                ),
                SizedBox(width: 24.w),
                _buildFilterButton(
                  iconPath: 'assets/icons/social/remix_filter_refresh.svg',
                  onTap: () {},
                ),
              ],
            ),
          ),
          // Color circles row
          Positioned(
            left: 16.w,
            top: 584.h,
            child: Row(
              children: [
                _buildColorCircle(
                  'assets/icons/social/remix_color_circle_1.svg',
                ),
                SizedBox(width: 25.w),
                _buildColorCircle(
                  'assets/icons/social/remix_color_circle_2.svg',
                ),
                SizedBox(width: 25.w),
                _buildColorCircle(
                  'assets/icons/social/remix_color_circle_3.svg',
                ),
                SizedBox(width: 25.w),
                _buildColorCircle(
                  'assets/icons/social/remix_color_circle_4.svg',
                ),
                SizedBox(width: 25.w),
                _buildColorCircle(
                  'assets/icons/social/remix_color_circle_5.svg',
                ),
              ],
            ),
          ),
          // Post button
          Positioned(left: 16.w, top: 649.h, child: _buildPostButton(context)),
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required String iconPath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46.w,
        height: 46.w,
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: SvgPicture.asset(
          iconPath,
          width: 24.w,
          height: 24.w,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      ),
    );
  }

  Widget _buildColorCircle(String iconPath) {
    return GestureDetector(
      onTap: () {
        // Handle color selection
      },
      child: SvgPicture.asset(iconPath, width: 46.w, height: 46.w),
    );
  }

  Widget _buildPostButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.socialPostPreview,
          extra: {'imagePath': _remixCompositeImagePath},
        );
      },
      child: Container(
        width: 322.w,
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: Text(
            'Post',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 19.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFamily: 'Be Vietnam Pro',
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendRequestsBottomSheet extends StatefulWidget {
  const _FriendRequestsBottomSheet({required this.localizations});

  final AppLocalizations localizations;

  @override
  State<_FriendRequestsBottomSheet> createState() =>
      _FriendRequestsBottomSheetState();
}

class _FriendRequestsBottomSheetState
    extends State<_FriendRequestsBottomSheet> {
  late final List<_FriendRequestData> _friendRequests = [
    _FriendRequestData(
      name: 'Jenny Wilson',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
      status: _FriendRequestStatus.joined,
    ),
    _FriendRequestData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
      status: _FriendRequestStatus.pending,
    ),
    _FriendRequestData(
      name: 'Rohan Mehta',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
      status: _FriendRequestStatus.pending,
    ),
    _FriendRequestData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.png',
      status: _FriendRequestStatus.pending,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final title =
        widget.localizations.translate('socialLiveRoomAddFriend') ??
        'Add Friend';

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
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: _friendRequests.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: const Color(0xFF696969),
                thickness: 1.w,
              ),
              itemBuilder: (context, index) {
                final request = _friendRequests[index];
                return _FriendRequestItem(
                  data: request,
                  localizations: widget.localizations,
                  onAccept: () {
                    setState(() {
                      _friendRequests[index] = _FriendRequestData(
                        name: request.name,
                        avatarPath: request.avatarPath,
                        status: _FriendRequestStatus.joined,
                      );
                    });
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

class _FriendRequestItem extends StatelessWidget {
  const _FriendRequestItem({
    required this.data,
    required this.localizations,
    required this.onAccept,
  });

  final _FriendRequestData data;
  final AppLocalizations localizations;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final isJoined = data.status == _FriendRequestStatus.joined;
    final buttonLabel = isJoined
        ? (localizations.translate('socialLiveRoomJoined') ?? 'Joined')
        : (localizations.translate('socialLiveRoomAccept') ?? 'Accept');

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 16.h),
      child: Row(
        children: [
          Container(
            width: 39.w,
            height: 39.w,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(data.avatarPath, fit: BoxFit.cover),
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
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: isJoined ? null : onAccept,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2623),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isJoined)
                    Padding(
                      padding: EdgeInsets.only(right: 5.w),
                      child: SvgPicture.asset(
                        'assets/icons/social/contact_check_tick.svg',
                        width: 24.w,
                        height: 24.w,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  Text(
                    buttonLabel,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendRequestData {
  const _FriendRequestData({
    required this.name,
    required this.avatarPath,
    required this.status,
  });

  final String name;
  final String avatarPath;
  final _FriendRequestStatus status;
}

enum _FriendRequestStatus { pending, joined }
