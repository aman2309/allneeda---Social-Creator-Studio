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
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'social_chat_detail_page.dart';

class SocialAddGroupMembersArgs {
  const SocialAddGroupMembersArgs({
    required this.conversationId,
    required this.groupName,
    required this.existingParticipants,
  });

  final int conversationId;
  final String groupName;
  final List<ChatParticipant> existingParticipants;
}

class SocialCreateGroupPage extends StatefulWidget {
  const SocialCreateGroupPage({
    super.key,
    this.initialParticipant,
    this.addMembersArgs,
  });

  final ChatParticipant? initialParticipant;
  final SocialAddGroupMembersArgs? addMembersArgs;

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
    final addArgs = widget.addMembersArgs;
    final minimumSelection = addArgs == null ? 2 : 1;
    if (_selectedIds.length < minimumSelection || _creating) return;
    setState(() => _creating = true);
    if (addArgs != null) {
      final existingIds = addArgs.existingParticipants
          .map((participant) => participant.userId)
          .where((id) => id > 0);
      final participantIds = <int>{...existingIds, ..._selectedIds}.toList();
      final conversation = await context.read<ChatProvider>().addGroupMembers(
        conversationId: addArgs.conversationId,
        groupName: addArgs.groupName,
        participantIds: participantIds,
      );
      if (!mounted) return;
      setState(() => _creating = false);
      if (conversation == null) {
        final message =
            context.read<ChatProvider>().error?.message ??
            'Unable to add members. Please try again.';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        return;
      }
      await context.read<ChatProvider>().loadConversations();
      if (!mounted) return;
      context.pop(true);
      return;
    }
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
    final isAddingMembers = widget.addMembersArgs != null;
    final canCreate =
        _selectedIds.length >= (isAddingMembers ? 1 : 2) && !_creating;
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
                      isAddingMembers ? 'Add people' : 'Create group chat',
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
            if (_selectedPeople.isNotEmpty)
              _SelectedPeopleStrip(
                people: _selectedPeople,
                onRemove: (person) {
                  if (!person.locked) {
                    setState(() => _selectedIds.remove(person.userId));
                  }
                },
              ),
            Expanded(child: _buildBody()),
            Container(
              color: const Color(0xFF111111),
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 52.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: canCreate
                        ? const LinearGradient(
                            colors: [
                              Color(0xFF28A8F5),
                              Color(0xFFB83FE0),
                              AppColors.socialPrimaryAction,
                            ],
                          )
                        : null,
                    color: canCreate ? null : const Color(0xFF82878A),
                    borderRadius: BorderRadius.circular(28.r),
                  ),
                  child: TextButton(
                    onPressed: canCreate ? _create : null,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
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
                            isAddingMembers ? 'Add' : 'Create',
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
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const ShimmerListLoader(
        itemCount: 8,
        itemHeight: 58,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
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
    final existingIds =
        widget.addMembersArgs?.existingParticipants
            .map((participant) => participant.userId)
            .toSet() ??
        const <int>{};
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
        final isExisting = existingIds.contains(friend.userId);
        final selected = isExisting || _selectedIds.contains(friend.userId);
        return Opacity(
          opacity: isExisting ? 0.45 : 1,
          child: InkWell(
            onTap: isExisting ? null : () => _toggle(friend),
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
          ),
        );
      },
    );
  }

  List<_SelectedPerson> get _selectedPeople {
    final people = <_SelectedPerson>[];
    final seen = <int>{};
    final existing = widget.addMembersArgs?.existingParticipants ?? const [];
    for (final participant in existing) {
      if (participant.userId <= 0 || !seen.add(participant.userId)) continue;
      people.add(
        _SelectedPerson(
          userId: participant.userId,
          name: participant.name,
          image: participant.avatar,
          locked: true,
        ),
      );
    }
    for (final friend in _friends) {
      if (!_selectedIds.contains(friend.userId) || !seen.add(friend.userId)) {
        continue;
      }
      people.add(
        _SelectedPerson(
          userId: friend.userId,
          name: friend.fullName,
          image: friend.userImage,
        ),
      );
    }
    return people;
  }
}

class _SelectedPerson {
  const _SelectedPerson({
    required this.userId,
    required this.name,
    this.image,
    this.locked = false,
  });

  final int userId;
  final String name;
  final String? image;
  final bool locked;
}

class _SelectedPeopleStrip extends StatelessWidget {
  const _SelectedPeopleStrip({required this.people, required this.onRemove});

  final List<_SelectedPerson> people;
  final ValueChanged<_SelectedPerson> onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        itemCount: people.length,
        separatorBuilder: (_, __) => SizedBox(width: 14.w),
        itemBuilder: (context, index) {
          final person = people[index];
          return Opacity(
            opacity: person.locked ? 0.55 : 1,
            child: SizedBox(
              width: 58.w,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _GroupAvatar(
                    image: person.image,
                    name: person.name,
                    size: 54.w,
                  ),
                  Positioned(
                    right: -3.w,
                    bottom: 3.h,
                    child: InkWell(
                      onTap: () => onRemove(person),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 28.w,
                        height: 28.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFF111111),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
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
