import 'dart:async';

import 'package:flutter/material.dart';

import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';

/// Bottom sheet for tagging friends in a post
class TagFriendsBottomSheet extends StatefulWidget {
  const TagFriendsBottomSheet({
    super.key,
    this.initialSelectedFriends = const [],
  });

  final List<Friend> initialSelectedFriends;

  static Future<List<Friend>?> show(
    BuildContext context, {
    List<Friend> initialSelectedFriends = const [],
  }) async {
    return showModalBottomSheet<List<Friend>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) =>
          TagFriendsBottomSheet(initialSelectedFriends: initialSelectedFriends),
    );
  }

  @override
  State<TagFriendsBottomSheet> createState() => _TagFriendsBottomSheetState();
}

class _TagFriendsBottomSheetState extends State<TagFriendsBottomSheet> {
  final GetAllFriends _getAllFriends = sl<GetAllFriends>();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  List<Friend> _friends = [];
  List<Friend> _selectedFriends = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedFriends = List.from(widget.initialSelectedFriends);
    _searchController.addListener(_onSearchChanged);
    _loadFriends();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (_searchQuery != _searchController.text.trim()) {
        _searchQuery = _searchController.text.trim();
        _loadFriends();
      }
    });
  }

  Future<void> _loadFriends() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _getAllFriends(
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
    );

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

  void _toggleFriendSelection(Friend friend) {
    setState(() {
      final isSelected = _selectedFriends.any((f) => f.id == friend.id);
      if (isSelected) {
        _selectedFriends.removeWhere((f) => f.id == friend.id);
      } else {
        _selectedFriends.add(friend);
      }
    });
  }

  bool _isFriendSelected(Friend friend) {
    return _selectedFriends.any((f) => f.id == friend.id);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.7.sh,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildSearchField(),
          Expanded(child: _buildContent()),
          _buildDoneButton(),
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

  Widget _buildHeader() {
    return Container(
      height: 60.h,
      padding: EdgeInsets.symmetric(horizontal: 23.w),
      child: Row(
        children: [
          Text(
            'Add Friend',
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
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 12.h),

      child: StatefulBuilder(
        builder: (context, setState) {
          return TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {});
            },
            style: TextStyle(color: Colors.white, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'Search friend',

              hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
              // suffixIcon: Row(
              //   mainAxisSize: MainAxisSize.min,
              //   children: [
              //     if (_searchController.text.isNotEmpty)
              //       GestureDetector(
              //         onTap: () {
              //           _searchController.clear();
              //           _searchQuery = '';
              //           _loadFriends();
              //           setState(() {});
              //         },
              //         child: Icon(Icons.clear, color: Colors.grey, size: 20.w),
              //       ),
              //     if (_searchController.text.isNotEmpty) SizedBox(width: 8.w),
              //     Icon(Icons.search, color: Colors.grey, size: 20.w),
              //     SizedBox(width: 10.w),
              //   ],
              // ),
              prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20.w),

              suffixIcon: _searchController.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        _searchQuery = '';
                        _loadFriends();
                        setState(() {});
                      },
                      child: Icon(Icons.clear, color: Colors.grey, size: 20.w),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF2A2A2A),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return SizedBox(
        height: 400.h,
        child: const ShimmerListLoader(itemCount: 8),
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
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: _loadFriends,
              child: Text(
                'Retry',
                style: TextStyle(color: Colors.blue, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      );
    }

    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, color: Colors.grey, size: 48.w),
            SizedBox(height: 16.h),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No friends found for "$_searchQuery"'
                  : 'No friends found',
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 8.h),
          child: Text(
            'Suggestions',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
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
              final isSelected = _isFriendSelected(friend);
              return _FriendItem(
                friend: friend,
                isSelected: isSelected,
                onTap: () => _toggleFriendSelection(friend),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDoneButton() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 12.h),
      child: SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_selectedFriends),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE91E63),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.r),
            ),
          ),
          child: Text(
            _selectedFriends.isEmpty
                ? 'Done'
                : 'Done (${_selectedFriends.length} selected)',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendItem extends StatelessWidget {
  const _FriendItem({
    required this.friend,
    required this.isSelected,
    required this.onTap,
  });

  final Friend friend;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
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
                child: friend.userImage != null && friend.userImage!.isNotEmpty
                    ? Image.network(
                        friend.userImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildDefaultAvatar(),
                      )
                    : _buildDefaultAvatar(),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                friend.fullName,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE91E63)
                      : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? Icons.check : Icons.add,
                      color: Colors.white,
                      size: 16.w,
                    ),
                    if (!isSelected) ...[
                      SizedBox(width: 4.w),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: Colors.grey,
      child: Icon(Icons.person, color: Colors.white, size: 20.w),
    );
  }
}
