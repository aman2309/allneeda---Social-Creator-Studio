import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class LiveMusicRoomPage extends StatefulWidget {
  const LiveMusicRoomPage({super.key});

  @override
  State<LiveMusicRoomPage> createState() => _LiveMusicRoomPageState();
}

class _LiveMusicRoomPageState extends State<LiveMusicRoomPage> {
  final TextEditingController _commentController = TextEditingController();

  static final List<_ParticipantData> _participants = [
    const _ParticipantData(
      avatarPath: 'assets/images/social/live_room_participant_1.webp',
      name: 'Participant 1',
    ),
    const _ParticipantData(
      avatarPath: 'assets/images/social/live_room_participant_2.webp',
      name: 'Participant 2',
    ),
    const _ParticipantData(
      avatarPath: 'assets/images/social/live_room_participant_3.webp',
      name: 'Participant 3',
    ),
    const _ParticipantData(
      avatarPath: 'assets/images/social/live_room_participant_2.webp',
      name: 'Participant 4',
    ),
    const _ParticipantData(
      avatarPath: 'assets/images/social/live_room_participant_4.webp',
      name: 'Participant 5',
    ),
  ];

  static final List<_CommentData> _comments = [
    const _CommentData(
      name: 'Bessie Copper',
      message: 'Woohoooo',
      avatarPath: 'assets/images/social/live_room_comment_avatar_1.webp',
    ),
    const _CommentData(
      name: 'Marvin Mckinney',
      message: 'She played under the starlit sky',
      avatarPath: 'assets/images/social/live_room_comment_avatar_2.webp',
    ),
    const _CommentData(
      name: 'Guy Hawkins',
      message: 'I\'m ecasttatic about the possibilities ahead!',
      avatarPath: 'assets/images/social/live_room_host_avatar.webp',
      isDimmed: true,
    ),
    const _CommentData(
      name: 'Devon Lane',
      message: 'Absolutely thrilled to be of assistance!',
      avatarPath: 'assets/images/social/live_room_comment_avatar_3.webp',
    ),
    const _CommentData(
      name: 'Eleanor Pena',
      message: 'Wow, this is really epic',
      avatarPath: 'assets/images/social/live_room_comment_avatar_4.webp',
    ),
    const _CommentData(
      name: 'Kristin Watson',
      message: 'Haha that\'s terrifying',
      avatarPath: 'assets/images/social/live_room_comment_avatar_5.webp',
    ),
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Color(0xff111111),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 160.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4.h),
                  _RoomHeader(localizations: localizations),
                  SizedBox(height: 20.h),
                  Container(
                    color: const Color(0xff2D2D2D),
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ParticipantsRow(localizations: localizations),
                        SizedBox(height: 13.h),
                        _NewRequestsButton(localizations: localizations),
                      ],
                    ),
                  ),

                  SizedBox(height: 13.h),
                  _ActiveSpeakerIndicator(localizations: localizations),
                  SizedBox(height: 18.h),
                  _MainVideoPlayer(localizations: localizations),
                  SizedBox(height: 18.h),
                  _ReactionButtons(),
                  SizedBox(height: 10.h),
                  _CommentsSection(localizations: localizations),
                ],
              ),
            ),
            Positioned(
              bottom: 100.h,
              left: 20.w,
              right: 90.w,
              child: _RemixButton(localizations: localizations),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _BottomInputBar(
                controller: _commentController,
                localizations: localizations,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({required this.localizations});

  final AppLocalizations localizations;

  void _showFriendRequestsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) =>
          _FriendRequestsBottomSheet(localizations: localizations),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomName =
        localizations.translate('socialLiveRoomName') ?? 'Riya Music Room';
    final timeRemaining =
        localizations.translate('socialLiveRoomTimeRemaining') ??
        'End in 43:44 min';

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 0),
      child: Row(
        children: [
          Row(
            children: [
              Container(
                width: 39.w,
                height: 39.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/social/live_room_host_avatar.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(color: Colors.grey),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    timeRemaining,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          ActionButton(
            iconAsset: 'assets/icons/social/add_user_icon.svg',
            onTap: () => _showFriendRequestsBottomSheet(context),
          ),
          SizedBox(width: 12.w),
          ActionButton(
            iconAsset: 'assets/icons/social/close_icon.svg',
            backgroundColor: AppColors.dashboardPink.withValues(alpha: 0.38),
            onTap: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    this.icon,
    this.iconAsset,
    required this.onTap,
    this.backgroundColor,
  }) : assert(
         icon != null || iconAsset != null,
         'Either icon or iconAsset must be provided',
       );

  final IconData? icon;
  final String? iconAsset;
  final VoidCallback onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15.w),
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white.withValues(alpha: 0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: iconAsset != null
            ? SvgPicture.asset(
                iconAsset!,
                width: 24.w,
                height: 24.w,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              )
            : Icon(icon, color: Colors.white, size: 24.w),
      ),
    );
  }
}

class _ParticipantsRow extends StatelessWidget {
  const _ParticipantsRow({required this.localizations});

  final AppLocalizations localizations;

  void _showMembersBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _MembersBottomSheet(localizations: localizations),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ..._LiveMusicRoomPageState._participants
                .take(5)
                .map(
                  (participant) => Padding(
                    padding: EdgeInsets.only(right: 9.w),
                    child: Container(
                      width: 50.w,
                      height: 50.w,
                      decoration: BoxDecoration(shape: BoxShape.circle),
                      child: ClipOval(
                        child: Image.asset(
                          participant.avatarPath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),
            GestureDetector(
              onTap: () => _showMembersBottomSheet(context),
              child: Container(
                width: 51.w,
                height: 50.w,
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipOval(
                      child: SvgPicture.asset(
                        'assets/images/social/live_room_participant_22plus.svg',
                        fit: BoxFit.cover,
                        placeholderBuilder: (context) => Container(
                          color: Colors.grey[800],
                          child: Center(
                            child: Text(
                              '22+',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                          ),
                        ),
                      ),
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

class _NewRequestsButton extends StatelessWidget {
  const _NewRequestsButton({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final label =
        localizations.translate('socialLiveRoomNewRequests') ??
        '33 New Requests';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: GestureDetector(
        onTap: () => _showFriendRequestsBottomSheet(context),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.23),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.w),
              Transform.rotate(
                angle: -1.5708,
                child: SvgPicture.asset(
                  'assets/icons/social/dropdown_arrow_icon.svg',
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
      ),
    );
  }

  void _showFriendRequestsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) =>
          _FriendRequestsBottomSheet(localizations: localizations),
    );
  }
}

class _ActiveSpeakerIndicator extends StatelessWidget {
  const _ActiveSpeakerIndicator({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: ClipOval(
              child: Image.asset(
                'assets/images/social/live_room_speaker_avatar.webp',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: Colors.grey),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kushi',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 17.sp,
                  color: Colors.white,
                ),
              ),
              Text(
                '5m',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MainVideoPlayer extends StatelessWidget {
  const _MainVideoPlayer({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Stack(
        children: [
          Container(
            height: 225.h,
            width: 1.sw,
            decoration: BoxDecoration(
              color: const Color(0xFF1D1D1D),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Image.asset(
                'assets/images/social/live_room_video_image.webp',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF1D1D1D),
                  child: Icon(
                    Icons.play_circle_outline,
                    color: Colors.white,
                    size: 56.w,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Container(
                width: 87.w,
                height: 87.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.23),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/icons/social/play_icon.svg',
                  width: 56.w,
                  height: 56.w,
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
    );
  }
}

class _ReactionButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ReactionButton(emoji: '🌹'),
          SizedBox(width: 8.w),
          _ReactionButton(emoji: '🎁'),
          SizedBox(width: 8.w),
          _ReactionButton(icon: Icons.share),
        ],
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({this.emoji, this.icon}) : iconAsset = null;

  final String? emoji;
  final String? iconAsset;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 41.w,
        height: 41.w,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: emoji != null
              ? Text(emoji!, style: TextStyle(fontSize: 24.sp))
              : icon != null
              ? Icon(icon, color: Colors.white, size: 24.w)
              : iconAsset != null
              ? iconAsset!.endsWith('.svg')
                    ? SvgPicture.asset(
                        iconAsset!,
                        width: 24.w,
                        height: 24.w,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      )
                    : Image.asset(
                        iconAsset!,
                        width: 24.w,
                        height: 24.w,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 24.w,
                          height: 24.w,
                          color: Colors.grey,
                        ),
                      )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _RemixButton extends StatelessWidget {
  const _RemixButton({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final label =
        localizations.translate('socialLiveRoomRemixBeat') ??
        'Remix this beat in 30s';

    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: const Color(0xFF484848),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/icons/social/music_note_remix.svg',
              width: 24.w,
              height: 24.w,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8.w),
            Transform.rotate(
              angle: -1.5708,
              child: SvgPicture.asset(
                'assets/icons/social/dropdown_arrow_icon.svg',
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
    );
  }
}

class _CommentsSection extends StatelessWidget {
  const _CommentsSection({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (
            int i = 0;
            i < _LiveMusicRoomPageState._comments.length;
            i++
          ) ...[
            _CommentItem(comment: _LiveMusicRoomPageState._comments[i]),
            if (i != _LiveMusicRoomPageState._comments.length - 1)
              SizedBox(height: 16.h),
          ],
        ],
      ),
    );
  }
}

class _CommentItem extends StatelessWidget {
  const _CommentItem({required this.comment});

  final _CommentData comment;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: comment.isDimmed ? 0.82 : 1.0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 39.w,
            height: 39.w,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(comment.avatarPath, fit: BoxFit.cover),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.name,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  comment.message,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomInputBar extends StatelessWidget {
  const _BottomInputBar({
    required this.controller,
    required this.localizations,
  });

  final TextEditingController controller;
  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final placeholder =
        localizations.translate('socialLiveRoomAddComment') ?? 'Add comment';

    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        10.h,
        20.w,
        MediaQuery.of(context).viewInsets.bottom > 0 ? 10.h : 38.h,
      ),
      decoration: BoxDecoration(color: Color(0xff111111)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 52.h,
                  padding: EdgeInsets.only(left: 23.w, right: 10.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 15.sp,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: placeholder,
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              color: const Color(0xFF696969),
                            ),
                            border: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      Container(
                        width: 41.w,
                        height: 41.w,
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          'assets/icons/social/send_icon.svg',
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
              ),
              SizedBox(width: 8.w),
              _ReactionButton(emoji: '🌹'),
              SizedBox(width: 8.w),
              _ReactionButton(emoji: '🎁'),
              SizedBox(width: 8.w),
              _ReactionButton(icon: Icons.camera_alt),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParticipantData {
  const _ParticipantData({required this.avatarPath, required this.name});

  final String avatarPath;
  final String name;
}

class _CommentData {
  const _CommentData({
    required this.name,
    required this.message,
    required this.avatarPath,
    this.isDimmed = false,
  });

  final String name;
  final String message;
  final String avatarPath;
  final bool isDimmed;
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
      avatarPath: 'assets/images/profile/profile_abhishek_raj.webp',
      status: _FriendRequestStatus.joined,
    ),
    _FriendRequestData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.webp',
      status: _FriendRequestStatus.pending,
    ),
    _FriendRequestData(
      name: 'Rohan Mehta',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.webp',
      status: _FriendRequestStatus.pending,
    ),
    _FriendRequestData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/profile/profile_abhishek_raj.webp',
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

    return Container(
      color: const Color(0xFF151515),
      child: Padding(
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
                      style: AppTypography.bodySmall.copyWith(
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

class _MembersBottomSheet extends StatefulWidget {
  const _MembersBottomSheet({required this.localizations});

  final AppLocalizations localizations;

  @override
  State<_MembersBottomSheet> createState() => _MembersBottomSheetState();
}

class _MembersBottomSheetState extends State<_MembersBottomSheet> {
  late final List<_MemberData> _members = [
    _MemberData(
      name: 'Jenny Wilson',
      avatarPath: 'assets/images/social/live_room_participant_1.webp',
    ),
    _MemberData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/social/live_room_participant_2.webp',
    ),
    _MemberData(
      name: 'Rohan Mehta',
      avatarPath: 'assets/images/social/live_room_participant_3.webp',
    ),
    _MemberData(
      name: 'Jenny Wilson',
      avatarPath: 'assets/images/social/live_room_participant_1.webp',
    ),
    _MemberData(
      name: 'Riya Jawed',
      avatarPath: 'assets/images/social/live_room_participant_2.webp',
    ),
    _MemberData(
      name: 'Rohan Mehta',
      avatarPath: 'assets/images/social/live_room_participant_3.webp',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                  'Members in the Room',
                  style: AppTypography.h3.copyWith(
                    fontSize: 18.sp,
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
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.only(top: 9.h),
              itemCount: _members.length,
              separatorBuilder: (context, index) => SizedBox(
                height: 9.h,
                child: Divider(
                  height: 1,
                  thickness: 1.w,
                  color: const Color(0xFF696969),
                ),
              ),
              itemBuilder: (context, index) {
                final member = _members[index];
                return _MemberItem(
                  data: member,
                  onRemove: () {
                    setState(() {
                      _members.removeAt(index);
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

class _MemberItem extends StatelessWidget {
  const _MemberItem({required this.data, required this.onRemove});

  final _MemberData data;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 10.h),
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
              child: Image.asset(
                data.avatarPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: Colors.grey),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              data.name,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2623),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: 0.785398,
                    child: Icon(Icons.close, size: 14.w, color: Colors.white),
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    'Remove',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13.sp,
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

class _MemberData {
  const _MemberData({required this.name, required this.avatarPath});

  final String name;
  final String avatarPath;
}
