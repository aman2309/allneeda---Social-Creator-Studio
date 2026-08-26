import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_room_request_dialog.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/features/social_rooms/domain/usecases/create_room_join.dart';
import 'package:mr_amani_customer_app/features/social_rooms/presentation/providers/room_provider.dart';
import 'package:provider/provider.dart';

class SocialMusicRoomPage extends StatefulWidget {
  const SocialMusicRoomPage({
    super.key,
    this.categoryTitle,
    this.categoryId,
    this.roomsCount,
    this.isPrivateRoom = false,
  });

  final String? categoryTitle;
  final int? categoryId;
  final int? roomsCount;
  final bool isPrivateRoom;

  @override
  State<SocialMusicRoomPage> createState() => _SocialMusicRoomPageState();
}

class _SocialMusicRoomPageState extends State<SocialMusicRoomPage> {
  bool _isNearbySelected = true;
  bool _hasLoadedRooms = false;

  Future<void> _handleRoomJoin(BuildContext context, dynamic room) async {
    try {
      // Get user ID from token storage
      final userIdString = await TokenStorage.getUserId();
      if (userIdString == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please login to join a room')),
          );
        }
        return;
      }

      final userId = int.tryParse(userIdString);
      if (userId == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Invalid user ID')));
        }
        return;
      }

      // Get room ID
      final roomId = room.roomsId;
      if (roomId == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Invalid room ID')));
        }
        return;
      }

      // Show loading indicator
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Joining room...')));
      }

      // Call the API
      final createRoomJoin = di.sl<CreateRoomJoin>();
      final result = await createRoomJoin(
        roomId: roomId,
        joinBy: userId,
        status: true,
      );

      result.fold(
        (failure) {
          // Handle failure
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to join room: ${failure.message}'),
              ),
            );
          }
        },
        (roomJoin) async {
          // Handle success
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Successfully joined room!')),
            );

            // Show dialog for private rooms or navigate directly
            if (widget.isPrivateRoom) {
              await SocialRoomRequestDialog.showRequestFlow(context);
              if (context.mounted) {
                context.pushReplacement(AppRoutes.liveMusicRoom);
              }
            } else {
              context.pushReplacement(AppRoutes.liveMusicRoom);
            }
          }
        },
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  static final List<_LiveRoomData> _liveRooms = [
    _LiveRoomData(
      name: 'Riya Music',
      description: 'Riya is playing guitar',
      timeLeft: '35:00 min Left',
      viewersCount: '10k+',
      imagePath: 'assets/images/social/music_room_riya.webp',
    ),
    _LiveRoomData(
      name: 'Rishabh Sharma Music',
      description: 'Riya is playing guitar',
      timeLeft: '35:00 min Left',
      viewersCount: '10k+',
      imagePath: 'assets/images/social/music_room_rishabh.webp',
    ),
    _LiveRoomData(
      name: 'Shreya Music',
      description: 'Diksha is playing guitar',
      timeLeft: '35:00 min Left',
      viewersCount: '10k+',
      imagePath: 'assets/images/social/music_room_shreya.webp',
    ),
    _LiveRoomData(
      name: 'Diksha Music',
      description: 'Diksha is playing guitar',
      timeLeft: '35:00 min Left',
      viewersCount: '10k+',
      imagePath: 'assets/images/social/music_room_diksha.webp',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final categoryTitle = widget.categoryTitle ?? 'Music Hour';
    final roomsCount = widget.roomsCount ?? 4;

    return ChangeNotifierProvider(
      create: (_) => di.sl<RoomProvider>(),
      child: Consumer<RoomProvider>(
        builder: (context, provider, _) {
          // Load rooms on first build if categoryId is provided
          if (!_hasLoadedRooms && widget.categoryId != null) {
            _hasLoadedRooms = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.loadRoomsByCategoryId(categoryId: widget.categoryId!);
            });
          }

          return Scaffold(
            body: Container(
              color: const Color(0xFF111111),
              child: _buildContent(
                context,
                categoryTitle,
                roomsCount,
                provider,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    String categoryTitle,
    int roomsCount,
    RoomProvider provider,
  ) {
    // If categoryId is provided, use API data; otherwise use hardcoded data
    final shouldUseApi = widget.categoryId != null;
    final actualRoomsCount = shouldUseApi && provider.pagination != null
        ? provider.pagination!.totalItems
        : roomsCount;

    if (shouldUseApi) {
      if (provider.isLoading && provider.rooms.isEmpty) {
        return const Center(child: LoadingIndicator());
      }

      if (provider.error != null && provider.rooms.isEmpty) {
        return AppErrorWidget(
          failure: provider.error!,
          onRetry: () =>
              provider.loadRoomsByCategoryId(categoryId: widget.categoryId!),
        );
      }
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20.w, 50.h, 20.w, 0.h),
          sliver: SliverToBoxAdapter(
            child: _HeaderSection(
              title: categoryTitle,
              roomsCount: actualRoomsCount,
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20.w, 21.h, 20.w, 0),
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
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20.w, 21.h, 20.w, 0),
          sliver: _buildRoomsList(context, provider),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 40.h)),
      ],
    );
  }

  Widget _buildRoomsList(BuildContext context, RoomProvider provider) {
    // If categoryId is provided, use API data; otherwise use hardcoded data
    if (widget.categoryId != null && provider.rooms.isNotEmpty) {
      return SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final room = provider.rooms[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 21.h),
            child: _LiveRoomCard(
              data: _LiveRoomData(
                name: room.roomName,
                description: room.description,
                timeLeft: 'Live', // TODO: Calculate time left if available
                viewersCount: '0', // TODO: Get viewers count if available
                imagePath: room.coverImage.isNotEmpty
                    ? room.coverImage
                    : 'assets/images/social/music_room_riya.webp',
                emoji: room.emoji,
              ),
              isPrivateRoom: widget.isPrivateRoom,
              onJoinTap: () async {
                await _handleRoomJoin(context, room);
              },
            ),
          );
        }, childCount: provider.rooms.length),
      );
    } else {
      // Use hardcoded data as fallback
      return SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final room = _liveRooms[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 21.h),
            child: _LiveRoomCard(
              data: room,
              isPrivateRoom: widget.isPrivateRoom,
              onJoinTap: () async {
                await _handleRoomJoin(context, room);
              },
            ),
          );
        }, childCount: _liveRooms.length),
      );
    }
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.title, required this.roomsCount});

  final String title;
  final int roomsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 75.h,
      padding: EdgeInsets.only(left: 8.w, right: 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF09207C).withValues(alpha: 0.55),
            const Color(0xFF6B0874).withValues(alpha: 0.55),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 24.w,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.only(right: 20.w),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFF111111).withValues(alpha: 0.52),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '$roomsCount Rooms',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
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
            fontSize: 19.sp,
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
  const _LiveRoomCard({
    required this.data,
    required this.onJoinTap,
    this.isPrivateRoom = false,
  });

  final _LiveRoomData data;
  final VoidCallback onJoinTap;
  final bool isPrivateRoom;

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
              child: data.imagePath.startsWith('http')
                  ? Image.network(
                      data.imagePath,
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
                  : Image.asset(
                      data.imagePath,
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
                      data.name,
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
                      data.description,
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
                          data.timeLeft,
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
                              data.viewersCount,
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
                            isPrivateRoom ? 'Send Request' : 'Join Now',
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

class _LiveRoomData {
  const _LiveRoomData({
    required this.name,
    required this.description,
    required this.timeLeft,
    required this.viewersCount,
    required this.imagePath,
    this.emoji,
  });

  final String name;
  final String description;
  final String timeLeft;
  final String viewersCount;
  final String imagePath;
  final String? emoji;
}
