import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

class _FollowerListItem {
  const _FollowerListItem({
    required this.mongoId,
    required this.fullName,
    required this.image,
  });

  factory _FollowerListItem.fromJson(Map<String, dynamic> json) {
    final nestedUser = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : const <String, dynamic>{};
    final mongoId =
        json['_id'] ??
        json['mongoId'] ??
        json['userMongoId'] ??
        json['user_id_mongo'] ??
        nestedUser['_id'] ??
        json['user_id']?.toString();
    return _FollowerListItem(
      mongoId: mongoId?.toString() ?? '',
      fullName: json['fullName']?.toString().trim().isNotEmpty == true
          ? json['fullName'].toString().trim()
          : 'User',
      image: json['user_image']?.toString().trim() ?? '',
    );
  }

  final String mongoId;
  final String fullName;
  final String image;
}

/// Multi-select follower picker for the Live "Private" privacy option — the
/// host chooses who, out of their followers, is allowed to view the live.
/// Note: selection is UI-only for now; there is no backend field yet to
/// persist or enforce it (see LIVE_SETTINGS_BACKEND_REQUIREMENTS.md).
class LiveSelectFollowersPage extends StatefulWidget {
  const LiveSelectFollowersPage({super.key, required this.initiallySelected});

  final Set<String> initiallySelected;

  @override
  State<LiveSelectFollowersPage> createState() =>
      _LiveSelectFollowersPageState();
}

class _LiveSelectFollowersPageState extends State<LiveSelectFollowersPage> {
  static const int _pageSize = 20;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  late final Set<String> _selectedIds = {...widget.initiallySelected};

  List<_FollowerListItem> _followers = [];
  int _page = 1;
  bool _hasNextPage = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(refresh: true));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasNextPage || _isLoadingMore || _isLoading) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _load(nextPage: true);
    }
  }

  Future<void> _load({bool refresh = false, bool nextPage = false}) async {
    final myMongoId = context.read<ProfileProvider>().userProfile?.id;
    if (myMongoId == null || myMongoId.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Unable to load your profile.';
      });
      return;
    }

    setState(() {
      if (refresh) {
        _isLoading = true;
        _page = 1;
      }
      if (nextPage) _isLoadingMore = true;
      _error = null;
    });

    final requestedPage = nextPage ? _page + 1 : _page;

    try {
      final response = await sl<DioClient>().get(
        ApiEndpoints.followers(myMongoId),
        queryParameters: {'page': requestedPage, 'limit': _pageSize},
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const FormatException('Invalid response format');
      }
      final rows = body['data'];
      final items = rows is List
          ? rows
                .whereType<Map>()
                .map(
                  (row) => _FollowerListItem.fromJson(
                    Map<String, dynamic>.from(row),
                  ),
                )
                .toList()
          : <_FollowerListItem>[];
      final pagination = body['pagination'] is Map
          ? Map<String, dynamic>.from(body['pagination'] as Map)
          : const <String, dynamic>{};

      if (!mounted) return;
      setState(() {
        _followers = nextPage ? [..._followers, ...items] : items;
        _page = requestedPage;
        _hasNextPage = pagination['hasNextPage'] == true;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error = e.response?.data is Map
            ? (e.response?.data['message']?.toString() ??
                  'Failed to load followers')
            : 'Failed to load followers';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error = 'Failed to load followers';
      });
    }
  }

  List<_FollowerListItem> get _visibleFollowers {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _followers;
    return _followers
        .where((f) => f.fullName.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Padding(
                      padding: EdgeInsets.all(6.w),
                      child: Icon(
                        Icons.arrow_back_outlined,
                        color: Colors.white,
                        size: 22.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Select followers',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  cursorColor: Colors.white,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15.sp,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 14.h,
                    ),
                    border: InputBorder.none,
                    hintText: 'Search',
                    hintStyle: GoogleFonts.poppins(
                      color: const Color(0xFF8E8E93),
                      fontSize: 15.sp,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: const Color(0xFF8E8E93),
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Expanded(child: _buildList()),
            _buildDoneButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white70),
      );
    }

    if (_error != null && _followers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _error!,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => _load(refresh: true),
              child: Text(
                'Retry',
                style: GoogleFonts.poppins(color: const Color(0xFFF9246B)),
              ),
            ),
          ],
        ),
      );
    }

    final followers = _visibleFollowers;
    if (followers.isEmpty) {
      return Center(
        child: Text(
          'No followers found',
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14.sp),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: followers.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (_, __) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        if (index >= followers.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: CircularProgressIndicator(color: Colors.white70),
            ),
          );
        }

        final follower = followers[index];
        final isSelected = _selectedIds.contains(follower.mongoId);

        return GestureDetector(
          onTap: follower.mongoId.isEmpty
              ? null
              : () {
                  setState(() {
                    if (isSelected) {
                      _selectedIds.remove(follower.mongoId);
                    } else {
                      _selectedIds.add(follower.mongoId);
                    }
                  });
                },
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(1000.r),
                child: follower.image.isNotEmpty
                    ? Image.network(
                        follower.image,
                        width: 48.w,
                        height: 48.w,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildAvatarFallback(),
                      )
                    : _buildAvatarFallback(),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  follower.fullName,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _CircleCheckbox(isSelected: isSelected),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: const BoxDecoration(
        color: Color(0xFF2A2A2A),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: Colors.white, size: 24.w),
    );
  }

  Widget _buildDoneButton() {
    final isEnabled = _selectedIds.isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      child: GestureDetector(
        onTap: isEnabled ? () => Navigator.pop(context, _selectedIds) : null,
        child: Container(
          width: double.infinity,
          height: 52.h,
          decoration: BoxDecoration(
            color: isEnabled ? Colors.white : const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16.r),
          ),
          alignment: Alignment.center,
          child: Text(
            'Done',
            style: GoogleFonts.poppins(
              color: isEnabled ? Colors.black : Colors.white38,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleCheckbox extends StatelessWidget {
  const _CircleCheckbox({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 26.w,
      height: 26.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Colors.transparent : Colors.white24,
          width: 1.5,
        ),
        gradient: isSelected
            ? const LinearGradient(
                colors: [
                  Color(0xFF56B9FF),
                  Color(0xFF8A5BFF),
                  Color(0xFFE63F8D),
                ],
              )
            : null,
      ),
      child: isSelected
          ? Icon(Icons.check, color: Colors.white, size: 16.sp)
          : null,
    );
  }
}
