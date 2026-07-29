import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/network/dio_client.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_detail_page.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/get_user_profile_by_id.dart';
import 'package:provider/provider.dart';

enum _ConnectionType { following, followers, suggested }

class SocialConnectionsPage extends StatefulWidget {
  const SocialConnectionsPage({
    super.key,
    required this.userMongoId,
    required this.followersCount,
    required this.followingCount,
    this.initialTab = 0,
  });

  final String userMongoId;
  final int followersCount;
  final int followingCount;
  final int initialTab;

  @override
  State<SocialConnectionsPage> createState() => _SocialConnectionsPageState();
}

class _SocialConnectionsPageState extends State<SocialConnectionsPage>
    with SingleTickerProviderStateMixin {
  static const _pageSize = 20;
  late final TabController _tabs;
  int? _currentUserId;
  String _currentUserMongoId = '';
  bool _currentUserLoaded = false;
  final _states = {
    _ConnectionType.following: _ConnectionState(),
    _ConnectionType.followers: _ConnectionState(),
    _ConnectionType.suggested: _ConnectionState(),
  };

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      initialIndex: widget.initialTab.clamp(0, 2),
      vsync: this,
    );
    _loadCurrentUser();

    // Keep all API-backed tabs warm. This avoids replacing an entire tab with
    // a loader while the TabBarView is animating between pages.
    _load(_ConnectionType.following);
    _load(_ConnectionType.followers);
    _load(_ConnectionType.suggested);
  }

  Future<void> _loadCurrentUser() async {
    final userId = int.tryParse(await TokenStorage.getUserId() ?? '');
    final mongoId = (await TokenStorage.getMongoUserId() ?? '').trim();
    if (!mounted) return;
    setState(() {
      _currentUserId = userId;
      _currentUserMongoId = mongoId;
      _currentUserLoaded = true;
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load(
    _ConnectionType type, {
    bool refresh = false,
    bool nextPage = false,
  }) async {
    if (type != _ConnectionType.suggested && widget.userMongoId.isEmpty) return;
    final state = _states[type]!;
    if (state.loading || (nextPage && !state.hasNextPage)) return;
    if (!refresh && !nextPage && state.loaded) return;

    setState(() {
      state.loading = true;
      state.error = null;
      if (refresh) state.page = 1;
    });
    final requestedPage = nextPage ? state.page + 1 : state.page;

    try {
      final response = await sl<DioClient>().get(
        switch (type) {
          _ConnectionType.followers => ApiEndpoints.followers(
            widget.userMongoId,
          ),
          _ConnectionType.following => ApiEndpoints.following(
            widget.userMongoId,
          ),
          _ConnectionType.suggested => ApiEndpoints.suggestedUsers,
        },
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
                  (row) =>
                      _ConnectionUser.fromJson(Map<String, dynamic>.from(row)),
                )
                .toList()
          : <_ConnectionUser>[];
      final pagination = body['pagination'] is Map
          ? Map<String, dynamic>.from(body['pagination'] as Map)
          : const <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        state.items = nextPage ? [...state.items, ...items] : items;
        state.page = requestedPage;
        state.hasNextPage = pagination['hasNextPage'] == true;
        state.total = _asInt(pagination['totalItems']) ?? state.items.length;
        state.loaded = true;
        state.loading = false;
      });
    } on DioException catch (error) {
      _setError(state, _apiMessage(error));
    } catch (_) {
      _setError(state, 'Something went wrong. Please try again.');
    }
  }

  void _setError(_ConnectionState state, String message) {
    if (!mounted) return;
    setState(() {
      state.loading = false;
      state.error = message;
    });
  }

  Future<void> _refreshConnections() async {
    await Future.wait([
      _load(_ConnectionType.following, refresh: true),
      _load(_ConnectionType.followers, refresh: true),
      _load(_ConnectionType.suggested, refresh: true),
    ]);
  }

  String _apiMessage(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Check your internet connection and try again.';
    }
    final data = error.response?.data;
    return data is Map && data['message']?.toString().trim().isNotEmpty == true
        ? data['message'].toString()
        : 'Unable to load this list. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'User details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: const Color(0xFFF9246B),
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFF9B9B9B),
          labelStyle: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700),
          unselectedLabelStyle: TextStyle(fontSize: 15.sp),
          tabs: [
            Tab(text: 'Following ${_countFor(_ConnectionType.following)}'),
            Tab(text: 'Followers ${_countFor(_ConnectionType.followers)}'),
            Tab(text: 'Suggested ${_countFor(_ConnectionType.suggested)}'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildList(_ConnectionType.following),
          _buildList(_ConnectionType.followers),
          _buildList(_ConnectionType.suggested),
        ],
      ),
    );
  }

  int _countFor(_ConnectionType type) {
    final state = _states[type]!;
    if (state.loaded) return state.total;
    return switch (type) {
      _ConnectionType.following => widget.followingCount,
      _ConnectionType.followers => widget.followersCount,
      _ConnectionType.suggested => 0,
    };
  }

  Widget _buildList(_ConnectionType type) {
    final state = _states[type]!;
    if (type != _ConnectionType.suggested && widget.userMongoId.isEmpty) {
      return _ErrorState(
        message: 'This profile is unavailable.',
        onRetry: () => context.pop(),
        buttonLabel: 'Go back',
      );
    }
    if (state.loading && state.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFF9246B)),
      );
    }
    if (state.error != null && state.items.isEmpty) {
      return _ErrorState(message: state.error!, onRetry: () => _load(type));
    }
    if (state.loaded && state.items.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFFF9246B),
        onRefresh: () => _load(type, refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 180),
            const Icon(Icons.people_outline, color: Colors.white54, size: 48),
            const SizedBox(height: 12),
            Center(
              child: Text(
                type == _ConnectionType.suggested
                    ? 'No suggestions right now'
                    : 'No users yet',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFFF9246B),
      onRefresh: () => _load(type, refresh: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 240) {
            _load(type, nextPage: true);
          }
          return false;
        },
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 18.h),
          itemCount:
              state.items.length +
              (state.loading || state.error != null ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.items.length) {
              if (state.error != null) {
                return TextButton(
                  onPressed: () => _load(type, nextPage: true),
                  child: Text(
                    'Couldn’t load more. Tap to retry.',
                    style: TextStyle(color: const Color(0xFFF9246B)),
                  ),
                );
              }
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFFF9246B)),
                ),
              );
            }
            final user = state.items[index];
            final isCurrentUser =
                (_currentUserId != null && user.userId == _currentUserId) ||
                (_currentUserMongoId.isNotEmpty &&
                    user.mongoId == _currentUserMongoId);
            return _UserRow(
              key: ValueKey('${type.name}-${user.mongoId}-${user.userId}'),
              user: user,
              type: type,
              onFollowChanged: _refreshConnections,
              showActions: _currentUserLoaded && !isCurrentUser,
            );
          },
        ),
      ),
    );
  }
}

class _UserRow extends StatefulWidget {
  const _UserRow({
    super.key,
    required this.user,
    required this.type,
    required this.onFollowChanged,
    required this.showActions,
  });

  final _ConnectionUser user;
  final _ConnectionType type;
  final Future<void> Function() onFollowChanged;
  final bool showActions;

  @override
  State<_UserRow> createState() => _UserRowState();
}

class _UserRowState extends State<_UserRow> {
  late bool _followed = widget.user.isFollowedByViewer;
  late String _resolvedMongoId = widget.user.mongoId;
  bool _muted = false;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant _UserRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.isFollowedByViewer != widget.user.isFollowedByViewer) {
      _followed = widget.user.isFollowedByViewer;
    }
    if (oldWidget.user.mongoId != widget.user.mongoId &&
        widget.user.mongoId.isNotEmpty) {
      _resolvedMongoId = widget.user.mongoId;
    }
  }

  void _openProfile() {
    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': widget.user.userId.toString(),
        'userName': widget.user.fullName,
        'userAvatar': widget.user.image,
        'userPersona': widget.user.personType,
        'isFollowed': _followed,
        'isOwnProfile': false,
      },
    );
  }

  void _openMessage() {
    context.push(
      AppRoutes.socialMessageDetail,
      extra: SocialChatDetailArgs(
        contactName: widget.user.fullName,
        otherUserId: widget.user.userId,
        avatarAsset: widget.user.image,
      ),
    );
  }

  Future<void> _toggleFollow() async {
    if (_busy) return;
    setState(() => _busy = true);

    final mongoId = await _getMongoId();
    if (!mounted) return;
    if (mongoId == null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to identify this user. Please try again.'),
        ),
      );
      return;
    }

    final provider = context.read<FriendRequestProvider>();
    final success = _followed
        ? await provider.unfollowUser(mongoId)
        : await provider.followUser(mongoId);
    if (!mounted) return;
    setState(() {
      if (success) _followed = !_followed;
    });
    if (!success) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error?.message ?? 'Please try again.')),
      );
      return;
    }

    await widget.onFollowChanged();
    if (mounted) setState(() => _busy = false);
  }

  Future<String?> _getMongoId() async {
    if (_resolvedMongoId.isNotEmpty) return _resolvedMongoId;
    if (widget.user.userId <= 0) return null;

    final result = await sl<GetUserProfileById>()(
      widget.user.userId.toString(),
    );
    return result.fold((_) => null, (response) {
      final id = response.data?.id.trim() ?? '';
      if (id.isEmpty) return null;
      _resolvedMongoId = id;
      return id;
    });
  }

  Future<void> _showMoreOptions() async {
    if (_busy) return;
    final action = await showModalBottomSheet<_ConnectionOption>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ConnectionOptionsSheet(
        userName: widget.user.fullName,
        isMuted: _muted,
        canUnfollow: _followed,
      ),
    );
    if (!mounted || action == null) return;

    switch (action) {
      case _ConnectionOption.mute:
        setState(() => _muted = !_muted);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _muted
                  ? '${widget.user.fullName} muted'
                  : '${widget.user.fullName} unmuted',
            ),
          ),
        );
      case _ConnectionOption.unfollow:
        await _toggleFollow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = widget.user.joinedAt == null
        ? null
        : "${widget.user.joinedAt!.day}${_getDaySuffix(widget.user.joinedAt!.day)} ${DateFormat('MMMM yyyy').format(widget.user.joinedAt!.toLocal())}";

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 10.h),
      child: Row(
        children: [
          InkWell(
            onTap: _openProfile,
            borderRadius: BorderRadius.circular(30.r),
            child: UserInitialsAvatar(
              imageUrl: widget.user.image,
              firstName: widget.user.fullName,
              size: 50.r,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: InkWell(
              onTap: _openProfile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (dateStr != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      dateStr,
                      style: TextStyle(
                        color: const Color(0xFF9B9B9B),
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(width: 10.w),
          if (widget.showActions) ...[
            SizedBox(
              height: 38.h,
              child: FilledButton(
                onPressed: _busy
                    ? null
                    : (_followed ? _openMessage : _toggleFollow),
                style: FilledButton.styleFrom(
                  backgroundColor: _followed
                      ? const Color(0xFF1E1E1E)
                      : const Color(0xFFF9246B),
                  disabledBackgroundColor: const Color(0xFF1E1E1E),
                  padding: EdgeInsets.symmetric(horizontal: 22.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                child: _busy
                    ? SizedBox.square(
                        dimension: 16.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _followed
                            ? 'Message'
                            : (widget.type == _ConnectionType.followers
                                  ? 'Follow back'
                                  : 'Follow'),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            SizedBox(width: 12.w),
            _VerticalMoreIcon(onTap: _showMoreOptions),
          ],
        ],
      ),
    );
  }
}

class _ConnectionUser {
  const _ConnectionUser({
    required this.userId,
    required this.mongoId,
    required this.fullName,
    required this.image,
    required this.personType,
    required this.joinedAt,
    required this.isFollowedByViewer,
  });

  factory _ConnectionUser.fromJson(Map<String, dynamic> json) =>
      _ConnectionUser(
        userId: _asInt(json['user_id']) ?? 0,
        mongoId: _mongoIdFrom(json),
        fullName: json['fullName']?.toString().trim().isNotEmpty == true
            ? json['fullName'].toString().trim()
            : 'User',
        image: json['user_image']?.toString().trim() ?? '',
        personType: json['personType']?.toString(),
        joinedAt: DateTime.tryParse(json['joinedAt']?.toString() ?? ''),
        isFollowedByViewer: json['isFollowedByViewer'] == true,
      );

  final int userId;
  final String mongoId;
  final String fullName;
  final String image;
  final String? personType;
  final DateTime? joinedAt;
  final bool isFollowedByViewer;
}

class _ConnectionState {
  List<_ConnectionUser> items = [];
  int page = 1;
  int total = 0;
  bool hasNextPage = true;
  bool loading = false;
  bool loaded = false;
  String? error;
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
    this.buttonLabel = 'Try again',
  });
  final String message;
  final VoidCallback onRetry;
  final String buttonLabel;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.white54, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF9246B),
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    ),
  );
}

int? _asInt(dynamic value) => value is int ? value : int.tryParse('$value');

String _mongoIdFrom(Map<String, dynamic> json) {
  final nestedUser = json['user'] is Map
      ? Map<String, dynamic>.from(json['user'] as Map)
      : const <String, dynamic>{};
  final value =
      json['_id'] ??
      json['mongoId'] ??
      json['userMongoId'] ??
      json['user_id_mongo'] ??
      nestedUser['_id'] ??
      nestedUser['mongoId'];
  final id = value?.toString().trim() ?? '';

  // Never treat the numeric relational user_id as the Mongo object ID.
  return int.tryParse(id) == null ? id : '';
}

String _getDaySuffix(int day) {
  if (day >= 11 && day <= 13) return 'th';
  switch (day % 10) {
    case 1:
      return 'st';
    case 2:
      return 'nd';
    case 3:
      return 'rd';
    default:
      return 'th';
  }
}

enum _ConnectionOption { mute, unfollow }

class _ConnectionOptionsSheet extends StatelessWidget {
  const _ConnectionOptionsSheet({
    required this.userName,
    required this.isMuted,
    required this.canUnfollow,
  });

  final String userName;
  final bool isMuted;
  final bool canUnfollow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34.r)),
        border: Border.all(color: const Color(0xFF292929)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 140.w,
              height: 6.h,
              decoration: BoxDecoration(
                color: const Color(0xFF252525),
                borderRadius: BorderRadius.circular(99.r),
              ),
            ),
            SizedBox(height: 28.h),
            _ConnectionOptionTile(
              icon: SvgPicture.asset(
                'assets/icons/social/explore_detail_mute_icon.svg',
                width: 24.r,
                height: 24.r,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
              label: '${isMuted ? 'Unmute' : 'Mute'} “$userName”',
              onTap: () => Navigator.pop(context, _ConnectionOption.mute),
            ),
            if (canUnfollow) ...[
              SizedBox(height: 12.h),
              _ConnectionOptionTile(
                icon: Icon(
                  Icons.person_remove_outlined,
                  size: 25.r,
                  color: const Color(0xFFFF3B3B),
                ),
                label: 'Unfollow',
                foregroundColor: const Color(0xFFFF3B3B),
                onTap: () => Navigator.pop(context, _ConnectionOption.unfollow),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConnectionOptionTile extends StatelessWidget {
  const _ConnectionOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.foregroundColor = Colors.white,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF121212),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: 58.h),
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF303030)),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 26.r,
                child: Center(child: icon),
              ),
              SizedBox(width: 13.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerticalMoreIcon extends StatelessWidget {
  const _VerticalMoreIcon({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 22.r,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 8.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            3,
            (index) => Container(
              width: 4.r,
              height: 4.r,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
