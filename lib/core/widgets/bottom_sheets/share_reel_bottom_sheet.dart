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

import 'dart:ui';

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
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:mr_amani_customer_app/features/social_reels/presentation/widgets/social_more_options_bottom_sheet.dart';

import '../../../features/social_reels/data/models/create_reel_request_model.dart' as reel;
import '../../../loader/custom_loader.dart';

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
  });

  final String shareText;
  final int? realPostId;
  final String? thumbnailUrl;
  final String? title;

  static Future<void> show(
      BuildContext context, {
        required String shareText,
        int? realPostId,
        String? thumbnailUrl,
        String? title,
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

  Future<void> _trackShare() async {
    if (widget.realPostId == null) return;
    final provider = context.read<SocialReelProvider>();
    await provider.shareReel(realPostId: widget.realPostId!, status: true);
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

  void _onFriendTap(Friend friend) {
    _trackShare();
    if (mounted) {
      Navigator.of(context).pop();
      AppSnackbar.showSuccess('Shared to ${friend.fullName}', context: context);
    }
  }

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

  Future<void> _onAddToStory() async {
    await _trackShare();

    if (widget.realPostId == null) {
      AppSnackbar.showError('Unable to add to story', context: context);
      return;
    }

    final reelProvider =
    Provider.of<SocialReelProvider>(context, listen: false);

    Reel? originalReel;

    try {
      originalReel = reelProvider.reels.firstWhere(
            (reel) => reel.realPostId == widget.realPostId,
      );
    } catch (e) {
      return;
    }

    /// ✅ Close bottom sheet
    Navigator.pop(context);

    /// ✅ Instant navigation
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');

    /// ✅ notifier
    final ValueNotifier<bool> isPostingNotifier = ValueNotifier(false);

    /// ✅ FIXED TYPES 🔥
    List<SelectedImage> images = [];
    List<SelectedVideo> videos = [];

    /// 👉 VIDEO CASE
    if (originalReel.videoUrl.isNotEmpty) {
      videos = [
        SelectedVideo(
          id: originalReel.id,
          path: originalReel.videoUrl.first,
        )
      ];
    }

    /// 👉 IMAGE CASE
    else if (originalReel.image.isNotEmpty) {
      images = originalReel.image
          .map(
            (img) => SelectedImage(
          id: originalReel!.id,
          path: img,
        ),
      )
          .toList();
    }

    /// ❌ अगर दोनों empty → stop
    if (images.isEmpty && videos.isEmpty) return;

    /// ✅ Background upload
    Future(() async {
      try {
        await CreatePostService.submitStory(
          context: context,
          images: images,
          videos: videos,

          title: originalReel?.title ?? '',
          caption: originalReel?.caption ?? '',
          hashtags: originalReel?.hashtag ?? '',

          location: null,
          locationLat: null,
          locationLng: null,
          link: null,

          isVisibility: true,

          selectedMusic: null,
          trackId: originalReel?.trackId,
          songImage: null,

          effectImage: null,
          effectName: null,

          taggedUserIds: const [],

          isPostingNotifier: isPostingNotifier,

          voteEnabled: false,
          voteOptions: null,
          voteExpiry: null,

          contentType: reel.ContentType.none,

          emotionTag: null,
          moodBackground: null,

          audioPath: null,
          audioBg: null,
        );
      } catch (e) {
        debugPrint("Story upload error: $e");
      }
    });

    AppSnackbar.showSuccess('Added to story', context: context);
  }
  void _onReport() {
    if (mounted) {
      Navigator.of(context).pop();
      AppSnackbar.showInfo('Report submitted', context: context);
    }
  }
  // void _saveToFile() {
  //   if (mounted) {
  //     Navigator.of(context).pop();
  //     AppSnackbar.showInfo('Saved', context: context);
  //   }
  // }

  Future<void> _saveToFile() async {
    try {
      if (widget.realPostId == null) {
        AppSnackbar.showError('Unable to download', context: context);
        return;
      }

      final reelProvider = context.read<SocialReelProvider>();

      Navigator.of(context).pop();

      // await _downloadMedia(
      //   context: context,
      //   reelProvider: reelProvider,
      //   realPostId: widget.realPostId!,
      // );
      //
      await MediaDownloadService.download(
        context: context,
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

              /// 🔍 SEARCH BAR (FIXED UI)
              if (_showSearch)
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 6.h),
                  child: Container(
                    height: 48.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(30.r),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 12.w),
                        Icon(Icons.search, color: Colors.white54, size: 20),

                        // Expanded(
                        //   child: TextField(
                        //     controller: _searchController,
                        //     autofocus: true,
                        //     style: const TextStyle(color: Colors.white),
                        //     decoration: const InputDecoration(
                        //       hintText: "Search friends",
                        //       hintStyle: TextStyle(color: Colors.white54),
                        //       border: InputBorder.none,
                        //     ),
                        //   ),
                        // ),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: "Search friends",
                              hintStyle: TextStyle(color: Colors.white54),

                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                            ),
                          ),
                        ),

                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showSearch = false;
                              _searchController.clear();
                              _filteredFriends = _friends;
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              SizedBox(height: 6.h),

              /// 👥 FRIENDS
              _buildFriendsSection(),

              /// 🌐 SOCIAL
              _buildAppsSection(),

              /// ⚙️ ACTIONS
              // _buildActionsHorizontal(),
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
        width: 72.w,
        margin: EdgeInsets.only(right: 12.w),
        child: Column(
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: imagePath != null
                    ? Image.asset(
                  imagePath,
                  width: 28.w,
                  height: 28.w,
                  fit: BoxFit.contain,
                )
                    : svgPath != null
                    ? SvgPicture.asset(
                  svgPath,
                  width: 26.w,
                  height: 26.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                )
                    : Icon(icon, color: Colors.white),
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
  bool _showSearch = false;

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
      child: Row(
        children: [
          // const Spacer(),
          /// 🔍 SEARCH ICON (TOP RIGHT)
          GestureDetector(
            onTap: () {
              setState(() {
                _showSearch = true;
              });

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
        padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Center(child: const CustomGifLoader())
      );
    }
    if (_filteredFriends.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(11.w, 20.h, 11.w, 19.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 93.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filteredFriends.length,
              separatorBuilder: (_, __) => SizedBox(width: 18.w),
              itemBuilder: (context, index) {
                final friend = _filteredFriends[index];
                return _FriendCard(
                  friend: friend,
                  onTap: () => _onFriendTap(friend),
                );
              },
            ),
          ),
        ],
      ),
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
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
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

            _socialItem(Icons.link, "Copy link", _copyLink,
                bgColor: Colors.blue),

            _socialItem(Icons.history, "Status", _openWhatsApp,
                bgColor: Colors.green),

            _socialItem(Icons.messenger, "Messenger", _openMessenger,
                bgColor: Colors.blueAccent),

            _socialItem(Icons.facebook, "Facebook", _openFacebook,
                bgColor: Colors.blue),
          ],
        ),
      ),
    );
  }
  Widget _buildActionsSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            _ActionRow(
              icon: Icons.link,
              label: 'Copy Link',
              onTap: _copyLink,
              showDivider: true,
            ),
            _ActionRow(
              icon: Icons.repeat,
              label: 'Repost',
              onTap: _onRepost,
              showDivider: true,
            ),
            // _ActionRow(
            //   icon: Icons.auto_stories,
            //   label: 'Add to Story',
            //   onTap: _onAddToStory,
            //   showDivider: true,
            // ),
            _ActionRow(
              icon: Icons.flag_outlined,
              label: 'Save to file',
              onTap: _saveToFile,
              showDivider: true,
            ),
            // _ActionRow(
            //   icon: Icons.person_add,
            //   label: 'Invite',
            //   onTap: _onInvite,
            //   showDivider: false,
            // ),
          ],
        ),
      ),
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
