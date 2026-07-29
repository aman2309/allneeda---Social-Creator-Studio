import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/features/friend_requests/presentation/providers/friend_request_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/usecases/get_user_profile_by_id.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/network/dio_client.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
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
  final ImagePicker _imagePicker = ImagePicker();
  final LocalAuthentication _localAuth = LocalAuthentication();
  Timer? _searchDebounce;
  int _selectedFilterIndex = 0;
  bool _isAuthenticated = false;
  bool _isArchivedEditMode = false;
  final Set<int> _selectedArchivedMessages = {};
  bool _isLockedEditMode = false;
  final Set<int> _selectedLockedMessages = {};
  List<_SuggestedAccount> _suggestedAccounts = const [];
  bool _loadingSuggestions = false;
  bool _suggestionsLoaded = false;
  String? _suggestionsError;
  final Set<String> _followingSuggestions = {};

  static const List<_SocialFilterOption> _filterOptions = [
    _SocialFilterOption(labelKey: 'socialFilterAll'),
    _SocialFilterOption(labelKey: 'socialFilterUnread'),
    _SocialFilterOption(labelKey: 'socialFilterLocked'),
    _SocialFilterOption(labelKey: 'socialFilterGroups'),
    _SocialFilterOption(labelKey: 'socialFilterArchived'),
  ];

  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    loadPageData();
  }

  /// Called when page becomes visible to load data
  void loadPageData() {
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

  List<_SocialMessageData> _convertConversationsToMessageData(
    List<ChatConversation> conversations,
    AppLocalizations localizations,
  ) {
    return conversations.map((conv) {
      final lastMessage = conv.lastMessage;
      final subtitle =
          lastMessage?.textMessage ??
          (lastMessage?.fileImage != null
              ? 'Image'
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

  List<_SocialMessageData> _filteredMessages(
    List<ChatConversation> conversations,
    AppLocalizations localizations,
  ) {
    final messageData = _convertConversationsToMessageData(
      conversations,
      localizations,
    );

    switch (_selectedFilterIndex) {
      case 0: // All
        return messageData;
      case 1: // Unread
        return messageData.where((msg) => msg.unreadCount > 0).toList();
      case 2: // Locked chats
        return messageData.where((msg) => msg.isLocked).toList();
      case 3: // Groups
        return messageData.where((msg) => msg.isGroup).toList();
      case 4: // Archived
        return messageData.where((msg) => msg.isArchived).toList();
      default:
        return messageData;
    }
  }

  Future<bool> _authenticateWithBiometrics() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!isAvailable && !isDeviceSupported) {
        if (mounted) {
          _showErrorDialog(
            'Biometric Not Available',
            'Biometric authentication is not available on this device.',
          );
        }
        return false;
      }

      final availableBiometrics = await _localAuth.getAvailableBiometrics();

      if (availableBiometrics.isEmpty) {
        if (mounted) {
          _showErrorDialog(
            'Biometric Not Set Up',
            'Please set up biometric authentication in your device settings.',
          );
        }
        return false;
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access locked chats',
      );

      return didAuthenticate;
    } on PlatformException catch (e) {
      debugPrint('Biometric authentication error: $e');
      if (mounted) {
        _showErrorDialog(
          'Authentication Error',
          'An error occurred during authentication. Please try again.',
        );
      }
      return false;
    } catch (e) {
      debugPrint('Error during biometric authentication: $e');
      if (mounted) {
        _showErrorDialog(
          'Authentication Error',
          'An error occurred during authentication. Please try again.',
        );
      }
      return false;
    }
  }

  Widget _buildMessagesList(
    AppLocalizations localizations,
    ChatProvider provider,
  ) {
    final filteredMessages = _filteredMessages(
      provider.conversations,
      localizations,
    );
    final showSuggestions = _selectedFilterIndex == 0;

    final children = <Widget>[
      filteredMessages.isEmpty && !showSuggestions
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(40.w),
                child: Text(
                  _selectedFilterIndex == 1
                      ? (localizations.translate('socialFilterUnread') ??
                            'Unread')
                      : _selectedFilterIndex == 2
                      ? (localizations.translate('socialFilterLocked') ??
                            'Locked chats')
                      : _selectedFilterIndex == 3
                      ? (localizations.translate('socialFilterGroups') ??
                            'Groups')
                      : _selectedFilterIndex == 4
                      ? (localizations.translate('socialFilterArchived') ??
                            'Archived')
                      : 'No conversations yet',
                  style: GoogleFonts.sora(
                    fontSize: 13.sp,
                    color: const Color(0xFF6A6C6B),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : RefreshIndicator(
              color: AppColors.dashboardPink,
              backgroundColor: const Color(0xFF171717),
              onRefresh: refreshData,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                itemBuilder: (context, index) {
                  if (index == filteredMessages.length) {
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
                  final item = filteredMessages[index];
                  final timeLabel =
                      item.timeLabel == localizations.notificationsYesterday
                      ? localizations.notificationsYesterday
                      : item.timeLabel;
                  final isArchivedEditMode =
                      _selectedFilterIndex == 4 && _isArchivedEditMode;
                  final isLockedEditMode =
                      _selectedFilterIndex == 2 && _isLockedEditMode;
                  final isSelected = isArchivedEditMode
                      ? _selectedArchivedMessages.contains(index)
                      : isLockedEditMode
                      ? _selectedLockedMessages.contains(index)
                      : false;
                  return RepaintBoundary(
                    child: _MessageTile(
                      data: item,
                      timeLabel: timeLabel,
                      isArchivedEditMode:
                          isArchivedEditMode || isLockedEditMode,
                      isSelected: isSelected,
                      onTap: () {
                        if (isArchivedEditMode) {
                          // Toggle selection in archived edit mode
                          setState(() {
                            if (isSelected) {
                              _selectedArchivedMessages.remove(index);
                            } else {
                              _selectedArchivedMessages.add(index);
                            }
                          });
                        } else if (isLockedEditMode) {
                          // Toggle selection in locked edit mode
                          setState(() {
                            if (isSelected) {
                              _selectedLockedMessages.remove(index);
                            } else {
                              _selectedLockedMessages.add(index);
                            }
                          });
                        } else if (item.isLocked) {
                          _handleLockedChatTap(item);
                        } else {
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
                        }
                      },
                    ),
                  );
                },
                separatorBuilder: (_, __) => SizedBox(height: 18.h),
                itemCount: filteredMessages.length + (showSuggestions ? 1 : 0),
              ),
            ),
    ];

    if (_selectedFilterIndex == 4 && _isArchivedEditMode) {
      children.add(
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _ArchivedActionBar(
            onUnarchive: () {
              // TODO: Implement unarchive
              setState(() {
                _isArchivedEditMode = false;
                _selectedArchivedMessages.clear();
              });
            },
            onReadAll: () {
              // TODO: Implement read all
              setState(() {
                _isArchivedEditMode = false;
                _selectedArchivedMessages.clear();
              });
            },
            onDelete: () {
              // TODO: Implement delete
              setState(() {
                _isArchivedEditMode = false;
                _selectedArchivedMessages.clear();
              });
            },
          ),
        ),
      );
    }

    if (_selectedFilterIndex == 2 && _isLockedEditMode) {
      children.add(
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _ArchivedActionBar(
            onUnarchive: () {
              // TODO: Implement unlock
              setState(() {
                _isLockedEditMode = false;
                _selectedLockedMessages.clear();
              });
            },
            onReadAll: () {
              // TODO: Implement read all
              setState(() {
                _isLockedEditMode = false;
                _selectedLockedMessages.clear();
              });
            },
            onDelete: () {
              // TODO: Implement delete
              setState(() {
                _isLockedEditMode = false;
                _selectedLockedMessages.clear();
              });
            },
            firstActionLabel: 'Unlock',
            secondActionLabel: 'Read all',
            thirdActionLabel: 'Delete',
          ),
        ),
      );
    }

    return Stack(children: children);
  }

  Future<void> _handleLockedChatTap(_SocialMessageData message) async {
    // Authentication is already done when opening locked chats filter
    // Just navigate to chat detail
    if (mounted) {
      context.push(
        AppRoutes.socialMessageDetail,
        extra: SocialChatDetailArgs(
          contactName: message.name,
          conversationId: message.conversationId,
          otherUserId: message.otherUserId,
          avatarAsset: message.avatarAsset,
          isOnline: message.isOnline,
          isGroup: message.isGroup,
          participants: message.participants,
        ),
      );
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          title,
          style: GoogleFonts.sora(
            fontSize: 17.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.sora(
            fontSize: 13.sp,
            color: const Color(0xFF6A6C6B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.sora(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.dashboardPink,
              ),
            ),
          ),
        ],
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
        // Handle the captured image
        // You can navigate to a preview page, upload it, or process it here
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo captured: ${image.name}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening camera: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showArchivedEditOptions(
    BuildContext context,
    AppLocalizations localizations,
    Offset tapPosition,
  ) async {
    final RenderBox? overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay != null) {
      final RelativeRect position = RelativeRect.fromRect(
        Rect.fromLTWH(tapPosition.dx, tapPosition.dy, 0, 0),
        Offset.zero & overlay.size,
      );

      await showMenu(
        context: context,
        position: position,
        color: Colors.black,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        elevation: 8,
        items: [
          PopupMenuItem(
            child: _EditOptionTile(
              label: 'Select Chats',
              icon: Icons.check_circle_outline,
              onTap: () {
                Navigator.of(context).pop();
                setState(() {
                  _isArchivedEditMode = true;
                });
              },
            ),
          ),
          PopupMenuItem(
            padding: EdgeInsets.zero,
            height: 1.h,
            child: Container(
              height: 1.h,
              decoration: const BoxDecoration(color: Colors.white),
            ),
          ),

          PopupMenuItem(
            child: _EditOptionTile(
              label: 'Edit Archive Settings',
              icon: Icons.settings_outlined,
              onTap: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.socialArchiveChatSettings);
              },
            ),
          ),
        ],
      );
    }
  }

  void _showLockedEditOptions(
    BuildContext context,
    AppLocalizations localizations,
    Offset tapPosition,
  ) async {
    final RenderBox? overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay != null) {
      final RelativeRect position = RelativeRect.fromRect(
        Rect.fromLTWH(tapPosition.dx, tapPosition.dy, 0, 0),
        Offset.zero & overlay.size,
      );

      await showMenu(
        context: context,
        position: position,
        color: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        elevation: 8,
        items: [
          PopupMenuItem(
            child: _EditOptionTile(
              label: 'Select Chats',
              icon: Icons.check_circle_outline,
              onTap: () {
                Navigator.of(context).pop();
                setState(() {
                  _isLockedEditMode = true;
                });
              },
            ),
          ),
          PopupMenuItem(
            padding: EdgeInsets.zero,
            height: 1.h,
            child: Container(
              height: 1.h,
              decoration: const BoxDecoration(color: Colors.white),
            ),
          ),
          PopupMenuItem(
            child: _EditOptionTile(
              label: 'Settings',
              icon: Icons.settings_outlined,
              onTap: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.socialChatLockSettings);
              },
            ),
          ),
        ],
      );
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final filters = _filterOptions
        .map(
          (option) =>
              localizations.translate(option.labelKey) ?? option.labelKey,
        )
        .toList(growable: false);

    final content = Consumer<ChatProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.embedded)
              _HeaderSection(
                controller: _searchController,
                title: localizations.translate('socialInboxTitle') ?? 'Inbox',
                searchPlaceholder:
                    localizations.translate('socialSearchPlaceholder') ??
                    'Search',
                onCameraPressed: _openCamera,
                onAddPressed: () => _openAddOptions(context),
                showSettingsIcon: _selectedFilterIndex == 0,
              )
            else
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: _SearchField(
                        _searchController,
                        localizations.translate('socialSearchPlaceholder') ??
                            'Search',
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _CircleActionButton(
                      icon: Icons.group_add_outlined,
                      onPressed: () => _openCreateGroup(context),
                    ),
                  ],
                ),
              ),
            if (provider.error != null &&
                provider.conversations.isEmpty &&
                provider.hasLoadedConversations &&
                !provider.isLoadingConversations)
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
                        provider.error!.message ?? 'Unable to load messages',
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
              if (provider.isConnecting && !provider.isConnected)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Center(child: ThemedLoader.small()),
                ),
              if (!widget.embedded)
                _FilterSection(
                  filters: filters,
                  selectedIndex: _selectedFilterIndex,
                  onFilterSelected: (index) async {
                    // If selecting locked chats filter, authenticate first
                    if (index == 2 && !_isAuthenticated) {
                      final authenticated = await _authenticateWithBiometrics();
                      if (!authenticated) {
                        return; // Don't switch to locked chats if auth fails
                      }
                      setState(() {
                        _isAuthenticated = true;
                        _selectedFilterIndex = index;
                      });
                    } else {
                      setState(() {
                        _selectedFilterIndex = index;
                        // Reset authentication when switching away from locked chats
                        if (index != 2) {
                          _isAuthenticated = false;
                        }
                      });
                    }
                  },
                ),
              if (!widget.embedded) SizedBox(height: 8.h),
              if (_selectedFilterIndex == 2) // Locked chats section
                _LockedChatsSection(
                  localizations: localizations,
                  isEditMode: _isLockedEditMode,
                  onDonePressed: () {
                    setState(() {
                      _isLockedEditMode = false;
                      _selectedLockedMessages.clear();
                    });
                  },
                  onEditPressed: () {
                    // Not used - handled by onEditTapDown
                  },
                  onEditTapDown: (context, position) {
                    _showLockedEditOptions(context, localizations, position);
                  },
                ),
              if (_selectedFilterIndex == 4) // Archived section
                _ArchivedSection(
                  localizations: localizations,
                  isEditMode: _isArchivedEditMode,
                  onDonePressed: () {
                    setState(() {
                      _isArchivedEditMode = false;
                      _selectedArchivedMessages.clear();
                    });
                  },
                  onEditPressed: () {
                    // Not used - handled by onEditTapDown
                  },
                  onEditTapDown: (context, position) {
                    _showArchivedEditOptions(context, localizations, position);
                  },
                ),
              if (_selectedFilterIndex == 4) SizedBox(height: 8.h),
              if (provider.isLoadingConversations &&
                  provider.conversations.isEmpty)
                const Expanded(child: Center(child: ThemedLoader()))
              else
                Expanded(child: _buildMessagesList(localizations, provider)),
            ],
          ],
        );
      },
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
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Center(
        child: TextField(
          controller: controller,
          style: GoogleFonts.sora(fontSize: 14.sp, color: Colors.white),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.sora(fontSize: 14.sp, color: Colors.white38),
            prefixIcon: Icon(Icons.search, color: Colors.white, size: 20.w),
            prefixIconConstraints: BoxConstraints(minWidth: 32.w),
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
  const _CircleActionButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, size: 22.w, color: Colors.white),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.filters,
    required this.selectedIndex,
    required this.onFilterSelected,
  });

  final List<String> filters;
  final int selectedIndex;
  final ValueChanged<int> onFilterSelected;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onFilterSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isSelected ? null : const Color(0xFF111111),
                gradient: isSelected ? _gradient : null,
                borderRadius: BorderRadius.circular(100.r),
                border: isSelected
                    ? null
                    : Border.all(color: const Color(0x33FFFFFF), width: 1.w),
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF6A6C6B),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.data,
    required this.timeLabel,
    required this.onTap,
    this.isArchivedEditMode = false,
    this.isSelected = false,
  });

  final _SocialMessageData data;
  final String timeLabel;
  final VoidCallback onTap;
  final bool isArchivedEditMode;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isArchivedEditMode) ...[
              _SelectionCheckbox(isSelected: isSelected),
              SizedBox(width: 10.w),
            ],
            _Avatar(data: data),
            SizedBox(width: 14.w),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          data.name,
                          style: GoogleFonts.sora(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          data.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.sora(
                            fontSize: 12.sp,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        timeLabel,
                        style: GoogleFonts.sora(
                          fontSize: 11.sp,
                          color: Colors.white54,
                        ),
                      ),
                      SizedBox(height: 7.h),
                      if (data.badgeLabel != null)
                        _BadgeLabel(
                          label: data.badgeLabel!,
                          backgroundColor:
                              data.badgeColor ?? AppColors.socialPrimaryAction,
                        )
                      else if (data.unreadCount > 0)
                        _UnreadBubble(count: data.unreadCount),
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
    return ChatProfileImage(
      source: data.avatarAsset,
      displayName: data.name,
      width: 56.w,
      height: 56.w,
      borderRadius: BorderRadius.circular(100.r),
      backgroundColor: data.avatarBackgroundColor,
      textColor: data.avatarTextColor ?? Colors.white,
    );
  }
}

class _UnreadBubble extends StatelessWidget {
  const _UnreadBubble({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 9 ? '9+' : '$count';
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.socialPrimaryAction,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: GoogleFonts.sora(
          fontSize: 10.sp,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _BadgeLabel extends StatelessWidget {
  const _BadgeLabel({required this.label, required this.backgroundColor});

  final String label;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Text(
        label,
        style: GoogleFonts.sora(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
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
            SizedBox(height: 28.h),
            const Center(
              child: CircularProgressIndicator(color: AppColors.dashboardPink),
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

class _SocialFilterOption {
  const _SocialFilterOption({required this.labelKey});

  final String labelKey;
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

class _SelectionCheckbox extends StatelessWidget {
  const _SelectionCheckbox({required this.isSelected});

  final bool isSelected;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.dashboardPink : const Color(0xFF6A6C6B),
          width: 2.w,
        ),
        gradient: isSelected ? _gradient : null,
        color: isSelected ? null : Colors.transparent,
      ),
      child: isSelected
          ? Icon(Icons.check, size: 16.w, color: Colors.white)
          : null,
    );
  }
}

class _ArchivedSection extends StatelessWidget {
  const _ArchivedSection({
    required this.localizations,
    required this.isEditMode,
    required this.onDonePressed,
    required this.onEditPressed,
    required this.onEditTapDown,
  });

  final AppLocalizations localizations;
  final bool isEditMode;
  final VoidCallback onDonePressed;
  final VoidCallback onEditPressed;
  final Function(BuildContext, Offset) onEditTapDown;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizations.translate('socialFilterArchived') ?? 'Archived',
                style: AppTypography.h3.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              if (isEditMode)
                TextButton(
                  onPressed: onDonePressed,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Done',
                    style: AppTypography.h3.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                Builder(
                  builder: (buttonContext) => GestureDetector(
                    onTapDown: (details) {
                      onEditTapDown(buttonContext, details.globalPosition);
                    },
                    child: Text(
                      'Edit',
                      style: AppTypography.h3.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              'These chats stay archived when new messages are received. Tap to Change',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}

class _ArchivedActionBar extends StatelessWidget {
  const _ArchivedActionBar({
    required this.onUnarchive,
    required this.onReadAll,
    required this.onDelete,
    this.firstActionLabel = 'Unarchive',
    this.secondActionLabel = 'Read all',
    this.thirdActionLabel = 'Delete',
  });

  final VoidCallback onUnarchive;
  final VoidCallback onReadAll;
  final VoidCallback onDelete;
  final String firstActionLabel;
  final String secondActionLabel;
  final String thirdActionLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10.r,
            offset: Offset(0, -2.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ActionButton(label: firstActionLabel, onPressed: onUnarchive),
              _ActionButton(label: secondActionLabel, onPressed: onReadAll),
              _ActionButton(label: thirdActionLabel, onPressed: onDelete),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _EditOptionTile extends StatelessWidget {
  const _EditOptionTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10.w),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(
              width: 24.w,
              height: 24.w,

              child: Icon(icon, size: 16.w, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedChatsSection extends StatelessWidget {
  const _LockedChatsSection({
    required this.localizations,
    required this.isEditMode,
    required this.onDonePressed,
    required this.onEditPressed,
    required this.onEditTapDown,
  });

  final AppLocalizations localizations;
  final bool isEditMode;
  final VoidCallback onDonePressed;
  final VoidCallback onEditPressed;
  final Function(BuildContext, Offset) onEditTapDown;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizations.translate('socialFilterLocked') ?? 'Locked chats',
                style: AppTypography.h3.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              if (isEditMode)
                TextButton(
                  onPressed: onDonePressed,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Done',
                    style: AppTypography.h3.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                Builder(
                  builder: (buttonContext) => GestureDetector(
                    onTapDown: (details) {
                      onEditTapDown(buttonContext, details.globalPosition);
                    },
                    child: Text(
                      'Edit',
                      style: AppTypography.h3.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              'Lorem Ipsum is simply dummy text of the printing and typesetting industry.',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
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
