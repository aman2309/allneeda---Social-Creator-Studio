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
      height: 64.h,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(.08),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 40.w,
              height: 40.w,
              child: Center(
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            ),
          ),

          Expanded(
            child: Center(
              child: Text(
                "Mention",
                style: AppTypography.h3.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          /// Same width as back button for perfect center alignment
          SizedBox(
            width: 40.w,
            height: 40.w,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 10.h,
      ),
      child: StatefulBuilder(
        builder: (context, setInnerState) {
          return SizedBox(
            height: 50.h,
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setInnerState(() {});
              },
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: "Search for user",
                hintStyle: TextStyle(
                  color: const Color(0xFF8B8B8B),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                ),

                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 18.w, right: 12.w),
                  child: Icon(
                    Icons.search,
                    color: Colors.white,
                    size: 30.sp,
                  ),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: 56.w,
                  minHeight: 56.h,
                ),

                suffixIcon: _searchController.text.isNotEmpty
                    ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _searchQuery = '';
                    _loadFriends();
                    setInnerState(() {});
                  },
                  child: Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Icon(
                      Icons.close,
                      color: const Color(0xFF8B8B8B),
                      size: 22.sp,
                    ),
                  ),
                )
                    : null,

                suffixIconConstraints: BoxConstraints(
                  minWidth: 50.w,
                  minHeight: 56.h,
                ),

                filled: true,
                fillColor: const Color(0xFF171717),

                contentPadding: EdgeInsets.symmetric(
                  vertical: 18.h,
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: const Color(0xFF323232),
                    width: 1,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: const Color(0xFF4A4A4A),
                    width: 1.2,
                  ),
                ),

                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: const Color(0xFF323232),
                  ),
                ),

                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: Colors.red,
                  ),
                ),

                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: Colors.red,
                  ),
                ),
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
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: _loadFriends,
              child: const Text("Retry"),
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
            Icon(Icons.people_outline,
                color: Colors.grey,
                size: 48.w),
            SizedBox(height: 14.h),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No friends found'
                  : 'No friends found',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 15.sp,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: 22.w,
            right: 22.w,
            top: 4.h,
            bottom: 16.h,
          ),
          child: Text(
            "Suggested search",
            style: TextStyle(
              color: const Color(0xff8D8D8D),
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(
              left: 22.w,
              right: 22.w,
              bottom: 20.h,
            ),
            itemCount: _friends.length,
            itemBuilder: (context, index) {
              final friend = _friends[index];

              return Padding(
                padding: EdgeInsets.only(bottom: 18.h),
                child: _FriendItem(
                  friend: friend,
                  isSelected: _isFriendSelected(friend),
                  onTap: () => _toggleFriendSelection(friend),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  Widget _buildDoneButton() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        8.h,
        20.w,
        16.h,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50.h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF299FF1),
                Color(0xFFB33BC2),
                Color(0xFFF9246B),
              ],
            ),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14.r),
              onTap: () => Navigator.of(context).pop(_selectedFriends),
              child: Center(
                child: Text(
                  _selectedFriends.isEmpty
                      ? 'Done'
                      : 'Done (${_selectedFriends.length})',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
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
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: 4.w,
          vertical: 4.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          color: isSelected
              ? Colors.white.withOpacity(.05)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: friend.userImage != null &&
                    friend.userImage!.isNotEmpty
                    ? Image.network(
                  friend.userImage!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      _buildDefaultAvatar(),
                )
                    : _buildDefaultAvatar(),
              ),
            ),

            SizedBox(width: 14.w),

            Expanded(
              child: Text(
                friend.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            if (isSelected)
              Container(
                width: 24.w,
                height: 24.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF299FF1),
                      Color(0xFFB33BC2),
                      Color(0xFFF9246B),
                    ],
                  ),
                ),
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 15.sp,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: Colors.grey.shade700,
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: 22.sp,
      ),
    );
  }
}