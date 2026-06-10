// import 'dart:ui';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mr_amani_customer_app/core/di/injection_container.dart';
// import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
// import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
// import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
// import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
// import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
// import 'package:provider/provider.dart';
// import 'package:share_plus/share_plus.dart';
//
// /// Share Reel bottom sheet per Figma design.
// /// Shows friends list, search, actions (Copy Link, Repost, Add to Story, Report, Invite),
// /// and installed app shares via Share.share().
// class ShareReelBottomSheet extends StatefulWidget {
//   const ShareReelBottomSheet({
//     super.key,
//     required this.shareText,
//     this.realPostId,
//     this.thumbnailUrl,
//     this.title,
//   });
//
//   final String shareText;
//   final int? realPostId;
//   final String? thumbnailUrl;
//   final String? title;
//
//   static Future<void> show(
//     BuildContext context, {
//     required String shareText,
//     int? realPostId,
//     String? thumbnailUrl,
//     String? title,
//   }) {
//     return showModalBottomSheet<void>(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (ctx) => ShareReelBottomSheet(
//         shareText: shareText,
//         realPostId: realPostId,
//         thumbnailUrl: thumbnailUrl,
//         title: title,
//       ),
//     );
//   }
//
//   @override
//   State<ShareReelBottomSheet> createState() => _ShareReelBottomSheetState();
// }
//
// class _ShareReelBottomSheetState extends State<ShareReelBottomSheet> {
//   final GetAllFriends _getAllFriends = sl<GetAllFriends>();
//   final TextEditingController _searchController = TextEditingController();
//
//   List<Friend> _friends = [];
//   List<Friend> _filteredFriends = [];
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadFriends();
//     _searchController.addListener(_onSearchChanged);
//   }
//
//   void _onSearchChanged() {
//     final query = _searchController.text.trim().toLowerCase();
//     setState(() {
//       if (query.isEmpty) {
//         _filteredFriends = _friends;
//       } else {
//         _filteredFriends = _friends
//             .where(
//               (f) =>
//                   f.fullName.toLowerCase().contains(query) ||
//                   (f.phoneNo.toLowerCase().contains(query)),
//             )
//             .toList();
//       }
//     });
//   }
//
//   Future<void> _loadFriends() async {
//     setState(() => _isLoading = true);
//
//     final result = await _getAllFriends();
//
//     if (!mounted) return;
//
//     result.fold(
//       (failure) {
//         setState(() => _isLoading = false);
//       },
//       (friends) {
//         setState(() {
//           _isLoading = false;
//           _friends = friends;
//           _filteredFriends = friends;
//         });
//       },
//     );
//   }
//
//   @override
//   void dispose() {
//     _searchController.removeListener(_onSearchChanged);
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _trackShare() async {
//     if (widget.realPostId == null) return;
//     final provider = context.read<SocialReelProvider>();
//     await provider.shareReel(realPostId: widget.realPostId!, status: true);
//   }
//
//   Future<void> _copyLink() async {
//     await _trackShare();
//     await Clipboard.setData(ClipboardData(text: widget.shareText));
//     if (mounted) {
//       Navigator.of(context).pop();
//       AppSnackbar.showSuccess('Link copied to clipboard', context: context);
//     }
//   }
//
//   Future<void> _shareToOtherApps() async {
//     await _trackShare();
//     try {
//       await Share.share(
//         widget.shareText,
//         subject: widget.title ?? 'Social Post',
//       );
//       if (mounted) Navigator.of(context).pop();
//     } catch (e) {
//       if (mounted) {
//         AppSnackbar.showError('Failed to share: $e', context: context);
//       }
//     }
//   }
//
//   void _onFriendTap(Friend friend) {
//     _trackShare();
//     if (mounted) {
//       Navigator.of(context).pop();
//       AppSnackbar.showSuccess('Shared to ${friend.fullName}', context: context);
//     }
//   }
//
//   void _onRepost() {
//     _trackShare();
//     if (mounted) {
//       Navigator.of(context).pop();
//       AppSnackbar.showSuccess('Reposted', context: context);
//     }
//   }
//
//   void _onAddToStory() {
//     _trackShare();
//     if (mounted) {
//       Navigator.of(context).pop();
//       AppSnackbar.showSuccess('Added to story', context: context);
//     }
//   }
//
//   void _onReport() {
//     if (mounted) {
//       Navigator.of(context).pop();
//       AppSnackbar.showInfo('Report submitted', context: context);
//     }
//   }
//
//   void _onInvite() {
//     _trackShare();
//     if (mounted) {
//       Navigator.of(context).pop();
//       AppSnackbar.showSuccess('Invite sent', context: context);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF111111),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 13.5, sigmaY: 13.5),
//           child: Container(
//             color: const Color(0xFF111111),
//             child: SafeArea(
//               top: false,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _buildHeader(),
//                   Flexible(
//                     child: SingleChildScrollView(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildSearchBar(),
//                           _buildFriendsSection(),
//                           _buildAppsSection(),
//                           _buildActionsSection(),
//                           SizedBox(height: 24.h),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader() {
//     return Container(
//       padding: EdgeInsets.fromLTRB(15.w, 20.h, 13.w, 0),
//       height: 80.h,
//       child: Row(
//         children: [
//           if (widget.thumbnailUrl != null && widget.thumbnailUrl!.isNotEmpty)
//             ClipRRect(
//               borderRadius: BorderRadius.circular(6.r),
//               child: Image.network(
//                 widget.thumbnailUrl!,
//                 width: 40.w,
//                 height: 40.w,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => _buildThumbnailPlaceholder(),
//               ),
//             )
//           else
//             _buildThumbnailPlaceholder(),
//           SizedBox(width: 12.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   'Share Reels',
//                   style: GoogleFonts.inter(
//                     fontSize: 14.sp,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   'Link',
//                   style: GoogleFonts.inter(
//                     fontSize: 13.sp,
//                     fontWeight: FontWeight.w400,
//                     color: const Color(0xFF9C9BA1),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.of(context).pop(),
//             child: Container(
//               width: 30.w,
//               height: 30.w,
//               decoration: BoxDecoration(
//                 color: const Color(0xFF38383A),
//                 borderRadius: BorderRadius.circular(100.r),
//               ),
//               child: Icon(Icons.close, size: 16.w, color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildThumbnailPlaceholder() {
//     return Container(
//       width: 40.w,
//       height: 40.w,
//       decoration: BoxDecoration(
//         color: const Color(0xFF2A2A2A),
//         borderRadius: BorderRadius.circular(6.r),
//       ),
//       child: Icon(Icons.play_circle_outline, color: Colors.white70, size: 24.w),
//     );
//   }
//
//   Widget _buildSearchBar() {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 0),
//       child: Container(
//         height: 44.h,
//         decoration: BoxDecoration(
//           color: const Color(0xFF2A2A2A),
//           borderRadius: BorderRadius.circular(22.r),
//           border: Border.all(
//             color: Colors.white.withValues(alpha: 0.12),
//             width: 1,
//           ),
//         ),
//         child: TextField(
//           controller: _searchController,
//           style: GoogleFonts.inter(
//             fontSize: 14.sp,
//             color: Colors.white,
//           ),
//           decoration: InputDecoration(
//             hintText: 'Find friends',
//             hintStyle: GoogleFonts.inter(
//               fontSize: 14.sp,
//               color: Colors.white.withValues(alpha: 0.5),
//             ),
//             prefixIcon: Padding(
//               padding: EdgeInsets.only(left: 14.w, right: 8.w),
//               child: Icon(
//                 Icons.search_rounded,
//                 size: 22.w,
//                 color: Colors.white.withValues(alpha: 0.5),
//               ),
//             ),
//             border: InputBorder.none,
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 4.w,
//               vertical: 12.h,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFriendsSection() {
//     if (_isLoading) {
//       return Padding(
//         padding: EdgeInsets.symmetric(vertical: 20.h),
//         child: Center(child: ThemedLoader(useLightColor: true)),
//       );
//     }
//     if (_filteredFriends.isEmpty) {
//       return const SizedBox.shrink();
//     }
//     return Padding(
//       padding: EdgeInsets.fromLTRB(11.w, 20.h, 11.w, 19.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             height: 93.h,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               itemCount: _filteredFriends.length,
//               separatorBuilder: (_, __) => SizedBox(width: 18.w),
//               itemBuilder: (context, index) {
//                 final friend = _filteredFriends[index];
//                 return _FriendCard(
//                   friend: friend,
//                   onTap: () => _onFriendTap(friend),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAppsSection() {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(11.w, 0, 11.w, 20.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             height: 90.h,
//             child: ListView(
//               scrollDirection: Axis.horizontal,
//               children: [
//                 _AppShareCard(
//                   label: 'More',
//                   icon: Icons.share,
//                   onTap: _shareToOtherApps,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActionsSection() {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.w),
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color(0xFF353536),
//           borderRadius: BorderRadius.circular(10.r),
//         ),
//         child: Column(
//           children: [
//             _ActionRow(
//               icon: Icons.link,
//               label: 'Copy Link',
//               onTap: _copyLink,
//               showDivider: true,
//             ),
//             _ActionRow(
//               icon: Icons.repeat,
//               label: 'Repost',
//               onTap: _onRepost,
//               showDivider: true,
//             ),
//             _ActionRow(
//               icon: Icons.auto_stories,
//               label: 'Add to Story',
//               onTap: _onAddToStory,
//               showDivider: true,
//             ),
//             _ActionRow(
//               icon: Icons.flag_outlined,
//               label: 'Report',
//               onTap: _onReport,
//               showDivider: true,
//             ),
//             _ActionRow(
//               icon: Icons.person_add,
//               label: 'Invite',
//               onTap: _onInvite,
//               showDivider: false,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _FriendCard extends StatelessWidget {
//   const _FriendCard({required this.friend, required this.onTap});
//
//   final Friend friend;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: SizedBox(
//         width: 72.w,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(1000.r),
//                   child: friend.userImage != null && friend.userImage!.isNotEmpty
//                       ? Image.network(
//                           friend.userImage!,
//                           width: 62.w,
//                           height: 62.w,
//                           fit: BoxFit.cover,
//                           errorBuilder: (_, __, ___) => _avatarFallback(),
//                         )
//                       : _avatarFallback(),
//                 ),
//                 Positioned(
//                   right: 0,
//                   bottom: 0,
//                   child: Container(
//                     width: 20.w,
//                     height: 20.w,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF34C759),
//                       borderRadius: BorderRadius.circular(5.r),
//                     ),
//                     child: Icon(Icons.chat_bubble, size: 12.w, color: Colors.white),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 8.h),
//             Text(
//               friend.fullName,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               textAlign: TextAlign.center,
//               style: GoogleFonts.inter(
//                 fontSize: 11.sp,
//                 color: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _avatarFallback() {
//     return Container(
//       width: 62.w,
//       height: 62.w,
//       decoration: BoxDecoration(
//         color: const Color(0xFF2A2A2A),
//         borderRadius: BorderRadius.circular(1000.r),
//       ),
//       child: Icon(Icons.person, color: Colors.white70, size: 28.w),
//     );
//   }
// }
//
// class _AppShareCard extends StatelessWidget {
//   const _AppShareCard({
//     required this.label,
//     required this.icon,
//     required this.onTap,
//   });
//
//   final String label;
//   final IconData icon;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: SizedBox(
//         width: 72.w,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 60.w,
//               height: 60.w,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(13.r),
//               ),
//               child: Icon(icon, size: 28.w, color: Colors.white),
//             ),
//             SizedBox(height: 8.h),
//             Text(
//               label,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               textAlign: TextAlign.center,
//               style: GoogleFonts.inter(
//                 fontSize: 11.sp,
//                 color: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _ActionRow extends StatelessWidget {
//   const _ActionRow({
//     required this.icon,
//     required this.label,
//     required this.onTap,
//     this.showDivider = true,
//   });
//
//   final IconData icon;
//   final String label;
//   final VoidCallback onTap;
//   final bool showDivider;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         InkWell(
//           onTap: onTap,
//           child: Container(
//             height: 50.h,
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Row(
//               children: [
//                 Icon(icon, size: 22.w, color: Colors.white),
//                 SizedBox(width: 12.w),
//                 Text(
//                   label,
//                   style: GoogleFonts.inter(
//                     fontSize: 17.sp,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const Spacer(),
//                 Icon(Icons.chevron_right, size: 22.w, color: Colors.white54),
//               ],
//             ),
//           ),
//         ),
//         if (showDivider)
//           Divider(
//             height: 1,
//             color: Colors.white.withOpacity(0.1),
//           ),
//       ],
//     );
//   }
// }

import 'dart:io';
import 'dart:ui';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/download/media_doenload_service.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/create_post_service.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';


import '../../../features/social_reels/data/models/create_reel_request_model.dart' as reel;
import '../../../loader/custom_loader.dart';
import '../../themes/app_colors.dart';

/// Share Reel bottom sheet per Figma design.
/// Shows friends list, search, actions (Copy Link, Repost, Add to Story, Report, Invite),
/// and installed app shares via Share.share().
class ShareReelBottomSheet extends StatefulWidget {
  const ShareReelBottomSheet({
    super.key,
    required this.shareText,
    this.realPostId,
    this.thumbnailUrl,
    this.title,
    this.onShareTracked,
  });

  final String shareText;
  final int? realPostId;
  final String? thumbnailUrl;
  final String? title;
  final VoidCallback? onShareTracked;

  static Future<void> show(
      BuildContext context, {
        required String shareText,
        int? realPostId,
        String? thumbnailUrl,
        String? title,
        VoidCallback? onShareTracked,
      }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ShareReelBottomSheet(
        shareText: shareText,
        realPostId: realPostId,
        thumbnailUrl: thumbnailUrl,
        title: title,
        onShareTracked: onShareTracked,
      ),
    );
  }

  @override
  State<ShareReelBottomSheet> createState() => _ShareReelBottomSheetState();
}

class _ShareReelBottomSheetState extends State<ShareReelBottomSheet> {
  final GetAllFriends _getAllFriends = sl<GetAllFriends>();
  final TextEditingController _searchController = TextEditingController();

  List<Friend> _friends = [];
  List<Friend> _filteredFriends = [];
  bool _isLoading = true;

  bool _isReposted = false;
  bool _showRepostLoader = false;

  /// True when the logged-in user created this post.
  bool get _isCurrentUserOwner {
    if (widget.realPostId == null) return false;

    try {
      final reelProvider = context.read<SocialReelProvider>();
      final profileProvider = context.read<ProfileProvider>();
      final currentUserId = profileProvider.userProfile?.userId.toString();
      if (currentUserId == null) return false;

      Reel? reel;
      final inList = reelProvider.reels
          .where((r) => r.realPostId == widget.realPostId)
          .toList();
      if (inList.isNotEmpty) {
        reel = inList.first;
      } else if (reelProvider.singleReel?.realPostId == widget.realPostId) {
        reel = reelProvider.singleReel;
      }
      if (reel == null) return false;

      final reelCreatorId = reel.createdBy?.toString();
      return reelCreatorId != null && currentUserId == reelCreatorId;
    } catch (e) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadFriends();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredFriends = _friends;
      } else {
        _filteredFriends = _friends
            .where(
              (f) =>
          f.fullName.toLowerCase().contains(query) ||
              (f.phoneNo.toLowerCase().contains(query)),
        )
            .toList();
      }
    });
  }

  Future<void> _loadFriends() async {
    setState(() => _isLoading = true);

    final result = await _getAllFriends();

    if (!mounted) return;

    result.fold(
          (failure) {
        setState(() => _isLoading = false);
      },
          (friends) {
        setState(() {
          _isLoading = false;
          _friends = friends;
          _filteredFriends = friends;
        });
      },
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<bool> _trackShare({int? shareTo}) async {
    if (widget.realPostId == null) return false;
    final provider = context.read<SocialReelProvider>();
    final success = await provider.shareReel(
      realPostId: widget.realPostId!,
      status: true,
      shareTo: shareTo,
    );
    if (success) {
      widget.onShareTracked?.call();
    }
    return success;
  }

  Future<void> _copyLink() async {
    await _trackShare();
    await Clipboard.setData(ClipboardData(text: widget.shareText));
    if (mounted) {
      Navigator.of(context).pop();
      AppSnackbar.showSuccess('Link copied to clipboard', context: context);
    }
  }

  Future<void> _shareToOtherApps() async {
    await _trackShare();
    try {
      await Share.share(
        widget.shareText,
        subject: widget.title ?? 'Social Post',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError('Failed to share: $e', context: context);
      }
    }
  }

  // void _onFriendTap(Friend friend) {
  //   _trackShare();
  //   if (mounted) {
  //     Navigator.of(context).pop();
  //     AppSnackbar.showSuccess('Shared to ${friend.fullName}', context: context);
  //   }
  // }


  void _onFriendTap(Friend friend) {
    if (!mounted) return;

    Navigator.pop(context);

    SendToFriendsSheet.show(
      context,
      friends: _friends,
      shareText: widget.shareText,
      realPostId: widget.realPostId,
      preSelected: [friend],
    );
  }
  // void _onFriendTap(Friend friend) {
  //   SendToFriendsSheet.show(
  //     context,
  //     friends: _friends,
  //     shareText: widget.shareText,
  //   );
  // }




  Future<void> _onRepost() async {

    if (_isReposted) return;

    if (widget.realPostId == null) return;

    final profileProvider = context.read<ProfileProvider>();
    final currentUserId =
    profileProvider.userProfile?.userId.toString();

    final reelProvider =
    Provider.of<SocialReelProvider>(context, listen: false);

    Reel? originalReel;

    try {
      originalReel = reelProvider.reels.firstWhere(
            (reel) => reel.realPostId == widget.realPostId,
      );
    } catch (e) {
      return; // ❌ no toast
    }

    // ❌ self repost block
    if (currentUserId != null &&
        originalReel.createdBy != null &&
        originalReel.createdBy.toString() == currentUserId) {
      return;
    }

    /// ✅ UI instant feedback
    setState(() {
      _isReposted = true;
      _showRepostLoader = true;
    });

    /// optional: close sheet (recommended UX)
    Navigator.pop(context);

    AppSnackbar.showSuccess('Reposted', context: context);

    /// remove loader after delay
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _showRepostLoader = false;
        });
      }
    });

    /// ✅ BACKGROUND API (NO BLOCK UI)
    try {
      await reelProvider.createReShareReel(
        sharePostId: originalReel.id,
        title: originalReel.title,
        description: originalReel.description,
        image: const [],
        emoji: originalReel.emoji,
        videoUrl: originalReel.videoUrl.isNotEmpty
            ? originalReel.videoUrl
            : [],
        coverImage: '',
        status: originalReel.status,
        reelType: originalReel.reelType,
        shoppingDealsItemId: null,
        trackId: originalReel.trackId,
        tagged: null,
        songs: originalReel.songs,
        hashtag: originalReel.hashtag,
        caption: originalReel.caption,
      );
    } catch (e) {
      debugPrint("Repost error: $e");
    }
  }

  // void _onAddToStory() {
  //   _trackShare();
  //   if (mounted) {
  //     Navigator.of(context).pop();
  //     AppSnackbar.showSuccess('Added to story', context: context);
  //   }
  // }


  // Future<void> _onAddToStory() async {
  //   await _trackShare();
  //
  //   if (widget.realPostId == null) {
  //     AppSnackbar.showError('Unable to add to story', context: context);
  //     return;
  //   }
  //
  //   final reelProvider =
  //   Provider.of<SocialReelProvider>(context, listen: false);
  //
  //   Reel? originalReel;
  //
  //   try {
  //     originalReel = reelProvider.reels.firstWhere(
  //           (reel) => reel.realPostId == widget.realPostId,
  //     );
  //   } catch (e) {
  //     return;
  //   }
  //
  //   /// ✅ Close bottom sheet
  //   Navigator.pop(context);
  //
  //   /// ✅ Instant navigation
  //   final timestamp = DateTime.now().millisecondsSinceEpoch;
  //   context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
  //
  //   /// ✅ IMPORTANT: notifier create करो (REQUIRED)
  //   final ValueNotifier<bool> isPostingNotifier = ValueNotifier(false);
  //
  //   /// ✅ Background upload
  //   Future(() async {
  //     try {
  //       await CreatePostService.submitStory(
  //         context: context,
  //
  //         /// ⚠️ MEDIA FIX
  //         images: [],
  //
  //         /// 👉 अगर तुम्हारे पास SelectedVideo नहीं है
  //         /// तो EMPTY भेजो (safe)
  //         videos: const [],
  //
  //         title: originalReel?.title ?? '',
  //         caption: originalReel?.caption ?? '',
  //         hashtags: originalReel?.hashtag ?? '',
  //
  //         location: null,
  //         locationLat: null,
  //         locationLng: null,
  //         link: null,
  //
  //         isVisibility: true,
  //
  //         selectedMusic: null,
  //         trackId: originalReel?.trackId,
  //         songImage: null,
  //
  //         effectImage: null,
  //         effectName: null,
  //
  //         taggedUserIds: const [],
  //
  //         /// ✅ FIXED
  //         isPostingNotifier: isPostingNotifier,
  //
  //         voteEnabled: false,
  //         voteOptions: null,
  //         voteExpiry: null,
  //
  //         contentType: reel.ContentType.none,
  //
  //         emotionTag: null,
  //         moodBackground: null,
  //
  //         audioPath: null,
  //         audioBg: null,
  //       );
  //     } catch (e) {
  //       debugPrint("Story upload error: $e");
  //     }
  //   });
  //
  //   AppSnackbar.showSuccess('Added to story', context: context);
  // }

  // Future<void> _onAddToStory() async {
  //   await _trackShare();
  //
  //   if (widget.realPostId == null) {
  //     AppSnackbar.showError('Unable to add to story', context: context);
  //     return;
  //   }
  //
  //   final reelProvider =
  //   Provider.of<SocialReelProvider>(context, listen: false);
  //
  //   Reel? originalReel;
  //
  //   try {
  //     originalReel = reelProvider.reels.firstWhere(
  //           (reel) => reel.realPostId == widget.realPostId,
  //     );
  //   } catch (e) {
  //     return;
  //   }
  //
  //   /// ✅ Close bottom sheet
  //   Navigator.pop(context);
  //
  //   /// ✅ Instant navigation
  //   final timestamp = DateTime.now().millisecondsSinceEpoch;
  //   context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
  //
  //   /// ✅ notifier
  //   final ValueNotifier<bool> isPostingNotifier = ValueNotifier(false);
  //
  //   /// ✅ FIXED TYPES 🔥
  //   List<SelectedImage> images = [];
  //   List<SelectedVideo> videos = [];
  //
  //   /// 👉 VIDEO CASE
  //   if (originalReel.videoUrl.isNotEmpty) {
  //     videos = [
  //       SelectedVideo(
  //         id: originalReel.id,
  //         path: originalReel.videoUrl.first,
  //       )
  //     ];
  //   }
  //
  //   /// 👉 IMAGE CASE
  //   else if (originalReel.image.isNotEmpty) {
  //     images = originalReel.image
  //         .map(
  //           (img) => SelectedImage(
  //         id: originalReel!.id,
  //         path: img,
  //       ),
  //     )
  //         .toList();
  //   }
  //
  //   /// ❌ अगर दोनों empty → stop
  //   if (images.isEmpty && videos.isEmpty) return;
  //
  //   /// ✅ Background upload
  //   Future(() async {
  //     try {
  //       await CreatePostService.submitStory(
  //         context: context,
  //         images: images,
  //         videos: videos,
  //
  //         title: originalReel?.title ?? '',
  //         caption: originalReel?.caption ?? '',
  //         hashtags: originalReel?.hashtag ?? '',
  //
  //         location: null,
  //         locationLat: null,
  //         locationLng: null,
  //         link: null,
  //
  //         isVisibility: true,
  //
  //         selectedMusic: null,
  //         trackId: originalReel?.trackId,
  //         songImage: null,
  //
  //         effectImage: null,
  //         effectName: null,
  //
  //         taggedUserIds: const [],
  //
  //         isPostingNotifier: isPostingNotifier,
  //
  //         voteEnabled: false,
  //         voteOptions: null,
  //         voteExpiry: null,
  //
  //         contentType: reel.ContentType.none,
  //
  //         emotionTag: null,
  //         moodBackground: null,
  //
  //         audioPath: null,
  //         audioBg: null,
  //       );
  //     } catch (e) {
  //       debugPrint("Story upload error: $e");
  //     }
  //   });
  //
  //   AppSnackbar.showSuccess('Added to story', context: context);
  // }

  Future<void> _onAddToStory() async {
    await _trackShare();

    print("🔥 ADD TO STORY CLICKED");

    if (widget.realPostId == null) {
      print("❌ realPostId NULL");

      AppSnackbar.showError(
        'Unable to add to story',
        context: context,
      );
      return;
    }

    final reelProvider =
    Provider.of<SocialReelProvider>(
      context,
      listen: false,
    );

    Reel? originalReel;

    try {
      originalReel = reelProvider.reels.firstWhere(
            (reel) => reel.realPostId == widget.realPostId,
      );

      print("✅ REEL FOUND");
      print("✅ Reel ID => ${originalReel.id}");
      print("✅ Reel Title => ${originalReel.title}");
      print("✅ Reel Images => ${originalReel.image}");
      print("✅ Reel Videos => ${originalReel.videoUrl}");
    } catch (e) {
      print("❌ REEL FIND ERROR => $e");
      return;
    }

    if (originalReel == null) {
      print("❌ originalReel NULL");
      return;
    }

    /// ✅ FIRST SHOW POPUP
    _showStoryDownloadConfirmation(originalReel);
  }

  // void _showStoryDownloadConfirmation(Reel originalReel) {
  //   bool allowStoryDownload = false;
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: const Color(0xFF1E1E1E),
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(24.r),
  //       ),
  //     ),
  //     builder: (ctx) {
  //       return StatefulBuilder(
  //         builder: (context, setModalState) {
  //           return SafeArea(
  //             child: Padding(
  //               padding: EdgeInsets.only(
  //                 left: 16.w,
  //                 right: 16.w,
  //                 bottom:
  //                 MediaQuery.of(context).viewInsets.bottom + 16.h,
  //                 top: 12.h,
  //               ),
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //
  //                   /// HANDLE
  //                   Container(
  //                     width: 40.w,
  //                     height: 4.h,
  //                     margin: EdgeInsets.only(bottom: 16.h),
  //                     decoration: BoxDecoration(
  //                       color: Colors.white30,
  //                       borderRadius:
  //                       BorderRadius.circular(10.r),
  //                     ),
  //                   ),
  //
  //                   /// TITLE
  //                   Text(
  //                     "Story Download Settings",
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 16.sp,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //
  //                   SizedBox(height: 16.h),
  //
  //                   /// CHECKBOX
  //                   GestureDetector(
  //                     onTap: () {
  //                       setModalState(() {
  //                         allowStoryDownload =
  //                         !allowStoryDownload;
  //                       });
  //                     },
  //                     child: Container(
  //                       padding: EdgeInsets.symmetric(
  //                         horizontal: 14.w,
  //                         vertical: 14.h,
  //                       ),
  //                       decoration: BoxDecoration(
  //                         color: const Color(0xFF2A2A2A),
  //                         borderRadius:
  //                         BorderRadius.circular(14.r),
  //                       ),
  //                       child: Row(
  //                         children: [
  //
  //                           AnimatedContainer(
  //                             duration: const Duration(
  //                                 milliseconds: 200),
  //                             width: 22.w,
  //                             height: 22.w,
  //                             decoration: BoxDecoration(
  //                               color: allowStoryDownload
  //                                   ? const Color(0xFF7B61FF)
  //                                   : Colors.transparent,
  //                               borderRadius:
  //                               BorderRadius.circular(6.r),
  //                               border: Border.all(
  //                                 color: allowStoryDownload
  //                                     ? const Color(0xFF7B61FF)
  //                                     : Colors.white54,
  //                                 width: 1.5,
  //                               ),
  //                             ),
  //                             child: allowStoryDownload
  //                                 ? Icon(
  //                               Icons.check,
  //                               color: Colors.white,
  //                               size: 16.w,
  //                             )
  //                                 : null,
  //                           ),
  //
  //                           SizedBox(width: 12.w),
  //
  //                           Expanded(
  //                             child: Text(
  //                               "Allow users to download this story",
  //                               style: TextStyle(
  //                                 color: Colors.white,
  //                                 fontSize: 13.sp,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ),
  //
  //                   SizedBox(height: 20.h),
  //
  //                   /// CONTINUE BUTTON
  //                   GestureDetector(
  //                     onTap: () async {
  //                       Navigator.pop(context);
  //
  //                       /// ✅ CLOSE SHARE SHEET
  //                       Navigator.pop(this.context);
  //
  //                       /// ✅ INSTANT NAVIGATION
  //                       final timestamp =
  //                           DateTime.now().millisecondsSinceEpoch;
  //
  //                       this.context.go(
  //                         '${AppRoutes.socialNavigation}?refresh=true&t=$timestamp',
  //                       );
  //
  //                       /// ✅ NOTIFIER
  //                       final ValueNotifier<bool>
  //                       isPostingNotifier =
  //                       ValueNotifier(false);
  //
  //                       /// ✅ MEDIA HOLDERS
  //                       List<SelectedImage> images = [];
  //                       List<SelectedVideo> videos = [];
  //
  //                       /// =========================
  //                       /// VIDEO CASE
  //                       /// =========================
  //                       if (originalReel.videoUrl.isNotEmpty) {
  //                         videos = originalReel.videoUrl
  //                             .map(
  //                               (video) => SelectedVideo(
  //                             id: originalReel.id,
  //                             path: video,
  //                           ),
  //                         )
  //                             .toList();
  //                       }
  //
  //                       /// =========================
  //                       /// IMAGE CASE
  //                       /// =========================
  //                       else if (originalReel.image.isNotEmpty) {
  //                         images = originalReel.image
  //                             .map(
  //                               (img) => SelectedImage(
  //                             id: originalReel!.id,
  //                             path: img,
  //                           ),
  //                         )
  //                             .toList();
  //                       }
  //
  //                       /// ❌ NO MEDIA
  //                       if (images.isEmpty &&
  //                           videos.isEmpty) {
  //                         AppSnackbar.showError(
  //                           'No media found',
  //                           context: this.context,
  //                         );
  //                         return;
  //                       }
  //
  //                       /// ✅ BACKGROUND STORY UPLOAD
  //                       Future(() async {
  //                         try {
  //                           await CreatePostService.submitStory(
  //                             context: this.context,
  //
  //                             images: images,
  //                             videos: videos,
  //
  //                             title:
  //                             originalReel.title ?? '',
  //
  //                             caption:
  //                             originalReel.caption ?? '',
  //
  //                             hashtags:
  //                             originalReel.hashtag ?? '',
  //
  //                             location: null,
  //                             locationLat: null,
  //                             locationLng: null,
  //
  //                             link: null,
  //
  //                             isVisibility: true,
  //
  //                             selectedMusic: null,
  //
  //                             trackId:
  //                             originalReel.trackId,
  //
  //                             songImage: null,
  //
  //                             effectImage: null,
  //                             effectName: null,
  //
  //                             taggedUserIds: const [],
  //
  //                             isPostingNotifier:
  //                             isPostingNotifier,
  //
  //                             voteEnabled: false,
  //                             voteOptions: null,
  //                             voteExpiry: null,
  //
  //                             contentType:
  //                             reel.ContentType.none,
  //
  //                             emotionTag: null,
  //                             moodBackground: null,
  //
  //                             audioPath: null,
  //                             audioBg: null,
  //
  //                             /// ✅ MAIN THING
  //                             allowDownload:
  //                             allowStoryDownload,
  //                           );
  //
  //                           debugPrint(
  //                             "✅ Story uploaded successfully",
  //                           );
  //                         } catch (e) {
  //                           debugPrint(
  //                             "❌ Story upload error: $e",
  //                           );
  //                         }
  //                       });
  //
  //                       AppSnackbar.showSuccess(
  //                         'Added to story',
  //                         context: this.context,
  //                       );
  //                     },
  //                     child: Container(
  //                       width: double.infinity,
  //                       height: 48.h,
  //                       decoration: BoxDecoration(
  //                         borderRadius:
  //                         BorderRadius.circular(14.r),
  //                         gradient: const LinearGradient(
  //                           colors: [
  //                             Color(0xFF6C63FF),
  //                             Color(0xFF9D4EDD),
  //                           ],
  //                         ),
  //                       ),
  //                       child: Center(
  //                         child: Text(
  //                           "Continue",
  //                           style: TextStyle(
  //                             color: Colors.white,
  //                             fontSize: 14.sp,
  //                             fontWeight: FontWeight.w600,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   SizedBox(height: 8.h),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
  void _showStoryDownloadConfirmation(
      Reel originalReel,
      ) {
    bool allowStoryDownload = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  bottom:
                  MediaQuery.of(context)
                      .viewInsets
                      .bottom +
                      16.h,
                  top: 12.h,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// HANDLE
                    Container(
                      width: 40.w,
                      height: 4.h,
                      margin: EdgeInsets.only(
                        bottom: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius:
                        BorderRadius.circular(
                          10.r,
                        ),
                      ),
                    ),

                    /// TITLE
                    Text(
                      "Story Download Settings",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    /// DOWNLOAD OPTION
                    GestureDetector(
                      onTap: () {
                        setModalState(() {
                          allowStoryDownload =
                          !allowStoryDownload;
                        });

                        print(
                          "🔥 allowStoryDownload => $allowStoryDownload",
                        );
                      },
                      child: Container(
                        padding:
                        EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color:
                          const Color(0xFF2A2A2A),
                          borderRadius:
                          BorderRadius.circular(
                            14.r,
                          ),
                        ),
                        child: Row(
                          children: [

                            AnimatedContainer(
                              duration:
                              const Duration(
                                milliseconds: 200,
                              ),
                              width: 22.w,
                              height: 22.w,
                              decoration:
                              BoxDecoration(
                                color:
                                allowStoryDownload
                                    ? const Color(
                                  0xFF7B61FF,
                                )
                                    : Colors
                                    .transparent,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  6.r,
                                ),
                                border: Border.all(
                                  color:
                                  allowStoryDownload
                                      ? const Color(
                                    0xFF7B61FF,
                                  )
                                      : Colors
                                      .white54,
                                  width: 1.5,
                                ),
                              ),
                              child:
                              allowStoryDownload
                                  ? Icon(
                                Icons.check,
                                color:
                                Colors
                                    .white,
                                size: 16.w,
                              )
                                  : null,
                            ),

                            SizedBox(width: 12.w),

                            Expanded(
                              child: Text(
                                "Allow users to download this story",
                                style:
                                TextStyle(
                                  color:
                                  Colors.white,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// CONTINUE BUTTON
                    GestureDetector(
                      onTap: () async {

                        print("🔥 CONTINUE CLICKED");

                        final router = GoRouter.of(this.context);
                        final storyAllowDownload = allowStoryDownload;

                        Navigator.pop(context);

                        final ValueNotifier<bool>
                        isPostingNotifier =
                        ValueNotifier(false);

                        List<SelectedImage>
                        images = [];

                        List<SelectedVideo>
                        videos = [];
                        //
                        // /// =====================
                        // /// VIDEO CASE
                        // /// =====================
                        // if (originalReel
                        //     .videoUrl
                        //     .isNotEmpty) {
                        //
                        //   print(
                        //     "🎥 VIDEO STORY CASE",
                        //   );
                        //
                        //   videos = originalReel
                        //       .videoUrl
                        //       .map(
                        //         (video) =>
                        //         SelectedVideo(
                        //           id: originalReel!
                        //               .id,
                        //           path: video,
                        //         ),
                        //   )
                        //       .toList();
                        //
                        //   print(
                        //     "🎥 Videos Count => ${videos.length}",
                        //   );
                        // }
                        /// =====================
                        /// VIDEO CASE
                        /// =====================
                        if (originalReel.videoUrl.isNotEmpty) {

                          print("🎥 VIDEO STORY CASE");

                          try {

                            final videoUrl =
                                originalReel.videoUrl.first;

                            print("🌍 DOWNLOAD URL => $videoUrl");

                            final tempDir =
                            await getTemporaryDirectory();

                            final localPath =
                                '${tempDir.path}/story_video_${DateTime.now().millisecondsSinceEpoch}.mp4';

                            print("📂 LOCAL PATH => $localPath");

                            /// DOWNLOAD FILE
                            await Dio().download(
                              videoUrl,
                              localPath,
                            );

                            print("✅ VIDEO DOWNLOADED");

                            final file = File(localPath);

                            print("📁 FILE EXISTS => ${file.existsSync()}");

                            print("📁 FILE SIZE => ${await file.length()}");

                            videos = [
                              SelectedVideo(
                                id: originalReel.id,
                                path: localPath,
                              ),
                            ];

                            print(
                              "🎥 FINAL VIDEO PATH => ${videos.first.path}",
                            );

                          } catch (e) {

                            print("❌ VIDEO DOWNLOAD ERROR => $e");

                            AppSnackbar.showError(
                              'Failed to prepare story video',
                            );

                            return;
                          }
                        }

                        /// =====================
                        /// IMAGE CASE
                        /// =====================
                        else if (originalReel
                            .image
                            .isNotEmpty) {

                          print(
                            "🖼 IMAGE STORY CASE",
                          );

                          images = originalReel
                              .image
                              .map(
                                (img) =>
                                SelectedImage(
                                  id: originalReel!
                                      .id,
                                  path: img,
                                ),
                          )
                              .toList();

                          print(
                            "🖼 Images Count => ${images.length}",
                          );
                        }

                        /// =====================
                        /// EMPTY CASE
                        /// =====================
                        if (images.isEmpty &&
                            videos.isEmpty) {

                          print(
                            "❌ NO MEDIA FOUND",
                          );

                          AppSnackbar.showError(
                            'No media found',
                          );

                          return;
                        }

                        if (mounted) {
                          Navigator.pop(this.context);
                        }

                        /// ✅ INSTANT NAVIGATION
                        final timestamp =
                            DateTime.now()
                                .millisecondsSinceEpoch;

                        router.go(
                          '${AppRoutes.socialNavigation}?refresh=true&t=$timestamp',
                        );

                        print(
                          "🚀 STORY UPLOAD START",
                        );

                        /// ✅ BACKGROUND UPLOAD
                        Future(() async {
                          final uploadContext =
                              navigatorKey.currentContext;
                          if (uploadContext == null ||
                              !uploadContext.mounted) {
                            return;
                          }

                          try {

                            print(
                              "📤 CALLING submitStory API",
                            );

                            await CreatePostService
                                .submitStory(
                              context: uploadContext,

                              images: images,

                              videos: videos,

                              title:
                              originalReel
                                  .title ??
                                  '',

                              caption:
                              originalReel
                                  .caption ??
                                  '',

                              hashtags:
                              originalReel
                                  .hashtag ??
                                  '',

                              location: null,
                              locationLat:
                              null,
                              locationLng:
                              null,

                              link: null,

                              isVisibility:
                              true,

                              selectedMusic:
                              null,

                              trackId:
                              originalReel
                                  .trackId,

                              songImage:
                              null,

                              effectImage:
                              null,

                              effectName:
                              null,

                              taggedUserIds:
                              const [],

                              isPostingNotifier:
                              isPostingNotifier,

                              voteEnabled:
                              false,

                              voteOptions:
                              null,

                              voteExpiry:
                              null,

                              contentType:
                              reel
                                  .ContentType
                                  .none,

                              emotionTag:
                              null,

                              moodBackground:
                              null,

                              audioPath:
                              null,

                              audioBg:
                              null,

                              allowDownload:
                              storyAllowDownload,
                            );

                            print(
                              "✅ STORY UPLOAD SUCCESS",
                            );

                          } catch (e) {

                            print(
                              "❌ STORY UPLOAD ERROR => $e",
                            );

                            AppSnackbar.showError(
                              'Failed to add to story',
                            );
                          }
                        });
                      },
                      child: Container(
                        width: double.infinity,
                        height: 48.h,
                        decoration: BoxDecoration(
                          borderRadius:
                          BorderRadius.circular(
                            14.r,
                          ),
                          gradient:
                          const LinearGradient(
                            colors: [
                              Color(0xFF6C63FF),
                              Color(0xFF9D4EDD),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            "Continue",
                            style: TextStyle(
                              color:
                              Colors.white,
                              fontSize: 14.sp,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  void _onReport() {
    if (widget.realPostId == null) return;

    Navigator.of(context).pop();
    context.push(
      AppRoutes.reportIssue,
      extra: {'realPostId': widget.realPostId},
    );
  }
  // void _saveToFile() {
  //   if (mounted) {
  //     Navigator.of(context).pop();
  //     AppSnackbar.showInfo('Saved', context: context);
  //   }
  // }

  Future<void> _onNotInterested() async {
    if (widget.realPostId == null) return;
    final provider = context.read<SocialReelProvider>();
    Navigator.of(context).pop();
    provider.toggleNotInterestedLocal(widget.realPostId!);
    await provider.markNotInterestedPost(realPostId: widget.realPostId!);
  }

  Future<void> _onSaveVideo() async {
    await _saveToFile();
  }

  Future<void> _saveToFile() async {
    try {
      if (widget.realPostId == null) {
        AppSnackbar.showError('Unable to download', context: context);
        return;
      }

      final reelProvider = context.read<SocialReelProvider>();
      final downloadContext = Navigator.of(context).context;

      Navigator.of(context).pop();

      await MediaDownloadService.download(
        context: downloadContext,
        reelProvider: reelProvider,
        realPostId: widget.realPostId!,
      );

    } catch (e) {
      debugPrint("Download error: $e");
      if (mounted) {
        AppSnackbar.showError('Download failed', context: context);
      }
    }
  }

  void _onInvite() {
    _trackShare();
    if (mounted) {
      Navigator.of(context).pop();
      AppSnackbar.showSuccess('Invite sent', context: context);
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: const Color(0xFF111111),
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
  //     ),
  //     child: ClipRRect(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
  //       child: BackdropFilter(
  //         filter: ImageFilter.blur(sigmaX: 13.5, sigmaY: 13.5),
  //         child: Container(
  //           color: const Color(0xFF111111),
  //           child: SafeArea(
  //             top: false,
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 _buildHeader(),
  //                 Flexible(
  //                   child: SingleChildScrollView(
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         _buildSearchBar(),
  //                         _buildFriendsSection(),
  //                         _buildAppsSection(),
  //                         _buildActionsSection(),
  //                         SizedBox(height: 24.h),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }


  Future<void> _openInstagram() async {
    await _trackShare();

    final Uri uri = Uri.parse(
      "https://www.instagram.com/",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppSnackbar.showError("Instagram not available", context: context);
    }
  }
  Future<void> _openWhatsApp() async {
    await _trackShare();

    final Uri uri = Uri.parse(
      "https://wa.me/?text=${Uri.encodeComponent(widget.shareText)}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openFacebook() async {
    await _trackShare();

    final Uri uri = Uri.parse(
      "https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(widget.shareText)}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openMessenger() async {
    await _trackShare();

    final Uri uri = Uri.parse(
      "fb-messenger://share/?link=${Uri.encodeComponent(widget.shareText)}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _openFacebook(); // fallback
    }
  }

  Future<void> _openTelegram() async {
    await _trackShare();

    final Uri uri = Uri.parse(
      "https://t.me/share/url?url=${Uri.encodeComponent(widget.shareText)}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openSMS() async {
    await _trackShare();

    final Uri uri = Uri.parse(
      "sms:?body=${Uri.encodeComponent(widget.shareText)}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Divider(
                color: Colors.white.withOpacity(0.3), // subtle line
                thickness: 1,
              ),
              /// 🔍 SEARCH BAR (FIXED UI)
              // if (_showSearch)
              //   Padding(
              //     padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 6.h),
              //     child: Container(
              //       height: 48.h,
              //       decoration: BoxDecoration(
              //         color: const Color(0xFF2A2A2A),
              //         borderRadius: BorderRadius.circular(30.r),
              //         border: Border.all(color: Colors.white24),
              //       ),
              //       child: Row(
              //         children: [
              //           SizedBox(width: 12.w),
              //           Icon(Icons.search, color: Colors.white54, size: 20),
              //
              //           // Expanded(
              //           //   child: TextField(
              //           //     controller: _searchController,
              //           //     autofocus: true,
              //           //     style: const TextStyle(color: Colors.white),
              //           //     decoration: const InputDecoration(
              //           //       hintText: "Search friends",
              //           //       hintStyle: TextStyle(color: Colors.white54),
              //           //       border: InputBorder.none,
              //           //     ),
              //           //   ),
              //           // ),
              //           Expanded(
              //             child: TextField(
              //               controller: _searchController,
              //               autofocus: true,
              //               style: const TextStyle(color: Colors.white),
              //               decoration: const InputDecoration(
              //                 hintText: "Search friends",
              //                 hintStyle: TextStyle(color: Colors.white54),
              //
              //                 border: InputBorder.none,
              //                 enabledBorder: InputBorder.none,
              //                 focusedBorder: InputBorder.none,
              //                 disabledBorder: InputBorder.none,
              //                 errorBorder: InputBorder.none,
              //               ),
              //             ),
              //           ),
              //
              //           GestureDetector(
              //             onTap: () {
              //               setState(() {
              //                 _showSearch = false;
              //                 _searchController.clear();
              //                 _filteredFriends = _friends;
              //               });
              //             },
              //             child: Padding(
              //               padding: EdgeInsets.symmetric(horizontal: 12.w),
              //               child: Icon(Icons.close, color: Colors.white),
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),

              SizedBox(height: 6.h),

              /// 👥 FRIENDS
              _buildFriendsSection(),
              Divider(
                color: Colors.white.withOpacity(0.3), // subtle line
                thickness: 1,
              ),
              SizedBox(height: 6.h),

              /// 🌐 SOCIAL
              _buildAppsSection(),
              _buildActionsSection(),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildActionsHorizontal() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
      child: SizedBox(
        height: 100.h,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _socialItem(Icons.flag, "Report", _onReport,
                bgColor: Colors.grey),

            _socialItem(Icons.block, "Not Interested", () {},
                bgColor: Colors.grey),

            _socialItem(Icons.download, "Download", () {},
                bgColor: Colors.grey),

            _socialItem(Icons.auto_stories, "Add Story", _onAddToStory,
                bgColor: Colors.grey),
          ],
        ),
      ),
    );
  }
  // Widget _socialItem(
  //     IconData icon,
  //     String label,
  //     VoidCallback onTap, {
  //       required Color bgColor,
  //     }) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       width: 72.w,
  //       margin: EdgeInsets.only(right: 12.w),
  //       child: Column(
  //         children: [
  //           Container(
  //             width: 60.w,
  //             height: 60.w,
  //             decoration: BoxDecoration(
  //               color: bgColor,
  //               shape: BoxShape.circle,
  //             ),
  //             child: Icon(icon, color: Colors.white),
  //           ),
  //           SizedBox(height: 6.h),
  //           Text(
  //             label,
  //             maxLines: 1,overflow: TextOverflow.ellipsis,
  //             style: TextStyle(color: Colors.white, fontSize: 9.sp),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _socialItem(
  //     IconData? icon,
  //     String label,
  //     VoidCallback onTap, {
  //       required Color bgColor,
  //       String? svgPath,
  //     }) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       width: 72.w,
  //       margin: EdgeInsets.only(right: 12.w),
  //       child: Column(
  //         children: [
  //           Container(
  //             width: 60.w,
  //             height: 60.w,
  //             decoration: BoxDecoration(
  //               color: bgColor,
  //               shape: BoxShape.circle,
  //             ),
  //             child: Center(
  //               child: svgPath != null
  //                   ? Image.asset(
  //                 svgPath,
  //                 width: 26.w,
  //                 height: 26.w,
  //                 // colorFilter: const ColorFilter.mode(
  //                 //   Colors.white,
  //                 //   BlendMode.srcIn,
  //                 // ),
  //               )
  //                   : Icon(icon, color: Colors.white),
  //               //
  //               // child: svgPath != null
  //               //     ? SvgPicture.asset(
  //               //   svgPath,
  //               //   width: 26.w,
  //               //   height: 26.w,
  //               // )
  //               //     : Icon(icon, color: Colors.white),
  //             ),
  //           ),
  //           SizedBox(height: 6.h),
  //           Text(
  //             label,
  //             maxLines: 1,
  //             overflow: TextOverflow.ellipsis,
  //             style: TextStyle(color: Colors.white, fontSize: 9.sp),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _socialItem(
      IconData? icon,
      String label,
      VoidCallback onTap, {
        required Color bgColor,
        String? svgPath,
        String? imagePath, // ✅ NEW
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 49.w,
        margin: EdgeInsets.only(right: 12.w),
        child: Column(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: imagePath != null
                    ? Image.asset(
                  imagePath,
                  width: 38.w,
                  height: 38.w,
                  fit: BoxFit.contain,
                )
                    : svgPath != null
                    ? SvgPicture.asset(
                  svgPath,
                  width: 36.w,
                  height: 36.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                )
                    : Icon(icon, color: Colors.white,size: 38,),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white, fontSize: 9.sp),
            ),
          ],
        ),
      ),
    );
  }
  // bool _showSearch = false;

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
      child: Row(
        children: [
          // const Spacer(),
          /// 🔍 SEARCH ICON (TOP RIGHT)
          GestureDetector(
            onTap: () {
              // setState(() {
              //   _showSearch = true;
              // });
                SendToFriendsSheet.show(
                  context,
                  friends: _friends,
                  shareText: widget.shareText,
                  realPostId: widget.realPostId,
                );


              // showDialog(
              //   context: context,
              //   builder: (_) => AlertDialog(
              //     backgroundColor: Colors.black,
              //     content: TextField(
              //       controller: _searchController,
              //       style: TextStyle(color: Colors.white),
              //       decoration: InputDecoration(
              //         hintText: "Search friends",
              //         hintStyle: TextStyle(color: Colors.white54),
              //       ),
              //     ),
              //   ),
              // );
            },
            child: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Icon(Icons.search, color: Colors.white),
            ),
          ),
          const Spacer(),


          Center(
            child: Text(
              "Send to",
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const Spacer(),


          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailPlaceholder() {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Icon(Icons.play_circle_outline, color: Colors.white70, size: 24.w),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 0),
      child: Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
        child: TextField(
          controller: _searchController,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: 'Find friends',
            hintStyle: GoogleFonts.inter(
              fontSize: 14.sp,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 14.w, right: 8.w),
              child: Icon(
                Icons.search_rounded,
                size: 22.w,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 12.h,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFriendsSection() {
    if (_isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Center(child: const CustomGifLoader())
      );
    }
    // if (_filteredFriends.isEmpty) {
    //   return const SizedBox.shrink();
    // }
    return Padding(
      padding: EdgeInsets.fromLTRB(11.w, 2.h, 11.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 105.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              // itemCount: _filteredFriends.length,
              itemCount: _filteredFriends.length + 1,
              separatorBuilder: (_, __) => SizedBox(width: 18.w),
              // itemBuilder: (context, index) {
              //   final friend = _filteredFriends[index];
              //   return _FriendCard(
              //     friend: friend,
              //     onTap: () => _onFriendTap(friend),
              //   );
              // },
                itemBuilder: (context, index) {
                  if (index == _filteredFriends.length) {
                    return _InviteCard(onTap: _openInviteSheet);
                  }

                  final friend = _filteredFriends[index];
                  return _FriendCard(
                    friend: friend,
                    onTap: () => _onFriendTap(friend),
                  );
                }
            ),
          ),
        ],
      ),
    );
  }

  // void _openInviteSheet() {
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.black,
  //     builder: (_) {
  //       return Container(
  //         padding: const EdgeInsets.all(16),
  //         child: Wrap(
  //           children: [
  //             ListTile(
  //               leading: Icon(Icons.link, color: Colors.white),
  //               title: Text("Copy Link", style: TextStyle(color: Colors.white)),
  //               onTap: _copyLink,
  //             ),
  //             ListTile(
  //               leading: Icon(Icons.message, color: Colors.green),
  //               title: Text("WhatsApp", style: TextStyle(color: Colors.white)),
  //               onTap: _openWhatsApp,
  //             ),
  //             ListTile(
  //               leading: Icon(Icons.facebook, color: Colors.blue),
  //               title: Text("Facebook", style: TextStyle(color: Colors.white)),
  //               onTap: _openFacebook,
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  void _openInviteSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF111111),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// HEADER
                  Row(
                    children: [
                      const Spacer(),
                      const Text(
                        "Invite friends",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close, color: Colors.white),
                      )
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// DESCRIPTION
                  Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.share,
                            color: Colors.white, size: 40),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Invite your friends to chat",
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "They will automatically follow you after joining",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  /// 🔥 SAME SOCIAL SECTION (NO REPOST)
                  SizedBox(
                    height: 95,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [

                        _socialItem(
                          null,
                          "WhatsApp",
                          _openWhatsApp,
                          bgColor: Colors.green,
                          imagePath: "assets/icons/social/WhatsApp_icon.png",
                        ),

                        _socialItem(
                          Icons.link,
                          "Copy link",
                          _copyLink,
                          bgColor: Colors.blue,
                        ),

                        _socialItem(
                          Icons.messenger,
                          "Messenger",
                          _openMessenger,
                          bgColor: Colors.blueAccent,
                        ),

                        _socialItem(
                          Icons.facebook,
                          "Facebook",
                          _openFacebook,
                          bgColor: Colors.blue,
                        ),

                        /// 🆕 Telegram
                        _socialItem(
                          Icons.send,
                          "Telegram",
                          _openTelegram,
                          bgColor: const Color(0xFF229ED9),
                        ),

                        /// 🆕 SMS
                        _socialItem(
                          Icons.sms,
                          "SMS",
                          _openSMS,
                          bgColor: Colors.green,
                        ),

                        /// 🆕 More (System Share)
                        _socialItem(
                          Icons.more_horiz,
                          "More",
                          _shareToOtherApps,
                          bgColor: Colors.grey,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  // Widget _buildAppsSection() {
  //   return Padding(
  //     padding: EdgeInsets.fromLTRB(11.w, 0, 11.w, 20.h),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         SizedBox(
  //           height: 90.h,
  //           child: ListView(
  //             scrollDirection: Axis.horizontal,
  //             children: [
  //               _AppShareCard(
  //                 label: 'More',
  //                 icon: Icons.share,
  //                 onTap: _shareToOtherApps,
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildAppsSection() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 0.h),
      child: SizedBox(
        height: 95.h,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [

            _socialItem(Icons.repeat, "Repost", _onRepost,
                bgColor: Colors.orange),

            /// ✅ WHATSAPP SVG
            _socialItem(
              null,
              "WhatsApp",
              _openWhatsApp,
              // bgColor: Colors.white,
              bgColor: Colors.green,
              svgPath: "assets/icons/social/whatsupp.svg",
              imagePath: "assets/icons/social/WhatsApp_icon.png"
            ),

            _socialItem(Icons.add_link_rounded, "Copy link", _copyLink,
                bgColor: Colors.blue),

            _socialItem(Icons.history, "Status", _openWhatsApp,
                bgColor: Colors.green),

            _socialItem(Icons.messenger, "Messenger", _openMessenger,
                bgColor: Colors.blueAccent),

            _socialItem(Icons.facebook, "Facebook", _openFacebook,
                bgColor: Colors.blue),
            _socialItem(
              null,
              "Instagram",
              _openInstagram,
              bgColor: const Color(0xFFE1306C), // ✅ insta color
              imagePath: "assets/icons/social/instagram.png",
              svgPath: "assets/icons/social/insta.svg", // 👈 add asset
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
      child: SizedBox(
        height: 95.h,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _actionItem(Icons.flag, "Report", () => _onReport()),
            if (!_isCurrentUserOwner)
              _actionItem(
                Icons.heart_broken,
                "Not\ninterested",
                _onNotInterested,
              ),
            _actionItem(Icons.download, "Save Video", _onSaveVideo),

            _actionItem(Icons.add_circle_outline, "Add to\nStory", _onAddToStory),

            _actionItem(Icons.cast, "Cast", () {}),

            // _actionItem(Icons.help_outline, "Why This\nPost", () {}),
            _actionItem(
              Icons.help_outline,
              "Why This\nPost",
                  () async {
                Navigator.of(context).pop();

                final description = await _showWhyPostBottomSheet(context);

                if (description != null && description.trim().isNotEmpty) {
                  debugPrint("Why This Post Feedback => $description");

                  /// SAME API CALL HERE
                  /// jo SocialMoreOptionsBottomSheet me use ho rahi hai
                  ///
                  /// Example:
                  // await context.read<SocialReelProvider>().whyThisPost(
                  //   realPostId: widget.realPostId!,
                  //   description: description,
                  // );

                  AppSnackbar.showSuccess(
                    'Feedback submitted',
                    context: context,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
  Widget _actionItem(
      IconData icon,
      String label,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 49.w, // ✅ SAME WIDTH AS BEFORE
        margin: EdgeInsets.only(right: 12.w),
        child: Column(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: const BoxDecoration(
                color: Colors.white, // ✅ WHITE BG
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: Colors.black, // ✅ BLACK ICON
                  size: 35, // ✅ balanced size
                  weight: 700, // 🔥 bold feel
                ),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 9.sp,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<String?> _showWhyPostBottomSheet(BuildContext context) async {
    final descriptionController = TextEditingController();

    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) => _WhyPostBottomSheet(
        descriptionController: descriptionController,
      ),
    );
  }

}

// class _WhyPostBottomSheet extends StatelessWidget {
//   const _WhyPostBottomSheet({
//     required this.descriptionController,
//   });
//
//   final TextEditingController descriptionController;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF111111),
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(20.r),
//         ),
//       ),
//       child: SafeArea(
//         top: false,
//         child: Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               /// Drag Handle
//               Container(
//                 margin: EdgeInsets.only(top: 6.5.h),
//                 width: 40.w,
//                 height: 4.h,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF9B9B9B),
//                   borderRadius: BorderRadius.circular(4.r),
//                 ),
//               ),
//
//               /// Main Container
//               Container(
//                 margin: EdgeInsets.only(
//                   top: 15.h,
//                   left: 10.w,
//                   right: 10.w,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF353536),
//                   borderRadius: BorderRadius.vertical(
//                     top: Radius.circular(20.r),
//                   ),
//                 ),
//                 padding: EdgeInsets.all(20.w),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     /// Title
//                     Text(
//                       'Why this post?',
//                       style: TextStyle(
//                         fontSize: 18.sp,
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//
//                     SizedBox(height: 20.h),
//
//                     /// TextField
//                     TextField(
//                       controller: descriptionController,
//                       maxLines: 4,
//                       style: TextStyle(
//                         fontSize: 14.sp,
//                         color: Colors.white,
//                       ),
//                       decoration: InputDecoration(
//                         hintText: 'Please share your feedback...',
//                         hintStyle: TextStyle(
//                           fontSize: 14.sp,
//                           color: Colors.white.withOpacity(0.5),
//                         ),
//                         filled: true,
//                         fillColor: const Color(0xFF2A2A2A),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide.none,
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide.none,
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10.r),
//                           borderSide: BorderSide(
//                             color: Colors.white.withOpacity(0.3),
//                             width: 1,
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.all(12.w),
//                       ),
//                     ),
//
//                     SizedBox(height: 20.h),
//
//                     /// Buttons
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         TextButton(
//                           onPressed: () {
//                             Navigator.of(context).pop();
//                           },
//                           child: Text(
//                             'Cancel',
//                             style: TextStyle(
//                               fontSize: 14.sp,
//                               color: Colors.white.withOpacity(0.7),
//                             ),
//                           ),
//                         ),
//
//                         SizedBox(width: 16.w),
//
//                         TextButton(
//                           onPressed: () {
//                             final description =
//                             descriptionController.text.trim();
//
//                             Navigator.of(context).pop(description);
//                           },
//                           child: Text(
//                             'Submit',
//                             style: TextStyle(
//                               fontSize: 14.sp,
//                               color: Colors.blue,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//
//               SizedBox(height: 10.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

class _WhyPostBottomSheet extends StatefulWidget {
  const _WhyPostBottomSheet({
    required this.descriptionController,
  });

  final TextEditingController descriptionController;

  @override
  State<_WhyPostBottomSheet> createState() =>
      _WhyPostBottomSheetState();
}

class _WhyPostBottomSheetState
    extends State<_WhyPostBottomSheet> {

  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F10),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28.r),
          ),
        ),
        child: SafeArea(
          top: false,
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28.r),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 18,
                sigmaY: 18,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18.w,
                  14.h,
                  18.w,
                  18.h,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// HANDLE
                    Container(
                      width: 42.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// HEADER
                    Row(
                      children: [

                        Container(
                          width: 46.w,
                          height: 46.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF7B61FF),
                                Color(0xFF9D4EDD),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7B61FF)
                                    .withOpacity(0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 22.w,
                          ),
                        ),

                        SizedBox(width: 14.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Text(
                                "Why this post?",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              SizedBox(height: 3.h),

                              Text(
                                "Your feedback helps improve recommendations",
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),

                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 18.w,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 24.h),

                    /// TEXT FIELD
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.05),
                            Colors.white.withOpacity(0.02),
                          ],
                        ),
                      ),
                      child: TextField(
                        controller: widget.descriptionController,
                        maxLines: 5,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                          hintText:
                          "Tell us why you don't want to see this post...",
                          hintStyle: TextStyle(
                            color: Colors.white38,
                            fontSize: 13.sp,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 18.h,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 26.h),

                    /// BUTTONS
                    Row(
                      children: [

                        /// CANCEL
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              height: 52.h,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius:
                                BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: Colors.white12,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  "Cancel",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 14.w),

                        /// SUBMIT
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () async {

                              final text = widget
                                  .descriptionController.text
                                  .trim();

                              if (text.isEmpty) {
                                AppSnackbar.showError(
                                  "Please enter feedback",
                                  context: context,
                                );
                                return;
                              }

                              setState(() {
                                _isSubmitting = true;
                              });

                              await Future.delayed(
                                const Duration(milliseconds: 500),
                              );

                              if (!mounted) return;

                              Navigator.pop(context, text);
                            },
                            child: AnimatedContainer(
                              duration:
                              const Duration(milliseconds: 250),
                              height: 52.h,
                              decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(18.r),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6C63FF),
                                    Color(0xFF9D4EDD),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF7B61FF)
                                        .withOpacity(0.45),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isSubmitting
                                    ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child:
                                  const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [

                                    Icon(
                                      Icons.send_rounded,
                                      color: Colors.white,
                                      size: 18.w,
                                    ),

                                    SizedBox(width: 8.w),

                                    Text(
                                      "Submit Feedback",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight:
                                        FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 6.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// class _InviteCard extends StatelessWidget {
//   final VoidCallback onTap;
//
//   const _InviteCard({required this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         children: [
//           Container(
//             width: 62,
//             height: 62,
//             decoration: BoxDecoration(
//               color: Colors.grey[800],
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.person_add_alt_1_outlined, color: Colors.white),
//           ),
//           const SizedBox(height: 6),
//           const Text("Invite",
//               style: TextStyle(color: Colors.white, fontSize: 11)),
//         ],
//       ),
//     );
//   }
// }
class _InviteCard extends StatelessWidget {
  final VoidCallback onTap;

  const _InviteCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFF00C6FF), // blue
                  Color(0xFF7F00FF), // purple
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.person_add_alt_1_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Invite Friends\nto Chat",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
class SendToFriendsSheet extends StatefulWidget {
  final List<Friend> friends;
  final String shareText;
  final int? realPostId;
  final List<Friend>? preSelected;

  const SendToFriendsSheet({
    super.key,
    required this.friends,
    required this.shareText,
    this.realPostId,
    this.preSelected,
  });

  static void show(
    BuildContext context, {
    required List<Friend> friends,
    required String shareText,
    int? realPostId,
    List<Friend>? preSelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (_) => SendToFriendsSheet(
        friends: friends,
        shareText: shareText,
        realPostId: realPostId,
        preSelected: preSelected,
      ),
    );
  }

  @override
  State<SendToFriendsSheet> createState() => _SendToFriendsSheetState();
}

class _SendToFriendsSheetState extends State<SendToFriendsSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  List<Friend> _filtered = [];
  List<Friend> _selected = [];
  bool _isSending = false;

  final FocusNode _messageFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _filtered = widget.friends;

    /// ✅ PRE-SELECT FRIEND (IMPORTANT)
    _selected = widget.preSelected ?? [];

    _searchController.addListener(() {
      final q = _searchController.text.toLowerCase();
      setState(() {
        _filtered = widget.friends.where((f) {
          return f.fullName.toLowerCase().contains(q);
        }).toList();
      });
    });
  }

  void _toggleSelect(Friend f) {
    if (_isSending) return;
    setState(() {
      if (_selected.contains(f)) {
        _selected.remove(f);
      } else {
        _selected.add(f);
      }
    });
  }

  Future<void> _send() async {
    if (_selected.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    final msg = _messageController.text;
    final realPostId = widget.realPostId;
    var allSucceeded = true;

    if (realPostId != null) {
      final provider = context.read<SocialReelProvider>();
      for (final friend in _selected) {
        if (friend.userId <= 0) continue;
        final success = await provider.shareReel(
          realPostId: realPostId,
          status: true,
          shareTo: friend.userId,
        );
        if (!success) {
          allSucceeded = false;
        }
      }
    }

    if (!mounted) return;

    if (!allSucceeded) {
      setState(() => _isSending = false);
      AppSnackbar.showError(
        'Failed to send. Please try again.',
        context: context,
      );
      return;
    }

    Navigator.pop(context);

    AppSnackbar.showSuccess(
      "Sent to ${_selected.length} friends\nMessage: $msg",
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: !_isSending,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          child: Column(
            children: [

              /// HEADER
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Spacer(),
                    const Text("Send to",
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                    const Spacer(),
                    GestureDetector(
                      onTap: _isSending ? null : () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        color: _isSending ? Colors.white38 : Colors.white,
                      ),
                    )
                  ],
                ),
              ),

            /// SEARCH
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16),
            //   child: TextField(
            //     controller: _searchController,
            //     style: const TextStyle(color: Colors.white),
            //     decoration: InputDecoration(
            //       hintText: "Search",
            //       hintStyle: TextStyle(color: Colors.white54),
            //       filled: true,
            //       fillColor: Colors.grey[900],
            //       border: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(30),
            //         borderSide: BorderSide.none,
            //       ),
            //     ),
            //   ),
            // ),

            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 6.h),
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 10.w),
                    Icon(Icons.search, color: Colors.white54, size: 25),
                    SizedBox(width: 5.w),

                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: Colors.white,

                        decoration: const InputDecoration(
                          hintText: "Search friends",
                          hintStyle: TextStyle(color: Colors.white54),

                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _searchController,
                      builder: (_, TextEditingValue value, __) {
                        if (value.text.isEmpty) {
                          return const SizedBox(); // ❌ hide icon when typing
                        }
                        return GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() {
                              _filtered = widget.friends;
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Icon(Icons.close, color: Colors.white),
                          ),
                        );
                      },
                    ),

                    // GestureDetector(
                    //   onTap: () {
                    //     _searchController.clear();
                    //     setState(() {
                    //       _filtered = widget.friends;
                    //     });
                    //   },
                    //   child: Padding(
                    //     padding: EdgeInsets.symmetric(horizontal: 12.w),
                    //     child: Icon(Icons.close, color: Colors.white),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            /// LIST
            Expanded(
              child: ListView.builder(
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final f = _filtered[i];
                  final selected = _selected.contains(f);

                  return ListTile(
                    onTap: () => _toggleSelect(f),
                    leading: CircleAvatar(
                      child: Text(f.fullName[0]),
                    ),
                    title: Text(f.fullName,
                        style: const TextStyle(color: Colors.white)),
                    // trailing: Icon(
                    //   selected
                    //       ? Icons.radio_button_checked
                    //       : Icons.radio_button_off,
                    //   color: selected ? Colors.red : Colors.white54,
                    // ),
                    trailing: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6), // rectangle
                        border: Border.all(
                          color: selected ? Colors.red : Colors.white54,
                          width: 2,
                        ),
                        color: selected ? Colors.red : Colors.transparent,
                      ),
                      child: selected
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                  );
                },
              ),
            ),

            /// MESSAGE + EMOJI
            // Container(
            //   padding: const EdgeInsets.all(12),
            //   child: Column(
            //     children: [
            //       TextField(
            //         controller: _messageController,
            //         style: const TextStyle(color: Colors.white),
            //         decoration: InputDecoration(
            //           hintText: "Write a message...",
            //           hintStyle: TextStyle(color: Colors.white54),
            //           filled: true,
            //           fillColor: Colors.grey[900],
            //           border: OutlineInputBorder(
            //             borderRadius: BorderRadius.circular(12),
            //             borderSide: BorderSide.none,
            //           ),
            //         ),
            //       ),
            //
            //       const SizedBox(height: 8),
            //
            //       Row(
            //         mainAxisAlignment: MainAxisAlignment.spaceAround,
            //         children: const [
            //           Text("😂"),
            //           Text("😍"),
            //           Text("🔥"),
            //           Text("👍"),
            //           Text("🙏"),
            //         ],
            //       ),
            //
            //       const SizedBox(height: 10),
            //
            //       /// SEND BUTTON
            //       SizedBox(
            //         width: double.infinity,
            //         child: ElevatedButton(
            //           onPressed: _send,
            //           style: ElevatedButton.styleFrom(
            //             backgroundColor: Colors.red,
            //             padding: const EdgeInsets.symmetric(vertical: 14),
            //           ),
            //           child: const Text("Send"),
            //         ),
            //       )
            //     ],
            //   ),
            // )
            /// MESSAGE + EMOJI (PREMIUM + FUNCTIONAL)
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [

                  /// ✍️ MESSAGE FIELD
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: Colors.white,
                      focusNode: _messageFocus, // ✅ IMPORTANT

                      maxLines: null,

                      decoration: const InputDecoration(
                        hintText: "Write a message...",
                        hintStyle: TextStyle(color: Colors.white54),

                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// 😊 EMOJI PICKER (SCROLLABLE + CLICK INSERT)
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        "😂","😍","🔥","👍","🙏","😎","🥺","🎉","💯","❤️"
                      ].map((emoji) {
                        return GestureDetector(
                          onTap: () => _addEmoji(emoji),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// 🚀 SEND BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          _isSending || _selected.isEmpty ? null : _send,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandRed,
                        disabledBackgroundColor:
                            AppColors.brandRed.withValues(alpha: 0.7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isSending
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Send",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
  // void _addEmoji(String emoji) {
  //   final text = _messageController.text;
  //   final selection = _messageController.selection;
  //
  //   final newText = text.replaceRange(
  //     selection.start,
  //     selection.end,
  //     emoji,
  //   );
  //
  //   _messageController.text = newText;
  //
  //   _messageController.selection = TextSelection.collapsed(
  //     offset: selection.start + emoji.length,
  //   );
  // }
  void _addEmoji(String emoji) {
    // 👉 Always focus field first
    if (!_messageFocus.hasFocus) {
      _messageFocus.requestFocus();
    }

    final text = _messageController.text;

    // 👉 handle invalid selection (-1)
    int start = _messageController.selection.start;
    int end = _messageController.selection.end;

    if (start < 0 || end < 0) {
      start = text.length;
      end = text.length;
    }

    final newText = text.replaceRange(start, end, emoji);

    _messageController.text = newText;

    _messageController.selection = TextSelection.collapsed(
      offset: start + emoji.length,
    );
  }
}

class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.friend, required this.onTap});

  final Friend friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 72.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(1000.r),
                  child: friend.userImage != null && friend.userImage!.isNotEmpty
                      ? Image.network(
                    friend.userImage!,
                    width: 62.w,
                    height: 62.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _avatarFallback(),
                  )
                      : _avatarFallback(),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF34C759),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: Icon(Icons.chat_bubble, size: 12.w, color: Colors.white),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              friend.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      width: 62.w,
      height: 62.w,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(1000.r),
      ),
      child: Icon(Icons.person, color: Colors.white70, size: 28.w),
    );
  }
}

class _AppShareCard extends StatelessWidget {
  const _AppShareCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 72.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: Icon(icon, size: 28.w, color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                // Icon(icon, size: 22.w, color: Colors.white),
                // SizedBox(width: 12.w),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 17.sp,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, size: 22.w, color: Colors.white54),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: Colors.white.withOpacity(0.1),
          ),
      ],
    );
  }
}
