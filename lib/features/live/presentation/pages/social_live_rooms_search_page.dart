import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'live_music_room_page.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/features/social_rooms/domain/entities/room.dart';
import 'package:mr_amani_customer_app/features/social_rooms/presentation/providers/room_provider.dart';
import 'package:provider/provider.dart';

class SocialLiveRoomsSearchPage extends StatefulWidget {
  const SocialLiveRoomsSearchPage({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  State<SocialLiveRoomsSearchPage> createState() =>
      _SocialLiveRoomsSearchPageState();
}

class _SocialLiveRoomsSearchPageState extends State<SocialLiveRoomsSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isNearbySelected = true;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery ?? '';
    _searchController.addListener(_onSearchChanged);
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadRooms();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        final provider = context.read<RoomProvider>();
        _loadRooms(provider);
      }
    });
  }

  void _loadRooms([RoomProvider? provider]) {
    final roomProvider = provider ?? context.read<RoomProvider>();
    final searchQuery = _searchController.text.trim();
    roomProvider.loadAllRooms(
      search: searchQuery.isEmpty ? null : searchQuery,
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => di.sl<RoomProvider>(),
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          bottom: false,
          child: Consumer<RoomProvider>(
            builder: (context, provider, _) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: _SearchRow(
                        controller: _searchController,
                        onAddRoomTap: () =>
                            context.push(AppRoutes.socialNewRoom),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 25.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: _LiveRoomsHeader(
                        isNearbySelected: _isNearbySelected,
                        onToggle: (isNearby) {
                          setState(() {
                            _isNearbySelected = isNearby;
                          });
                        },
                      ),
                    ),
                  ),
                  if (provider.isLoading && provider.rooms.isEmpty)
                    SliverFillRemaining(
                      child: const Center(child: LoadingIndicator()),
                    )
                  else if (provider.error != null && provider.rooms.isEmpty)
                    SliverFillRemaining(
                      child: AppErrorWidget(
                        failure: provider.error!,
                        onRetry: () => _loadRooms(provider),
                      ),
                    )
                  else if (provider.rooms.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Text(
                          'No rooms found',
                          style: AppTypography.bodyLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 21.h, 20.w, 0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final room = provider.rooms[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 21.h),
                            child: _LiveRoomCard(
                              room: room,
                              onJoinTap: () {
                                context.pushReplacement(
                                  AppRoutes.liveMusicRoom,
                                );
                              },
                            ),
                          );
                        }, childCount: provider.rooms.length),
                      ),
                    ),
                  SliverToBoxAdapter(child: SizedBox(height: 40.h)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({required this.controller, required this.onAddRoomTap});

  final TextEditingController controller;
  final VoidCallback onAddRoomTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            controller: controller,
            hintText: 'Search Live Room',
            borderColor: const Color(0xFF313131),
            focusedBorderColor: AppColors.dashboardPink,
            fillColor: const Color(0xFF313131),
            textColor: Colors.white,
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Icon(Icons.search, size: 20.w, color: Colors.white),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        ActionButton(
          iconAsset: 'assets/icons/social/close_icon.svg',
          backgroundColor: AppColors.dashboardPink.withValues(alpha: 0.38),
          onTap: () => context.pop(),
        ),
      ],
    );
  }
}

class _LiveRoomsHeader extends StatelessWidget {
  const _LiveRoomsHeader({
    required this.isNearbySelected,
    required this.onToggle,
  });

  final bool isNearbySelected;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Live Rooms',
          style: AppTypography.h3.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        _NearbyToggle(isNearbySelected: isNearbySelected, onToggle: onToggle),
      ],
    );
  }
}

class _NearbyToggle extends StatelessWidget {
  const _NearbyToggle({required this.isNearbySelected, required this.onToggle});

  final bool isNearbySelected;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onToggle(!isNearbySelected),
      child: Container(
        width: 79.w,
        height: 25.h,
        decoration: BoxDecoration(
          color: const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 10.w,
              top: 0,
              bottom: 0,
              child: Center(
                child: Text(
                  'Nearby',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8F8F8F),
                  ),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: isNearbySelected ? 54.w : 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 25.w,
                height: 25.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveRoomCard extends StatelessWidget {
  const _LiveRoomCard({required this.room, required this.onJoinTap});

  final Room room;
  final VoidCallback onJoinTap;

  String _formatTimeLeft(DateTime createdAt) {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')} hr Left';
    } else {
      return '$minutes min Left';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 135.h,
      padding: EdgeInsets.all(9.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A).withValues(alpha: 0.51),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Container(
            width: 105.w,
            height: 105.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: room.coverImage.isNotEmpty
                  ? Image.network(
                      room.coverImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(
                            Icons.person,
                            size: 50.w,
                            color: Colors.grey[600],
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: Icon(
                        Icons.person,
                        size: 50.w,
                        color: Colors.grey[600],
                      ),
                    ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      room.title,
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      room.description,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTimeLeft(room.createdAt),
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFFF40808),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            _ViewersAvatars(),
                            SizedBox(width: 3.w),
                            Text(
                              'Live',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: onJoinTap,
                      child: Container(
                        height: 29.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 11.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFDADADA,
                          ).withValues(alpha: 0.36),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            'Join Now',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.2.sp,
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
        ],
      ),
    );
  }
}

class _ViewersAvatars extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final avatarPaths = [
      'assets/images/social/viewer_avatar_1.webp',
      'assets/images/social/viewer_avatar_2.webp',
      'assets/images/social/viewer_avatar_3.webp',
    ];

    return SizedBox(
      width: 42.w,
      height: 18.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(3, (index) {
          return Positioned(
            left: index * 12.w,
            child: Container(
              width: 18.w,
              height: 18.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF111111),
                  width: 1.5.w,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  avatarPaths[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: Icon(
                        Icons.person,
                        size: 10.w,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
