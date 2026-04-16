import 'package:flutter/material.dart';

import '../loaders/themed_loader.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';

class BringFriendsBottomSheet extends StatefulWidget {
  const BringFriendsBottomSheet({super.key});

  static Future<List<FriendItem>?> show(BuildContext context) {
    return showModalBottomSheet<List<FriendItem>?>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return const BringFriendsBottomSheet();
      },
    );
  }

  @override
  State<BringFriendsBottomSheet> createState() =>
      _BringFriendsBottomSheetState();
}

class _BringFriendsBottomSheetState extends State<BringFriendsBottomSheet> {
  final GetAllFriends _getAllFriends = sl<GetAllFriends>();

  /// Selected friend userIds
  final Set<int> _selectedUserIds = <int>{};

  List<Friend> _friends = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _getAllFriends();

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.message ?? 'Failed to load friends';
        });
      },
      (friends) {
        setState(() {
          _isLoading = false;
          _friends = friends;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 18.w,
            right: 18.w,
            top: 24.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 494.h),
                child: _buildFriendsContent(),
              ),
              SizedBox(height: 20.h),
              Center(
                child: GestureDetector(
                  onTap: () {
                    final selectedFriends = _friends
                        .where(
                          (friend) =>
                              _selectedUserIds.contains(friend.userId),
                        )
                        .map(FriendItem.fromFriend)
                        .toList();
                    Navigator.of(context).pop(selectedFriends);
                  },
                  child: Container(
                    width: 322.w,
                    height: 48.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: Text(
                        'Add to Live',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
    );
  }
  Widget _buildFriendsContent() {
    if (_isLoading) {
      return const Center(
        child: ThemedLoader(useLightColor: true),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 48.w),
            SizedBox(height: 16.h),
            Text(
              _errorMessage!,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: _loadFriends,
              child: Text(
                'Retry',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFFF467E),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_friends.isEmpty) {
      return Center(
        child: Text(
          'No friends available to add',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: List.generate(_friends.length, (index) {
          final friend = _friends[index];
          final isSelected = _selectedUserIds.contains(friend.userId);
          final isLast = index == _friends.length - 1;

          return Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedUserIds.remove(friend.userId);
                    } else {
                      _selectedUserIds.add(friend.userId);
                    }
                  });
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60.w,
                      height: 60.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1000.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(1000.r),
                        child: friend.userImage != null &&
                                friend.userImage!.isNotEmpty
                            ? Image.network(
                                friend.userImage!,
                                width: 60.w,
                                height: 60.h,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildAvatarFallback(),
                              )
                            : _buildAvatarFallback(),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            friend.fullName,
                            style: GoogleFonts.inter(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            friend.phoneNo,
                            style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF6A6C6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Placeholder time label; API does not provide last message time
                        Text(
                          '',
                          style: GoogleFonts.inter(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF6A6C6B),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          width: 18.w,
                          height: 18.h,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFFF467E),
                              width: 1.w,
                            ),
                            borderRadius: BorderRadius.circular(4.r),
                            color: isSelected
                                ? const Color(0xFFFF467E)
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
                      ],
                    ),
                  ],
                ),
              ),
              if (!isLast) ...[
                SizedBox(height: 14.h),
                Container(
                  height: 1.h,
                  color: const Color(0xFFFF467E).withOpacity(0.2),
                ),
                SizedBox(height: 14.h),
              ],
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      width: 60.w,
      height: 60.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(1000.r),
      ),
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: 30.w,
      ),
    );
  }
}

// Export FriendItem for use in parent widget
class FriendItem {
  const FriendItem({
    required this.id,
    required this.name,
    required this.imagePath,
  });

  final String id;
  final String name;
  final String imagePath;

  static FriendItem fromFriend(Friend friend) {
    return FriendItem(
      id: friend.userMongoId.isNotEmpty ? friend.userMongoId : friend.id,
      name: friend.fullName,
      imagePath: friend.userImage ?? '',
    );
  }
}
