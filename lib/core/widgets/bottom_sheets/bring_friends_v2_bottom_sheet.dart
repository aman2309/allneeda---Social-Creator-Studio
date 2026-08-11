import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/moderator.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/moderator_control.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/guest_request.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';

import '../../../features/live/presentation/providers/social_media_live_provider.dart';
import 'bring_friends_bottom_sheet.dart';

class BringFriendsV2BottomSheet extends StatefulWidget {
  const BringFriendsV2BottomSheet({
    super.key,
    required this.liveId,
    this.moderatorControls,
  });

  final String liveId;
  final ModeratorControl? moderatorControls;

  static Future<bool?> show(
    BuildContext context, {
    required String liveId,
    required SocialMediaLiveProvider provider,
    ModeratorControl? moderatorControls,
  }) {
    return showModalBottomSheet<bool>(
      context: context,

      backgroundColor: Colors.transparent,

      isScrollControlled: true,

      builder: (_) {
        return ChangeNotifierProvider.value(
          value: provider,
          child: BringFriendsV2BottomSheet(
            liveId: liveId,
            moderatorControls: moderatorControls,
          ),
        );
      },
    );
  }

  @override
  State<BringFriendsV2BottomSheet> createState() =>
      _BringFriendsV2BottomSheetState();
}

// class _BringFriendsV2BottomSheetState
//     extends State<BringFriendsV2BottomSheet>
//     with SingleTickerProviderStateMixin {
//
//   late TabController _tabController;
//
//   final TextEditingController _searchController =
//   TextEditingController();
//
//   final GetAllFriends _getAllFriends = sl<GetAllFriends>();
//
//   final Set<int> _selectedUserIds = <int>{};
//
//   List<Friend> _friends = [];
//
//   List<Friend> _filteredFriends = [];
//
//   bool _isLoading = true;
//
//   String? _errorMessage;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _tabController = TabController(
//       length: 3,
//       vsync: this,
//     );
//
//
//     _loadFriends();
//
//     _searchController.addListener(_filterFriends);
//   }
//   Future<void> _loadFriends() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
//
//     final result = await _getAllFriends();
//
//     if (!mounted) return;
//
//     result.fold(
//           (failure) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = failure.message ?? "Failed to load friends";
//         });
//       },
//           (friends) {
//         setState(() {
//           _friends = friends;
//           _filteredFriends = friends;
//           _isLoading = false;
//         });
//       },
//     );
//   }
//
//   void _filterFriends() {
//     final query = _searchController.text.trim().toLowerCase();
//
//     setState(() {
//       if (query.isEmpty) {
//         _filteredFriends = _friends;
//       } else {
//         _filteredFriends = _friends.where((e) {
//           return e.fullName.toLowerCase().contains(query);
//         }).toList();
//       }
//     });
//   }
//
//   @override
//   void dispose(){
//
//     _tabController.dispose();
//     _searchController.removeListener(_filterFriends);
//     _searchController.dispose();
//
//     super.dispose();
//
//   }
//
//   Widget _buildCheckBox(bool value){
//
//     return AnimatedContainer(
//
//       duration: const Duration(milliseconds: 200),
//
//       width: 22.w,
//
//       height: 22.w,
//
//       decoration: BoxDecoration(
//
//         color:value
//             ?const Color(0xffFF2F7B)
//             :Colors.transparent,
//
//         borderRadius: BorderRadius.circular(4.r),
//
//         border: Border.all(
//
//           color:value
//               ?const Color(0xffFF2F7B)
//               :const Color(0xff3A3A3A),
//
//         ),
//
//       ),
//
//       child:value
//
//           ?Icon(
//
//         Icons.check,
//
//         color: Colors.white,
//
//         size:15.w,
//
//       )
//
//           :null,
//
//     );
//
//   }
class _BringFriendsV2BottomSheetState extends State<BringFriendsV2BottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<String> get _visibleTabs {
    final controls = widget.moderatorControls;
    if (controls == null) return const ['invite', 'requests', 'moderators'];
    return [
      if (controls.canInviteGuests) 'invite',
      if (controls.canAcceptGuestRequests) 'requests',
      if (controls.canAddModerator) 'moderators',
    ];
  }

  final TextEditingController _searchController = TextEditingController();

  /// Existing (Keep - don't remove)
  final GetAllFriends _getAllFriends = sl<GetAllFriends>();

  /// Provider
  late final SocialMediaLiveProvider _provider;

  /// Selected Users
  final Set<int> _selectedUserIds = <int>{};

  /// Staged max-guest-slots pick, committed to the provider only once the
  /// host also sends at least one invite (see _buildInviteButton).
  int _selectedMaxGuests = 0;

  /// Existing Friend API (Keep)
  List<Friend> _friends = [];

  List<Friend> _filteredFriends = [];

  bool _isLoading = true;

  String? _errorMessage;

  StreamSubscription? _onAcceptedSubscription;

  @override
  void initState() {
    super.initState();

    // _provider = sl<SocialMediaLiveProvider>();

    _tabController = TabController(length: _visibleTabs.length, vsync: this);

    /// Existing Friend API (don't remove)
    // _loadFriends();

    /// New Invite Guest API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SocialMediaLiveProvider>();
      if (_visibleTabs.contains('invite')) {
        provider.getInviteGuestList(liveId: widget.liveId);
      }
      if (_visibleTabs.contains('requests')) {
        provider.getGuestRequests(liveId: widget.liveId);
      }
      if (_visibleTabs.contains('moderators')) {
        provider.getModerators(liveId: widget.liveId);
      }

      _onAcceptedSubscription = provider.onAccepted.listen((event) {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    });

    _searchController.addListener(_filterFriends);
  }

  // Future<void> _loadFriends() async {
  //
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });
  //
  //   final result = await _getAllFriends();
  //
  //   if (!mounted) return;
  //
  //   result.fold(
  //         (failure) {
  //
  //       setState(() {
  //
  //         _isLoading = false;
  //
  //         _errorMessage =
  //             failure.message ??
  //                 "Failed to load friends";
  //
  //       });
  //
  //     },
  //         (friends) {
  //
  //       setState(() {
  //
  //         _friends = friends;
  //
  //         _filteredFriends = friends;
  //
  //         _isLoading = false;
  //
  //       });
  //
  //     },
  //   );
  // }

  void _filterFriends() {
    /// Invite Guest Tab
    if (_visibleTabs[_tabController.index] == 'invite') {
      _provider.searchInviteGuest(_searchController.text);

      return;
    }

    /// Existing Local Search
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredFriends = _friends;
      } else {
        _filteredFriends = _friends.where((e) {
          return e.fullName.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.removeListener(_filterFriends);
    _onAcceptedSubscription?.cancel();

    _searchController.dispose();

    super.dispose();
  }

  Widget _buildCheckBox(bool value) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),

      width: 22.w,

      height: 22.w,

      decoration: BoxDecoration(
        color: value ? const Color(0xffFF2F7B) : Colors.transparent,

        borderRadius: BorderRadius.circular(4.r),

        border: Border.all(
          color: value ? const Color(0xffFF2F7B) : const Color(0xff3A3A3A),
        ),
      ),

      child: value ? Icon(Icons.check, color: Colors.white, size: 15.w) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .88,
      decoration: BoxDecoration(
        color: const Color(0xff161616),
        borderRadius: BorderRadius.vertical(top: Radius.circular(34.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            SizedBox(height: 12.h),

            Container(
              width: 58.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),

            SizedBox(height: 22.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: SizedBox(
                height: 54.h,
                child: TabBar(
                  controller: _tabController,

                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.label,

                  dividerColor: Colors.white10,

                  labelColor: Colors.white,

                  unselectedLabelColor: Colors.white54,

                  labelStyle: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),

                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                  ),

                  tabs: _visibleTabs
                      .map(
                        (tab) => Tab(
                          text: switch (tab) {
                            'invite' => 'Invite guests',
                            'requests' => 'Requests',
                            _ => 'Moderators',
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
            ),

            Divider(color: Colors.white10, height: 1),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: _visibleTabs
                    .map(
                      (tab) => switch (tab) {
                        'invite' => _buildInviteTab(),
                        'requests' => _buildRequestTab(),
                        _ => _buildModeratorTab(),
                      },
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildInviteTab(){
  //
  //   if(_isLoading){
  //
  //     return const Center(
  //
  //       child:ThemedLoader(useLightColor:true),
  //
  //     );
  //
  //   }
  //
  //   if(_errorMessage!=null){
  //
  //     return Center(
  //
  //       child:Text(
  //
  //         _errorMessage!,
  //
  //       ),
  //
  //     );
  //
  //   }
  //
  //   return Column(
  //
  //     children:[
  //
  //       Padding(
  //         padding: EdgeInsets.fromLTRB(
  //           18.w,
  //           18.h,
  //           18.w,
  //           14.h,
  //         ),
  //
  //         child:Row(
  //
  //           children:[
  //
  //             Expanded(
  //
  //               child:Text(
  //                 "Select all",
  //                 style: GoogleFonts.poppins(
  //                   color: Colors.white70,
  //                   fontSize: 15.sp,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //
  //             ),
  //
  //             GestureDetector(
  //
  //               onTap:(){
  //
  //                 setState((){
  //
  //                   if(_selectedUserIds.length==_filteredFriends.length){
  //
  //                     _selectedUserIds.clear();
  //
  //                   }else{
  //
  //                     _selectedUserIds.clear();
  //
  //                     for(final f in _filteredFriends){
  //
  //                       _selectedUserIds.add(f.userId);
  //
  //                     }
  //
  //                   }
  //
  //                 });
  //
  //               },
  //
  //               child:_buildCheckBox(
  //
  //                 _filteredFriends.isNotEmpty&&
  //                     _selectedUserIds.length==
  //                         _filteredFriends.length,
  //
  //               ),
  //
  //             ),
  //
  //           ],
  //
  //         ),
  //
  //       ),
  //
  //
  //       Expanded(
  //         child: Column(
  //           children: [
  //
  //             Expanded(
  //               child: ListView.builder(
  //                 itemCount: _filteredFriends.length,
  //                 padding: EdgeInsets.symmetric(
  //                   horizontal: 20.w,
  //                   vertical: 16.h,
  //                 ),
  //                 itemBuilder: (context, index) {
  //
  //                   final friend = _filteredFriends[index];
  //
  //                   final selected =
  //                   _selectedUserIds.contains(friend.userId);
  //
  //                   return GestureDetector(
  //
  //                     onTap: () {
  //
  //                       setState(() {
  //
  //                         if (selected) {
  //                           _selectedUserIds.remove(friend.userId);
  //                         } else {
  //                           _selectedUserIds.add(friend.userId);
  //                         }
  //
  //                       });
  //
  //                     },
  //
  //                     child: Padding(
  //
  //                       padding: EdgeInsets.only(bottom: 18.h),
  //
  //                       child: Row(
  //
  //                         children: [
  //
  //                           ClipRRect(
  //
  //                             borderRadius:
  //                             BorderRadius.circular(100.r),
  //
  //                             child: friend.userImage != null &&
  //                                 friend.userImage!.isNotEmpty
  //
  //                                 ? Image.network(
  //
  //                               friend.userImage!,
  //
  //                               width: 58.w,
  //
  //                               height: 58.w,
  //
  //                               fit: BoxFit.cover,
  //
  //                               errorBuilder:
  //                                   (_, __, ___) =>
  //                                   _avatarPlaceholder(),
  //                             )
  //
  //                                 : _avatarPlaceholder(),
  //
  //                           ),
  //
  //                           SizedBox(width: 14.w),
  //
  //                           Expanded(
  //
  //                             child: Column(
  //
  //                               crossAxisAlignment:
  //                               CrossAxisAlignment.start,
  //
  //                               children: [
  //
  //                                 Text(
  //
  //                                   friend.fullName,
  //
  //                                   style:
  //                                   GoogleFonts.poppins(
  //
  //                                     color: Colors.white,
  //
  //                                     fontWeight:
  //                                     FontWeight.w600,
  //
  //                                     fontSize: 16.sp,
  //
  //                                   ),
  //
  //                                 ),
  //
  //                                 SizedBox(height: 5.h),
  //
  //                                 Text(
  //
  //                                   friend.phoneNo,
  //
  //                                   style:
  //                                   GoogleFonts.poppins(
  //
  //                                     color: Colors.white54,
  //
  //                                     fontSize: 13.sp,
  //
  //                                   ),
  //
  //                                 ),
  //
  //                               ],
  //
  //                             ),
  //
  //                           ),
  //
  //                           SizedBox(width: 10.w),
  //
  //                           _buildCheckBox(selected),
  //
  //                         ],
  //
  //                       ),
  //
  //                     ),
  //
  //                   );
  //
  //                 },
  //
  //               ),
  //
  //             ),
  //
  //             _buildInviteButton(),
  //
  //           ],
  //
  //         ),
  //
  //       ),
  //     ],
  //
  //   );
  //
  // }

  Widget _buildMaxGuestsSelector(SocialMediaLiveProvider provider) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select the maximum number of guests",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(height: 14.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: List.generate(10, (n) {
              final bool selected = _selectedMaxGuests == n;
              return GestureDetector(
                onTap: () {
                  final wasUnset = _selectedMaxGuests == 0;
                  setState(() => _selectedMaxGuests = n);
                  if (n > 0 && wasUnset) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Invite at least 1 guest to apply this limit",
                        ),
                      ),
                    );
                  }
                },
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xffFF2F7B)
                        : const Color(0xff232323),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$n',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15.sp,
                    ),
                  ),
                ),
              );
            }),
          ),
          if (_selectedMaxGuests > 0 && provider.selectedGuestIds.isEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              "Invite at least 1 guest to apply this limit",
              style: GoogleFonts.poppins(
                color: const Color(0xffFF2F7B),
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInviteTab() {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        debugPrint("UI Rebuild Count : ${provider.inviteGuests.length}");

        if (provider.inviteGuestLoading) {
          return const Center(child: ThemedLoader(useLightColor: true));
        }

        if (provider.error != null && provider.inviteGuests.isEmpty) {
          return Center(
            child: Text(
              provider.error!,
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          );
        }

        final selectableGuests = provider.inviteGuests
            .where(
              (g) => g.inviteStatus != "pending" && g.inviteStatus != "invited",
            )
            .toList();
        final bool allSelected =
            selectableGuests.isNotEmpty &&
            selectableGuests.every((g) => provider.isGuestSelected(g.id));

        return Column(
          children: [
            _buildMaxGuestsSelector(provider),
            Divider(color: Colors.white10, height: 1),
            if (provider.inviteGuests.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    "No Friends Found",
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              )
            else ...[
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 4.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Select all",
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: selectableGuests.isEmpty
                          ? null
                          : () => provider.selectAllGuests(),
                      child: _buildCheckBox(allSelected),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 8.h,
                  ),
                  itemCount: provider.inviteGuests.length,
                  itemBuilder: (context, index) {
                    final friend = provider.inviteGuests[index];
                    final bool isInvited =
                        friend.inviteStatus == "pending" ||
                        friend.inviteStatus == "invited";
                    final bool selected = provider.isGuestSelected(friend.id);

                    return GestureDetector(
                      onTap: isInvited
                          ? null
                          : () => provider.toggleGuestSelection(friend.id),
                      child: Opacity(
                        opacity: isInvited ? 0.5 : 1,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 18.h),
                          child: Row(
                            children: [
                              _buildAvatar(),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      friend.fullName,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 10.w),
                              isInvited
                                  ? Text(
                                      "Invited",
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xffFF2F7B),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp,
                                      ),
                                    )
                                  : _buildCheckBox(selected),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              _buildInviteButton(provider),
            ],
          ],
        );
      },
    );
  }

  Widget _buildInviteButton(SocialMediaLiveProvider provider) {
    return SafeArea(
      top: false,

      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),

        child: SizedBox(
          width: double.infinity,

          height: 52.h,

          child: ElevatedButton(
            onPressed: provider.sendingInvite
                ? null
                : () async {
                    if (_selectedMaxGuests == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Select the maximum number of guests",
                          ),
                        ),
                      );

                      return;
                    }

                    if (provider.selectedGuestIds.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select at least one friend"),
                        ),
                      );

                      return;
                    }

                    provider.setMaxGuestSlots(_selectedMaxGuests);

                    final success = await provider.sendGuestInvites(
                      liveId: widget.liveId,
                    );

                    if (!mounted) return;

                    if (success) {
                      // Navigator.pop(context, true);
                    }
                  },

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,

              shadowColor: Colors.transparent,

              padding: EdgeInsets.zero,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30.r),
              ),
            ),

            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30.r),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xff27A7FF),

                    Color(0xffB13BFF),

                    Color(0xffFF2F7B),
                  ],
                ),
              ),

              child: Center(
                child: provider.sendingInvite
                    ? SizedBox(
                        width: 22.w,

                        height: 22.w,

                        child: const CircularProgressIndicator(
                          strokeWidth: 2,

                          color: Colors.white,
                        ),
                      )
                    : Text(
                        "Send invite for LIVE",

                        style: GoogleFonts.sora(
                          color: Colors.white,

                          fontWeight: FontWeight.w600,

                          fontSize: 16.sp,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget _avatarPlaceholder() {
  //   return Container(
  //     width: 58.w,
  //     height: 58.w,
  //     decoration: const BoxDecoration(
  //       color: Color(0xff2A2A2A),
  //       shape: BoxShape.circle,
  //     ),
  //     child: Icon(
  //       Icons.person,
  //       color: Colors.white70,
  //       size: 28.w,
  //     ),
  //   );
  // }
  Widget _buildAvatar({String? imageUrl}) {
    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(100.r),
        child: AppCachedNetworkImage(
          imageUrl: imageUrl,
          width: 58.w,
          height: 58.w,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => _avatarPlaceholder(),
        ),
      );
    }
    return _avatarPlaceholder();
  }

  Widget _avatarPlaceholder() {
    return Container(
      width: 58.w,

      height: 58.w,

      decoration: const BoxDecoration(
        color: Color(0xff2A2A2A),

        shape: BoxShape.circle,
      ),

      child: Icon(Icons.person, color: Colors.white70, size: 28.w),
    );
  }

  Widget _buildRequestTab() {
    return Selector<
      SocialMediaLiveProvider,
      ({List<GuestRequest> requests, bool isLoading, String? error})
    >(
      selector: (_, provider) => (
        requests: provider.guestRequests,
        isLoading: provider.requestLoading,
        error: provider.error,
      ),
      builder: (context, requestState, _) {
        final provider = context.read<SocialMediaLiveProvider>();
        final requests = requestState.requests;
        debugPrint(
          '[STATIC_COHOST][SHEET_BUILD] providerHash=${identityHashCode(provider)} requestCount=${requests.length}',
        );

        if (requestState.isLoading) {
          return const Center(child: ThemedLoader(useLightColor: true));
        }

        if (requestState.error != null && requests.isEmpty) {
          return Center(
            child: Text(
              requestState.error!,

              style: GoogleFonts.poppins(color: Colors.white),
            ),
          );
        }

        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                Icon(Icons.person_outline, color: Colors.white38, size: 70.w),

                SizedBox(height: 20.h),

                Text(
                  "No guest request yet.",

                  style: GoogleFonts.poppins(
                    color: Colors.white,

                    fontSize: 20.sp,

                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 8.h),

                Text(
                  "No viewers yet. Invite friends to watch your LIVE.",

                  textAlign: TextAlign.center,

                  style: GoogleFonts.poppins(
                    color: Colors.white54,

                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),

          itemCount: requests.length,

          itemBuilder: (context, index) {
            final request = requests[index];

            return Padding(
              padding: EdgeInsets.only(bottom: 26.h),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  _buildAvatar(),

                  SizedBox(width: 16.w),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          request.user.fullName,

                          style: GoogleFonts.poppins(
                            color: Colors.white,

                            fontSize: 18.sp,

                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        // SizedBox(
                        //   height: 3.h,
                        // ),
                        //
                        // Text(
                        //
                        //   request.user.email??'',
                        //
                        //   style:
                        //   GoogleFonts.poppins(
                        //
                        //     color:
                        //     Colors.white54,
                        //
                        //     fontSize: 14.sp,
                        //
                        //   ),
                        //
                        // ),
                        SizedBox(height: 16.h),

                        Selector<
                          SocialMediaLiveProvider,
                          ({bool isProcessing, bool isWaiting})
                        >(
                          selector: (_, provider) => (
                            isProcessing:
                                provider.processingRequestUserId ==
                                request.userId,
                            isWaiting: provider.isWaitingForGuest(
                              request.userId,
                            ),
                          ),
                          builder: (context, actionState, _) {
                            if (actionState.isProcessing) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (actionState.isWaiting) {
                              return Container(
                                height: 42.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                                child: Center(
                                  child: Text(
                                    "Waiting for guest...",
                                    style: GoogleFonts.poppins(
                                      color: Colors.white70,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      provider.rejectGuestRequest(
                                        liveId: widget.liveId,
                                        userId: request.userId,
                                      );
                                      Navigator.pop(context);
                                    },

                                    child: Container(
                                      height: 42.h,

                                      decoration: BoxDecoration(
                                        color: Colors.transparent,

                                        borderRadius: BorderRadius.circular(
                                          24.r,
                                        ),

                                        border: Border.all(
                                          color: Colors.white24,
                                        ),
                                      ),

                                      child: Center(
                                        child: Text(
                                          "Decline",

                                          style: GoogleFonts.poppins(
                                            color: Colors.white,

                                            fontWeight: FontWeight.w500,

                                            fontSize: 15.sp,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(width: 12.w),

                                Expanded(
                                  child: GestureDetector(
                                    onTap: actionState.isProcessing
                                        ? null
                                        : () {
                                            debugPrint(
                                              '[LIVE_ACCEPT][TAP] requestId=${request.requestId} userId=${request.userId}',
                                            );

                                            provider.acceptGuestRequest(
                                              liveId: widget.liveId,
                                              userId: request.userId,
                                            );
                                            Navigator.pop(context);
                                          },

                                    child: Container(
                                      height: 42.h,

                                      decoration: BoxDecoration(
                                        color: const Color(0xffFF2D7A),

                                        borderRadius: BorderRadius.circular(
                                          24.r,
                                        ),
                                      ),

                                      child: Center(
                                        child: Text(
                                          "Accept",

                                          style: GoogleFonts.poppins(
                                            color: Colors.white,

                                            fontWeight: FontWeight.w600,

                                            fontSize: 15.sp,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModeratorTab() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 16.h),
          child: Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: const Color(0xff1D1D1D),
              borderRadius: BorderRadius.circular(26.r),
              border: Border.all(color: Colors.white12),
            ),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.sp),
              cursorColor: Colors.white,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {});
                context.read<SocialMediaLiveProvider>().searchModerator(
                  liveId: widget.liveId,
                  keyword: value,
                );
              },
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 15.h),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.white54,
                  size: 22.w,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          context
                              .read<SocialMediaLiveProvider>()
                              .searchModerator(
                                liveId: widget.liveId,
                                keyword: "",
                              );
                          setState(() {});
                        },
                        child: Icon(
                          Icons.close,
                          color: Colors.white54,
                          size: 20.w,
                        ),
                      ),
                hintText: "Search account",
                hintStyle: GoogleFonts.poppins(
                  color: Colors.white38,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Consumer<SocialMediaLiveProvider>(
            builder: (context, provider, _) {
              if (provider.moderatorLoading &&
                  provider.moderators.isEmpty &&
                  provider.addMoreModerators.isEmpty) {
                return const Center(child: ThemedLoader(useLightColor: true));
              }

              final moderators = provider.moderators;
              final addMore = provider.addMoreModerators;

              return ListView(
                padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 30.h),
                children: [
                  if (moderators.isNotEmpty) ...[
                    _sectionHeader("Moderators"),
                    SizedBox(height: 16.h),
                    ...moderators.map((m) => _buildModeratorListItem(m, true)),
                    SizedBox(height: 24.h),
                  ],
                  if (addMore.isNotEmpty) ...[
                    _sectionHeader("Add more moderator"),
                    SizedBox(height: 16.h),
                    ...addMore.map((m) => _buildModeratorListItem(m, false)),
                  ],
                  if (moderators.isEmpty && addMore.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40.h),
                        child: Text(
                          "No accounts found",
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.poppins(
          color: Colors.white.withOpacity(0.9),
          fontSize: 15.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildModeratorListItem(Moderator moderator, bool isModerator) {
    return Selector<SocialMediaLiveProvider, String?>(
      selector: (_, p) => p.moderatorActionUserId,
      builder: (context, actionUserId, _) {
        final isInvited =
            moderator.moderatorStatus == "pending" ||
            moderator.moderatorStatus == "invited";
        final isLoading = actionUserId == moderator.userId;

        return Padding(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Row(
            children: [
              _buildAvatar(imageUrl: moderator.userImage),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moderator.fullName.isNotEmpty
                          ? moderator.fullName
                          : "User",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              if (!isModerator)
                GestureDetector(
                  onTap: isInvited || isLoading
                      ? null
                      : () async {
                          await context
                              .read<SocialMediaLiveProvider>()
                              .inviteModerator(
                                liveId: widget.liveId,
                                userId: moderator.userId,
                              );
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 90.w,
                    height: 38.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      color: isInvited
                          ? const Color(0xffFF2F7B)
                          : Colors.transparent,
                      border: isInvited
                          ? null
                          : Border.all(
                              color: const Color(0xffFF2F7B),
                              width: 1.5,
                            ),
                    ),
                    child: Center(
                      child: isLoading
                          ? SizedBox(
                              width: 18.w,
                              height: 18.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isInvited ? "Invited" : "Invite",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.sp,
                              ),
                            ),
                    ),
                  ),
                ),
              if (isModerator)
                PopupMenuButton<String>(
                  color: const Color(0xff2A2A2A),
                  icon: Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: const Icon(Icons.more_horiz, color: Colors.white),
                  ),
                  onSelected: (value) {
                    if (value == "controls") {
                      _showModeratorControls(moderator);
                    } else if (value == "remove") {
                      _showRemoveModeratorDialog(moderator);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: "remove",
                      child: Row(
                        children: [
                          const Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 10.w),
                          const Text(
                            "Remove Moderator",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: "controls",
                      child: Row(
                        children: [
                          Icon(Icons.settings, color: Colors.white, size: 18.w),
                          SizedBox(width: 10.w),
                          Text(
                            "Controls",
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showModeratorControls(Moderator moderator) async {
    final provider = context.read<SocialMediaLiveProvider>();

    await provider.getModeratorControls(
      liveId: widget.liveId,
      userId: moderator.userId,
    );

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xff111111),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) {
        return Consumer<SocialMediaLiveProvider>(
          builder: (context, provider, child) {
            if (provider.controlsLoading) {
              return SizedBox(
                height: .78.sh,
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            final controls = provider.moderatorControls;

            if (controls == null) {
              return SizedBox(
                height: .78.sh,
                child: Center(
                  child: Text(
                    "No Controls Found",
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              );
            }

            return _ModeratorControlsSheetContent(
              liveId: widget.liveId,
              moderator: moderator,
              initialControls: controls,
            );
          },
        );
      },
    );
  }

  void _showRemoveModeratorDialog(Moderator moderator) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Consumer<SocialMediaLiveProvider>(
          builder: (context, provider, child) {
            return Dialog(
              backgroundColor: Colors.transparent,

              insetPadding: EdgeInsets.symmetric(horizontal: 20.w),

              child: Container(
                padding: EdgeInsets.all(22.w),

                decoration: BoxDecoration(
                  color: const Color(0xff161616),

                  borderRadius: BorderRadius.circular(26.r),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Container(
                      width: 70.w,

                      height: 70.w,

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        border: Border.all(
                          color: const Color(0xffFF4D4F),

                          width: 2,
                        ),
                      ),

                      child: Icon(
                        Icons.remove,

                        color: const Color(0xffFF4D4F),

                        size: 38.w,
                      ),
                    ),

                    SizedBox(height: 24.h),

                    Text(
                      "Remove moderator?",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      "This moderator will lose his LIVE controls.",

                      textAlign: TextAlign.center,

                      style: GoogleFonts.poppins(
                        color: Colors.white54,

                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },

                            child: Container(
                              height: 52.h,

                              decoration: BoxDecoration(
                                color: const Color(0xff222222),

                                borderRadius: BorderRadius.circular(18.r),
                              ),

                              child: Center(
                                child: Text(
                                  "Cancel",

                                  style: GoogleFonts.poppins(
                                    color: Colors.white,

                                    fontSize: 16.sp,

                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 14.w),

                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final success = await provider.removeModerator(
                                liveId: widget.liveId,

                                userId: moderator.userId,
                              );

                              if (!mounted) return;

                              if (success) {
                                Navigator.pop(context);
                              }
                            },

                            child: Container(
                              height: 52.h,

                              decoration: BoxDecoration(
                                color: const Color(0xffFF493D),

                                borderRadius: BorderRadius.circular(18.r),
                              ),

                              child: Center(
                                child:
                                    // provider.removeModeratorLoading
                                    //
                                    //     ? const SizedBox(
                                    //
                                    //   width: 22,
                                    //
                                    //   height: 22,
                                    //
                                    //   child:
                                    //   CircularProgressIndicator(
                                    //
                                    //     strokeWidth: 2,
                                    //
                                    //     color: Colors.white,
                                    //
                                    //   ),
                                    //
                                    // )
                                    //
                                    //     :
                                    Text(
                                      "Remove",

                                      style: GoogleFonts.poppins(
                                        color: Colors.white,

                                        fontSize: 16.sp,

                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ModeratorControlsSheetContent extends StatefulWidget {
  final String liveId;
  final Moderator moderator;
  final ModeratorControl initialControls;

  const _ModeratorControlsSheetContent({
    required this.liveId,
    required this.moderator,
    required this.initialControls,
  });

  @override
  State<_ModeratorControlsSheetContent> createState() =>
      _ModeratorControlsSheetContentState();
}

class _ModeratorControlsSheetContentState
    extends State<_ModeratorControlsSheetContent> {
  late ModeratorControl _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialControls;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, child) {
        // If provider updated while we are open, sync if needed
        if (provider.moderatorControls != null && !provider.updatingControls) {
          _current = provider.moderatorControls!;
        }

        return SafeArea(
          child: SizedBox(
            height: .78.sh,
            child: Column(
              children: [
                SizedBox(height: 12.h),
                Container(
                  width: 58.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Text(
                        "Moderator controls",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 18.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    children: [
                      _buildControlTile(
                        title: "Can remove viewers",
                        value: _current.canRemoveViewers,
                        loading: provider.updatingControls,
                        onChanged: (val) => _updateControl(
                          _current.copyWith(canRemoveViewers: val),
                        ),
                      ),
                      _buildControlTile(
                        title: "Can add another moderator",
                        value: _current.canAddModerator,
                        loading: provider.updatingControls,
                        onChanged: (val) => _updateControl(
                          _current.copyWith(canAddModerator: val),
                        ),
                      ),
                      _buildControlTile(
                        title: "Can invite guests",
                        value: _current.canInviteGuests,
                        loading: provider.updatingControls,
                        onChanged: (val) => _updateControl(
                          _current.copyWith(canInviteGuests: val),
                        ),
                      ),
                      _buildControlTile(
                        title: "Can accept guest requests",
                        value: _current.canAcceptGuestRequests,
                        loading: provider.updatingControls,
                        onChanged: (val) => _updateControl(
                          _current.copyWith(canAcceptGuestRequests: val),
                        ),
                      ),
                      _buildControlTile(
                        title: "Can add effects",
                        value: _current.canAddEffects,
                        loading: provider.updatingControls,
                        onChanged: (val) => _updateControl(
                          _current.copyWith(canAddEffects: val),
                        ),
                      ),
                      _buildControlTile(
                        title: "Can share the LIVE",
                        value: _current.canShareLive,
                        loading: provider.updatingControls,
                        onChanged: (val) => _updateControl(
                          _current.copyWith(canShareLive: val),
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateControl(ModeratorControl updated) async {
    final provider = context.read<SocialMediaLiveProvider>();
    final previous = _current;

    setState(() {
      _current = updated;
    });

    debugPrint('[mod_data]-> ${widget.moderator.fullName}');

    final success = await provider.updateModeratorControls(
      liveId: widget.liveId,
      userId: widget.moderator.userId,
      controls: updated,
    );

    if (!success && mounted) {
      setState(() {
        _current = previous;
      });
    }
  }

  Widget _buildControlTile({
    required String title,
    required bool value,
    required bool loading,
    required ValueChanged<bool> onChanged,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: 66.h,
      margin: EdgeInsets.only(bottom: 18.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xff1B1B1B),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Transform.scale(
            scale: .92,
            child: Switch(
              value: value,
              onChanged: loading ? null : onChanged,
              activeColor: const Color(0xff56D364),
              activeTrackColor: const Color(0xff3D7D43),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }
}
