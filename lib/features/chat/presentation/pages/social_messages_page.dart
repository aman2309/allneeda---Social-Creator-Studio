import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/network/dio_client.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/get_user_profile_by_id.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../widgets/chat_profile_image.dart';
import 'social_chat_detail_page.dart' show SocialChatDetailArgs;
import 'social_contact_info_page.dart' show CreateGroupBottomSheet;

// Enable real chat socket APIs for mobile chat.
const bool _kEnableChatSocketApis = true;

/// Social messenger inbox page styled according to the social media design.
class SocialMessagesPage extends StatefulWidget {
  const SocialMessagesPage({super.key, this.embedded = false});

  /// Removes the page-level scaffold/header when this existing inbox is hosted
  /// inside the combined Inbox / Notifications screen.
  final bool embedded;

  @override
  State<SocialMessagesPage> createState() => _SocialMessagesPageState();
}

class _SocialMessagesPageState extends State<SocialMessagesPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _conversationScrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  Timer? _searchDebounce;
  List<_SuggestedAccount> _suggestedAccounts = const [];
  bool _loadingSuggestions = false;
  bool _suggestionsLoaded = false;
  String? _suggestionsError;
  final Set<String> _followingSuggestions = {};

  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _conversationScrollController.addListener(_onConversationScroll);
    loadPageData();
  }

  void _onConversationScroll() {
    if (!_conversationScrollController.hasClients) return;
    final position = _conversationScrollController.position;
    if (position.extentAfter > 240.h) return;
    context.read<ChatProvider>().loadMoreConversations();
  }

  /// Called when page becomes visible to load data
  void loadPageData() {
    print('[SOCIAL_MESSAGES] loadPageData() called');
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_kEnableChatSocketApis) {
        final provider = context.read<ChatProvider>();
        provider.initialize(search: _searchController.text);
      }
      _loadSuggestedAccounts();
    });
  }

  Future<void> _loadSuggestedAccounts({bool force = false}) async {
    if (_loadingSuggestions || (_suggestionsLoaded && !force)) return;
    setState(() {
      _loadingSuggestions = true;
      _suggestionsError = null;
    });
    try {
      final response = await di.sl<DioClient>().get(
        ApiEndpoints.suggestedUsers,
        queryParameters: const {'page': 1, 'limit': 10},
      );
      final body = response.data;
      final data = body is Map ? body['data'] : body;
      final rows = data is Map
          ? data['users'] ?? data['suggestions'] ?? data['data']
          : data;
      final suggestions = rows is List
          ? rows
                .whereType<Map>()
                .map(
                  (row) => _SuggestedAccount.fromJson(
                    Map<String, dynamic>.from(row),
                  ),
                )
                .where((account) => account.userId > 0)
                .toList(growable: false)
          : <_SuggestedAccount>[];
      if (!mounted) return;
      setState(() {
        _suggestedAccounts = suggestions;
        _loadingSuggestions = false;
        _suggestionsLoaded = true;
      });
    } catch (error) {
      debugPrint('[INBOX][SUGGESTIONS_ERROR] $error');
      if (mounted) {
        setState(() {
          _loadingSuggestions = false;
          _suggestionsLoaded = true;
          _suggestionsError = 'Unable to load suggested accounts';
        });
      }
    }
  }

  Future<void> _followSuggestion(_SuggestedAccount account) async {
    final trackingId = account.trackingId;
    if (!_followingSuggestions.add(trackingId)) return;
    setState(() {});
    var followId = account.mongoId;
    if (followId.isEmpty && account.userId > 0) {
      final profileResult = await di.sl<GetUserProfileById>()(
        account.userId.toString(),
      );
      followId = profileResult.fold(
        (_) => '',
        (response) => response.data?.id.trim() ?? '',
      );
    }
    if (!mounted) return;
    if (followId.isEmpty) {
      setState(() => _followingSuggestions.remove(trackingId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to identify this account')),
      );
      return;
    }
    final success = await context.read<FriendRequestProvider>().followUser(
      followId,
    );
    if (!mounted) return;
    setState(() {
      _followingSuggestions.remove(trackingId);
      if (success) {
        _suggestedAccounts = _suggestedAccounts
            .where((item) => item.userId != account.userId)
            .toList(growable: false);
      }
    });
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to follow this account')),
      );
    }
  }

  void _openSuggestedProfile(_SuggestedAccount account) {
    if (account.userId <= 0) return;
    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': account.userId.toString(),
        'userName': account.name,
        'userAvatar': account.image,
        'isOwnProfile': false,
      },
    );
  }

  /// Called to refresh data when navigating to this page
  Future<void> refreshData() async {
    if (!mounted) return;
    await Future.wait([
      context.read<ChatProvider>().loadConversations(
        search: _searchController.text,
      ),
      _loadSuggestedAccounts(force: true),
    ]);
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<ChatProvider>().loadConversations(
        search: _searchController.text,
      );
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _conversationScrollController.removeListener(_onConversationScroll);
    _searchController.dispose();
    _conversationScrollController.dispose();
    super.dispose();
  }

  List<_SocialMessageData> _convertConversationsToMessageData(
    List<ChatConversation> conversations,
    AppLocalizations localizations,
  ) {
    return conversations.map((conv) {
      final lastMessage = conv.lastMessage;
      final messageType = lastMessage?.type.trim().toLowerCase();
      final subtitle =
          lastMessage?.textMessage ??
          (lastMessage?.fileImage != null
              ? switch (messageType) {
                  'video' => 'Video',
                  'audio' || 'voice' || 'voice_message' => 'Voice message',
                  'file' || 'document' => 'File',
                  _ => 'Image',
                }
              : (lastMessage?.emozi ?? ''));

      String timeLabel = '';
      final messageTime = conv.lastMessageTime ?? lastMessage?.createdAt;
      if (messageTime != null) {
        final now = DateTime.now();
        final difference = now.difference(messageTime);

        if (difference.inDays == 0) {
          timeLabel = DateFormat('h:mm a').format(messageTime);
        } else if (difference.inDays == 1) {
          timeLabel = localizations.notificationsYesterday;
        } else if (difference.inDays < 7) {
          timeLabel = DateFormat('EEEE').format(messageTime);
        } else {
          timeLabel = DateFormat('MMM d, yyyy').format(messageTime);
        }
      }

      return _SocialMessageData(
        conversationId: conv.conversationId,
        name: conv.otherUserName,
        otherUserId: conv.otherUserId,
        subtitle: subtitle,
        timeLabel: timeLabel,
        avatarAsset: conv.otherUserAvatar,
        avatarInitials: conv.otherUserName.isNotEmpty
            ? conv.otherUserName[0].toUpperCase()
            : '?',
        avatarBackgroundColor: const Color(0xFF111111),
        avatarTextColor: Colors.white,
        unreadCount: conv.unreadCount,
        badgeLabel: conv.isPinned ? 'Pinned' : null,
        badgeColor: conv.isPinned ? AppColors.dashboardPink : null,
        muted: conv.muted,
        isOnline: conv.isOnline,
        isLocked: conv.isLocked,
        isGroup: conv.isGroup,
        isArchived: conv.isArchived,
        participants: conv.participants,
      );
    }).toList();
  }

  Widget _buildMessagesList(
    AppLocalizations localizations,
    _ChatListState state,
  ) {
    final filteredMessages = _convertConversationsToMessageData(
      state.conversations,
      localizations,
    );
    const showSuggestions = true;

    return RefreshIndicator(
      color: AppColors.dashboardPink,
      backgroundColor: const Color(0xFF171717),
      onRefresh: refreshData,
      child: ListView.separated(
        controller: _conversationScrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        itemBuilder: (context, index) {
          if (index == filteredMessages.length && showSuggestions) {
            return _SuggestedAccountsSection(
              accounts: _suggestedAccounts,
              loading: _loadingSuggestions,
              error: _suggestionsError,
              followingIds: _followingSuggestions,
              onFollow: _followSuggestion,
              onProfileTap: _openSuggestedProfile,
              onRetry: () => _loadSuggestedAccounts(force: true),
            );
          }
          if (index >= filteredMessages.length + (1)) {
            return const ShimmerListLoader(
              itemCount: 1,
              itemHeight: 62,
              padding: EdgeInsets.zero,
            );
          }
          final item = filteredMessages[index];
          return RepaintBoundary(
            child: _MessageTile(
              data: item,
              timeLabel: item.timeLabel,
              onTap: () {
                context.push(
                  AppRoutes.socialMessageDetail,
                  extra: SocialChatDetailArgs(
                    contactName: item.name,
                    conversationId: item.conversationId,
                    otherUserId: item.otherUserId,
                    avatarAsset: item.avatarAsset,
                    isOnline: item.isOnline,
                    isGroup: item.isGroup,
                    participants: item.participants,
                  ),
                );
              },
            ),
          );
        },
        separatorBuilder: (_, __) => SizedBox(height: 18.h),
        itemCount:
            filteredMessages.length + (1) + (state.isLoadingMore ? 1 : 0),
      ),
    );
  }

  void _openCreateGroup(BuildContext context) {
    context.push(AppRoutes.socialCreateGroup);
  }

  void _openAddOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AddOptionsBottomSheet(),
    );
  }

  Future<void> _openCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo captured: ${image.name}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening camera: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    Widget header;
    if (!widget.embedded) {
      header = _HeaderSection(
        controller: _searchController,
        title: localizations.translate('socialInboxTitle') ?? 'Inbox',
        searchPlaceholder:
            localizations.translate('socialSearchPlaceholder') ?? 'Search',
        onCameraPressed: _openCamera,
        onAddPressed: () => _openAddOptions(context),
        showSettingsIcon: true,
      );
    } else {
      header = Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0.h),
        child: Row(
          children: [
            Expanded(
              child: _SearchField(
                _searchController,
                localizations.translate('socialSearchPlaceholder') ?? 'Search',
              ),
            ),
            SizedBox(width: 8.w),
            _CircleActionButton(
              assetPath: AppAssets.inboxAddUser,
              onPressed: () => _openCreateGroup(context),
            ),
          ],
        ),
      );
    }

    final body = Selector<ChatProvider, _ChatListState>(
      selector: (_, provider) => _ChatListState(
        error: provider.error,
        conversations: provider.conversations,
        hasLoaded: provider.hasLoadedConversations,
        isLoading: provider.isLoadingConversations,
        isLoadingMore: provider.isLoadingMoreConversations,
        isConnecting: provider.isConnecting,
        isConnected: provider.isConnected,
      ),
      shouldRebuild: (prev, next) => prev != next,
      builder: (context, state, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.error != null &&
                state.conversations.isEmpty &&
                state.hasLoaded &&
                !state.isLoading)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Colors.white38,
                        size: 42.r,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        state.error!.message ?? 'Unable to load messages',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              if (state.isConnecting && !state.isConnected)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Center(child: ThemedLoader.small()),
                ),
              if (state.isLoading && state.conversations.isEmpty)
                const Expanded(
                  child: ShimmerListLoader(
                    itemCount: 8,
                    itemHeight: 66,
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                  ),
                )
              else
                Expanded(child: _buildMessagesList(localizations, state)),
            ],
          ],
        );
      },
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        Expanded(child: body),
      ],
    );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(bottom: false, child: content),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({
    required this.controller,
    required this.title,
    required this.searchPlaceholder,
    required this.onCameraPressed,
    required this.onAddPressed,
    this.showSettingsIcon = false,
  });

  final TextEditingController controller;
  final String title;
  final String searchPlaceholder;
  final VoidCallback onCameraPressed;
  final VoidCallback onAddPressed;
  final bool showSettingsIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.sora(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(child: _SearchField(controller, searchPlaceholder)),
              SizedBox(width: 12.w),
              _CircleActionButton(
                icon: Icons.camera_alt_outlined,
                onPressed: onCameraPressed,
              ),
              SizedBox(width: 12.w),
              _CircleActionButton(icon: Icons.add, onPressed: onAddPressed),
              if (showSettingsIcon) ...[
                SizedBox(width: 12.w),
                _CircleActionButton(
                  icon: Icons.settings_outlined,
                  onPressed: () {
                    context.push(AppRoutes.socialChatSettings);
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField(this.controller, this.placeholder);

  final TextEditingController controller;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.borderDark1,
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Center(
        child: TextField(
          controller: controller,
          style: GoogleFonts.sora(fontSize: 14.sp, color: Colors.white),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.sora(fontSize: 14.sp, color: Colors.white38),
            prefixIcon: Padding(
              padding: EdgeInsets.all(12.w),
              child: Image.asset(
                AppAssets.inboxSearch,
                width: 20.w,
                height: 20.w,
                fit: BoxFit.contain,
              ),
            ),
            prefixIconConstraints: BoxConstraints(
              minWidth: 44.w,
              minHeight: 44.w,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 12.h),
            border: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            isDense: true,
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    this.icon,
    this.assetPath,
    required this.onPressed,
  }) : assert(icon != null || assetPath != null);

  final IconData? icon;
  final String? assetPath;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderDark1, width: 1.5),
        ),
        alignment: Alignment.center,
        child: assetPath != null
            ? Image.asset(
                assetPath!,
                width: 22.w,
                height: 22.w,
                fit: BoxFit.contain,
              )
            : Icon(icon, size: 22.w, color: Colors.white),
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.data,
    required this.timeLabel,
    required this.onTap,
  });

  final _SocialMessageData data;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: 92.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar
            _Avatar(data: data),

            SizedBox(width: 16.w),

            // Name + Time + Message + Unread
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.sora(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        timeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.sora(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.sora(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                      if (data.unreadCount > 0) ...[
                        SizedBox(width: 8.w),
                        _UnreadBubble(count: data.unreadCount),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.data});

  final _SocialMessageData data;

  @override
  Widget build(BuildContext context) {
    final bool isOnline = data.isOnline;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Black circular background/ring
        Container(
          width: 66.w,
          height: 66.w,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
          ),
          padding: EdgeInsets.all(2.w),
          child: ClipOval(
            child: Container(
              color: Colors.black,
              child: ChatProfileImage(
                source: data.avatarAsset,
                displayName: data.name,
                width: 62.w,
                height: 62.w,
                borderRadius: BorderRadius.circular(100.r),
                backgroundColor: Colors.black,
                textColor: Colors.white,
              ),
            ),
          ),
        ),

        // Online / Offline indicator
        Positioned(
          right: -1.w,
          bottom: -1.w,
          child: Container(
            width: 17.w,
            height: 17.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOnline
                  ? const Color(0xFF43B049)
                  : const Color(0xFF8E8E93),
              border: Border.all(color: const Color(0xFF111111), width: 2.5.w),
            ),
          ),
        ),
      ],
    );
  }
}

class _UnreadBubble extends StatelessWidget {
  const _UnreadBubble({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 30.w, minHeight: 30.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.socialPrimaryAction,
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: GoogleFonts.sora(
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _SuggestedAccountsSection extends StatelessWidget {
  const _SuggestedAccountsSection({
    required this.accounts,
    required this.loading,
    required this.error,
    required this.followingIds,
    required this.onFollow,
    required this.onProfileTap,
    required this.onRetry,
  });

  final List<_SuggestedAccount> accounts;
  final bool loading;
  final String? error;
  final Set<String> followingIds;
  final ValueChanged<_SuggestedAccount> onFollow;
  final ValueChanged<_SuggestedAccount> onProfileTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading && accounts.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(),
            SizedBox(height: 12.h),
            const ShimmerListLoader(
              itemCount: 3,
              itemHeight: 58,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      );
    }
    if (accounts.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(),
            SizedBox(height: 14.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  Text(
                    error ?? 'No suggestions right now',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white54,
                    ),
                  ),
                  if (error != null) ...[
                    SizedBox(height: 8.h),
                    TextButton(
                      onPressed: onRetry,
                      child: const Text('Try again'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: 6.h, bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(),
          SizedBox(height: 16.h),
          SizedBox(
            height: 235.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: accounts.length,
              separatorBuilder: (_, __) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final account = accounts[index];
                final following = followingIds.contains(account.trackingId);
                return Container(
                  width: 160.w,
                  padding: EdgeInsets.fromLTRB(14.w, 18.h, 14.w, 14.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onProfileTap(account),
                        child: ClipOval(
                          child: SizedBox.square(
                            dimension: 88.w,
                            child: account.image.isEmpty
                                ? ColoredBox(
                                    color: const Color(0xFF171717),
                                    child: Center(
                                      child: Text(
                                        account.name[0].toUpperCase(),
                                        style: GoogleFonts.sora(
                                          color: Colors.white,
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  )
                                : AppCachedNetworkImage(
                                    imageUrl: account.image,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onProfileTap(account),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.sora(
                              color: Colors.white,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 38.h,
                        child: FilledButton.icon(
                          onPressed: following ? null : () => onFollow(account),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.socialPrimaryAction,
                            disabledBackgroundColor: AppColors
                                .socialPrimaryAction
                                .withValues(alpha: 0.55),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          icon: following
                              ? SizedBox.square(
                                  dimension: 14.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 18.w,
                                ),
                          label: Text(
                            'Follow',
                            style: GoogleFonts.sora(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _title() {
    return Text(
      'Suggested accounts',
      style: GoogleFonts.sora(
        color: Colors.white,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _SuggestedAccount {
  const _SuggestedAccount({
    required this.mongoId,
    required this.userId,
    required this.name,
    required this.image,
  });

  factory _SuggestedAccount.fromJson(Map<String, dynamic> json) {
    final nested = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : const <String, dynamic>{};
    final firstName =
        json['firstName']?.toString() ?? nested['firstName']?.toString() ?? '';
    final lastName =
        json['lastName']?.toString() ?? nested['lastName']?.toString() ?? '';
    final fullName = json['fullName']?.toString().trim();
    final name = fullName?.isNotEmpty == true
        ? fullName!
        : '$firstName $lastName'.trim();
    return _SuggestedAccount(
      mongoId:
          json['_id']?.toString().trim() ??
          nested['_id']?.toString().trim() ??
          '',
      userId:
          int.tryParse(
            '${json['user_id'] ?? nested['user_id'] ?? json['userId'] ?? 0}',
          ) ??
          0,
      name: name.isEmpty ? 'User' : name,
      image:
          json['user_image']?.toString().trim() ??
          nested['user_image']?.toString().trim() ??
          '',
    );
  }

  final String mongoId;
  final int userId;
  final String name;
  final String image;

  String get trackingId => mongoId.isNotEmpty ? mongoId : 'user-$userId';
}

class _ChatListState {
  const _ChatListState({
    required this.error,
    required this.conversations,
    required this.hasLoaded,
    required this.isLoading,
    required this.isLoadingMore,
    required this.isConnecting,
    required this.isConnected,
  });

  final dynamic error;
  final List<ChatConversation> conversations;
  final bool hasLoaded;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isConnecting;
  final bool isConnected;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _ChatListState &&
          runtimeType == other.runtimeType &&
          error == other.error &&
          identical(conversations, other.conversations) &&
          hasLoaded == other.hasLoaded &&
          isLoading == other.isLoading &&
          isLoadingMore == other.isLoadingMore &&
          isConnecting == other.isConnecting &&
          isConnected == other.isConnected;

  @override
  int get hashCode => Object.hash(
    error,
    conversations,
    hasLoaded,
    isLoading,
    isLoadingMore,
    isConnecting,
    isConnected,
  );
}

class _SocialMessageData {
  const _SocialMessageData({
    required this.conversationId,
    required this.name,
    required this.otherUserId,
    required this.subtitle,
    required this.timeLabel,
    this.avatarAsset,
    this.avatarInitials,
    this.avatarBackgroundColor = const Color(0xFF111111),
    this.avatarTextColor,
    this.unreadCount = 0,
    this.badgeLabel,
    this.badgeColor,
    this.muted = false,
    this.isOnline = false,
    this.isLocked = false,
    this.isGroup = false,
    this.isArchived = false,
    this.participants = const [],
  });

  final int conversationId;
  final String name;
  final int otherUserId;
  final String subtitle;
  final String timeLabel;
  final String? avatarAsset;
  final String? avatarInitials;
  final Color avatarBackgroundColor;
  final Color? avatarTextColor;
  final int unreadCount;
  final String? badgeLabel;
  final Color? badgeColor;
  final bool muted;
  final bool isOnline;
  final bool isLocked;
  final bool isGroup;
  final bool isArchived;
  final List<ChatParticipant> participants;
}

class _AddOptionsBottomSheet extends StatelessWidget {
  const _AddOptionsBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 20.w, right: 20.w),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 60.h),
              _AddOptionButton(
                iconPath: 'assets/icons/social/ri_user_add_line.svg',
                label: 'Add new contact',
                onTap: () {
                  Navigator.of(context).pop();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (context) => const _AddNewContactBottomSheet(),
                  );
                },
              ),
              SizedBox(height: 10.h),
              _AddOptionButton(
                iconPath: 'assets/icons/social/tabler_users.svg',
                label: 'Add new group',
                onTap: () {
                  Navigator.of(context).pop();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (context) => const CreateGroupBottomSheet(),
                  );
                },
              ),
              SizedBox(height: 30.h),
            ],
          ),
          Positioned(
            top: 14.h,
            right: 13.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF38383A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/social/cross.svg',
                    width: 12.752.w,
                    height: 12.752.w,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddOptionButton extends StatelessWidget {
  const _AddOptionButton({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  final String iconPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 60.h,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(10.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 18.5.w),
        child: Row(
          children: [
            SvgPicture.asset(iconPath, width: 25.w, height: 25.w),
            SizedBox(width: 10.w),
            Text(
              label,
              style: GoogleFonts.sora(
                fontSize: 15.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddNewContactBottomSheet extends StatefulWidget {
  const _AddNewContactBottomSheet();

  @override
  State<_AddNewContactBottomSheet> createState() =>
      _AddNewContactBottomSheetState();
}

class _AddNewContactBottomSheetState extends State<_AddNewContactBottomSheet> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _syncToPhone = false;
  final String _selectedCountry = 'United States';
  final String _countryCode = '+1';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.fromLTRB(11.5.w, 74.h, 11.5.w, 80.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Name fields container
                    Container(
                      height: 92.h,
                      width: 367.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF353536),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Column(
                        children: [
                          // First name field
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 19.w),
                              child: TextField(
                                controller: _firstNameController,
                                style: GoogleFonts.sora(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.5),
                                  letterSpacing: 0.2,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'First name',
                                  hintStyle: GoogleFonts.sora(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.5),
                                    letterSpacing: 0.2,
                                  ),
                                  border: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.only(top: 25.h),
                                ),
                              ),
                            ),
                          ),
                          // Divider
                          Container(
                            height: 1.h,
                            width: 329.w,
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          // Last name field
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 19.w),
                              child: TextField(
                                controller: _lastNameController,
                                style: GoogleFonts.sora(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.5),
                                  letterSpacing: 0.2,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Last name',
                                  hintStyle: GoogleFonts.sora(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.5),
                                    letterSpacing: 0.2,
                                  ),
                                  border: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.only(top: 10.h),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Phone field container
                    Container(
                      height: 92.h,
                      width: 367.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF353536),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Column(
                        children: [
                          // Phone label and country selector row
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(19.w, 16.h, 19.w, 0),
                              child: Row(
                                children: [
                                  Text(
                                    'Phone',
                                    style: GoogleFonts.sora(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      // TODO: Show country selector
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _selectedCountry,
                                          style: GoogleFonts.sora(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                        SizedBox(width: 4.w),
                                        Icon(
                                          Icons.arrow_forward_ios,
                                          size: 18.w,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Divider
                          Container(
                            height: 1.h,
                            width: 210.w,
                            margin: EdgeInsets.only(left: 167.w),
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          // Mobile label and phone input row
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(19.w, 0, 19.w, 0),
                              child: Row(
                                children: [
                                  Text(
                                    'Mobile',
                                    style: GoogleFonts.sora(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  SizedBox(width: 59.5.w),
                                  Text(
                                    _countryCode,
                                    style: GoogleFonts.sora(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      style: GoogleFonts.sora(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'enter phone number',
                                        hintStyle: GoogleFonts.sora(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white.withValues(
                                            alpha: 0.5,
                                          ),
                                          letterSpacing: 0.2,
                                        ),
                                        border: InputBorder.none,
                                        errorBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        disabledBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Sync contact toggle
                    Container(
                      height: 51.h,
                      width: 367.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF353536),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 19.w),
                      child: Row(
                        children: [
                          Text(
                            'Sync contact to phone',
                            style: GoogleFonts.sora(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _syncToPhone = !_syncToPhone;
                              });
                            },
                            child: Container(
                              width: 60.w,
                              height: 30.h,
                              decoration: BoxDecoration(
                                color: _syncToPhone
                                    ? AppColors.dashboardPink
                                    : const Color(0xFF4F4F4F),
                                borderRadius: BorderRadius.circular(60.r),
                              ),
                              child: AnimatedAlign(
                                duration: const Duration(milliseconds: 200),
                                alignment: _syncToPhone
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 28.w,
                                  height: 28.w,
                                  margin: EdgeInsets.all(1.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // QR code option
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push(AppRoutes.socialScanQr);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/social/qr_code.svg',
                            width: 24.w,
                            height: 24.w,
                          ),
                          SizedBox(width: 10.w),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                AppColors.dashboardPink,
                                AppColors.dashboardOrange,
                              ],
                            ).createShader(bounds),
                            child: Text(
                              'Add via QR code',
                              style: GoogleFonts.sora(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Title
            Positioned(
              top: 29.h,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Add new contact',
                  style: GoogleFonts.sora(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Dismiss button
            Positioned(
              top: 14.h,
              right: 13.w,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF38383A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/social/cross.svg',
                      width: 12.752.w,
                      height: 12.752.w,
                    ),
                  ),
                ),
              ),
            ),
            // Add button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 20.h),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        // TODO: Handle add contact
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 172.w,
                        height: 51.h,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Center(
                          child: Text(
                            'Add',
                            style: GoogleFonts.sora(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
}
