import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'social_chat_detail_page.dart';

class SocialCreateGroupPage extends StatefulWidget {
  const SocialCreateGroupPage({super.key, this.initialParticipant});

  final ChatParticipant? initialParticipant;

  @override
  State<SocialCreateGroupPage> createState() => _SocialCreateGroupPageState();
}

class _SocialCreateGroupPageState extends State<SocialCreateGroupPage> {
  final _searchController = TextEditingController();
  final Set<int> _selectedIds = {};
  List<Friend> _friends = const [];
  bool _loading = true;
  bool _creating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialParticipant?.userId != null) {
      _selectedIds.add(widget.initialParticipant!.userId);
    }
    _loadFriends();
    _searchController.addListener(_onSearchChanged);
  }

  Future<void> _loadFriends() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await di.sl<GetAllFriends>()();
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _loading = false;
        _error = failure.message ?? 'Unable to load friends';
      }),
      (friends) => setState(() {
        _friends = friends.where((friend) => friend.userId > 0).toList();
        _loading = false;
      }),
    );
  }

  void _onSearchChanged() => setState(() {});

  List<Friend> get _filteredFriends {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _friends;
    return _friends
        .where(
          (friend) =>
              friend.fullName.toLowerCase().contains(query) ||
              friend.phoneNo.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  void _toggle(Friend friend) {
    setState(() {
      if (!_selectedIds.add(friend.userId)) {
        _selectedIds.remove(friend.userId);
      }
    });
  }

  Future<void> _create() async {
    if (_selectedIds.length < 2 || _creating) return;
    setState(() => _creating = true);
    final members = _friends
        .where((friend) => _selectedIds.contains(friend.userId))
        .toList(growable: false);
    final initial = widget.initialParticipant;
    final participants = <ChatParticipant>[
      if (initial != null &&
          !members.any((friend) => friend.userId == initial.userId))
        initial,
      ...members.map(
        (friend) => ChatParticipant(
          userId: friend.userId,
          name: friend.fullName,
          avatar: friend.userImage,
        ),
      ),
    ];
    final groupName = participants
        .map((member) => member.name.split(' ').first)
        .take(3)
        .join(', ');
    final conversation = await context.read<ChatProvider>().createGroup(
      groupName: groupName,
      participantIds: _selectedIds.toList(growable: false),
    );
    if (!mounted) return;
    setState(() => _creating = false);
    if (conversation == null) {
      final message =
          context.read<ChatProvider>().error?.message ??
          'Unable to create group. Please try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    context.pushReplacement(
      AppRoutes.socialMessageDetail,
      extra: SocialChatDetailArgs(
        contactName: conversation.otherUserName.isEmpty
            ? groupName
            : conversation.otherUserName,
        conversationId: conversation.conversationId,
        avatarAsset: conversation.otherUserAvatar,
        isGroup: true,
        participants: conversation.participants.isEmpty
            ? participants
            : conversation.participants,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canCreate = _selectedIds.length >= 2 && !_creating;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 14.h, 18.w, 18.h),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      'Create group chat',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 48.w),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                height: 54.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.white12),
                ),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white,
                      size: 28,
                    ),
                    hintText: 'Search for user',
                    hintStyle: GoogleFonts.poppins(color: Colors.white54),
                  ),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Expanded(child: _buildBody()),
            Container(
              color: const Color(0xFF111111),
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 52.h,
                child: FilledButton(
                  onPressed: canCreate ? _create : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.socialPrimaryAction,
                    disabledBackgroundColor: const Color(0xFF82878A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: _creating
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Create',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.dashboardPink),
      );
    }
    if (_error != null) {
      return Center(
        child: TextButton(
          onPressed: _loadFriends,
          child: Text('$_error\nTap to retry', textAlign: TextAlign.center),
        ),
      );
    }
    final friends = _filteredFriends;
    if (friends.isEmpty) {
      return Center(
        child: Text(
          'No friends found',
          style: GoogleFonts.poppins(color: Colors.white54),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
      itemCount: friends.length,
      itemBuilder: (context, index) {
        final friend = friends[index];
        final selected = _selectedIds.contains(friend.userId);
        return InkWell(
          onTap: () => _toggle(friend),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Row(
              children: [
                _GroupAvatar(
                  image: friend.userImage,
                  name: friend.fullName,
                  size: 50.w,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    friend.fullName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.dashboardPink : null,
                    border: Border.all(
                      color: selected
                          ? AppColors.dashboardPink
                          : Colors.white24,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GroupAvatar extends StatelessWidget {
  const _GroupAvatar({
    required this.image,
    required this.name,
    required this.size,
  });

  final String? image;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = image?.trim() ?? '';
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url.isEmpty
            ? ColoredBox(
                color: const Color(0xFF111111),
                child: Center(
                  child: Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : AppCachedNetworkImage(imageUrl: url, fit: BoxFit.cover),
      ),
    );
  }
}
