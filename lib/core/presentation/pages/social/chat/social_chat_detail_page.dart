import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_message.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';

import '../../../../localization/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../providers/theme_provider.dart';
import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import 'social_call_args.dart';
import 'social_contact_info_page.dart';

const _bubbleGradient = LinearGradient(
  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// Arguments passed to the social chat detail page.
class SocialChatDetailArgs {
  const SocialChatDetailArgs({
    required this.contactName,
    this.otherUserId,
    this.avatarAsset,
    this.isOnline = false,
    this.showSearchBar = false,
  });

  final String contactName;
  final int? otherUserId;
  final String? avatarAsset;
  final bool isOnline;
  final bool showSearchBar;
}

/// Chat conversation detail screen styled to match the social media design.
class SocialChatDetailPage extends StatefulWidget {
  const SocialChatDetailPage({
    super.key,
    required this.contactName,
    this.otherUserId,
    this.avatarAsset,
    this.isOnline = false,
    this.showSearchBar = false,
  });

  final String contactName;
  final int? otherUserId;
  final String? avatarAsset;
  final bool isOnline;
  final bool showSearchBar;

  @override
  State<SocialChatDetailPage> createState() => _SocialChatDetailPageState();
}

class _SocialChatDetailPageState extends State<SocialChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _showCallMenu = false;
  late bool _showSearchBar;
  bool _isMuted = false;
  int _lastRenderedMessageCount = 0;

  SocialCallPageArgs get _callArgs => SocialCallPageArgs(
    contactName: widget.contactName,
    avatarAsset: widget.avatarAsset,
  );

  void _openAudioCall(BuildContext context) {
    context.push(AppRoutes.socialAudioCall, extra: _callArgs);
  }

  void _openVideoCall(BuildContext context) {
    context.push(AppRoutes.socialVideoCall, extra: _callArgs);
  }

  @override
  void initState() {
    super.initState();
    _showSearchBar = widget.showSearchBar;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeChat();
    });
  }

  Future<void> _initializeChat() async {
    final otherUserId = widget.otherUserId;
    if (otherUserId == null) return;
    final provider = context.read<ChatProvider>();
    if (!provider.isConnected && !provider.isConnecting) {
      await provider.connect();
    }
    await provider.loadChatHistory(otherUserId: otherUserId);
    provider.checkUserOnlineStatus(otherUserId);
  }

  Future<void> _sendCurrentMessage(ChatProvider provider) async {
    final otherUserId = widget.otherUserId;
    final text = _messageController.text.trim();
    if (otherUserId == null || text.isEmpty) return;

    await provider.sendMessage(receiverId: otherUserId, message: text);
    _messageController.clear();
    _scrollToBottom();
  }

  Future<void> _pickAndSendImage(ChatProvider provider) async {
    final otherUserId = widget.otherUserId;
    if (otherUserId == null) return;

    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await File(picked.path).readAsBytes();
    final encoded = base64Encode(bytes);
    final lowerPath = picked.path.toLowerCase();
    final mimeType = lowerPath.endsWith('.png') ? 'image/png' : 'image/jpeg';
    final payload = 'data:$mimeType;base64,$encoded';

    await provider.sendMessage(receiverId: otherUserId, fileImage: payload);
    _scrollToBottom();
  }

  String? _normalizeImagePayload(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('data:image')) {
      return trimmed;
    }
    return 'data:image/jpeg;base64,$trimmed';
  }

  List<_ChatMessageItem> _mapMessages(List<ChatMessage> messages) {
    final otherUserId = widget.otherUserId;
    return messages
        .where((m) {
          final hasText = (m.textMessage ?? '').trim().isNotEmpty;
          final hasImage = (m.fileImage ?? '').trim().isNotEmpty;
          return hasText || hasImage;
        })
        .map((message) {
          final isOwn =
              otherUserId != null && message.receiverId == otherUserId;
          return _ChatMessageItem._(
            text: (message.textMessage ?? '').trim(),
            imagePayload: _normalizeImagePayload(message.fileImage),
            timeLabel: DateFormat('h:mm a').format(message.createdAt.toLocal()),
            isOwn: isOwn,
            showStatus: isOwn,
          );
        })
        .toList(growable: false);
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent + 120.h,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final backgroundColor = isLightMode
        ? Colors.white
        : const Color(0xFF111111);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Background with pattern overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(color: backgroundColor),
              ),
            ),
            Positioned.fill(
              // child: ColorFiltered(
              // colorFilter: ColorFilter.mode(
              //   isLightMode ? Colors.black : Colors.white,
              //   isLightMode ? BlendMode.multiply : BlendMode.softLight,
              // ),
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      isLightMode
                          ? 'assets/images/support/chat_background_pattern.png'
                          : 'assets/images/social/social_audio_call_background.png',
                    ),
                    fit: BoxFit.cover,
                    repeat: ImageRepeat.repeat,
                  ),
                ),
              ),
            ),

            Column(
              children: [
                // Header section
                if (!_showSearchBar) _buildHeader(context, localizations),
                // Search bar (shown when showSearchBar is true)
                if (_showSearchBar) _buildSearchHeader(context, localizations),
                // Divider
                if (!_showSearchBar)
                  Container(
                    height: 1.h,
                    margin: EdgeInsets.symmetric(horizontal: 18.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardPink.withOpacity(0),
                        ],
                      ),
                    ),
                  ),
                if (!_showSearchBar) SizedBox(height: 12.h),
                // Chat messages area
                Expanded(
                  child: Consumer<ChatProvider>(
                    builder: (context, provider, _) {
                      final otherUserId = widget.otherUserId;
                      if (otherUserId == null) {
                        return const Center(
                          child: Text(
                            'Missing chat user ID',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }
                      final messages = _mapMessages(
                        provider.getMessagesForUser(otherUserId),
                      );
                      if (messages.length != _lastRenderedMessageCount) {
                        _lastRenderedMessageCount = messages.length;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _scrollToBottom();
                        });
                      }
                      return ListView.separated(
                        controller: _scrollController,
                        padding: EdgeInsets.symmetric(
                          horizontal: 27.w,
                          vertical: 8.h,
                        ),
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          return _MessageBubble(
                            item: messages[index],
                            localizations: localizations,
                            isLightMode: isLightMode,
                          );
                        },
                        separatorBuilder: (_, __) => SizedBox(height: 8.h),
                        itemCount: messages.length,
                      );
                    },
                  ),
                ),
                _buildBottomInputBar(context, localizations),
              ],
            ),
            // Call menu overlay
            if (_showCallMenu)
              GestureDetector(
                onTap: () => setState(() => _showCallMenu = false),
                child: Container(
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 70.h,
                        right: 18.w,
                        child: GestureDetector(
                          onTap: () {},
                          child: _CallMenu(
                            onDismiss: () =>
                                setState(() => _showCallMenu = false),
                            onAudioCall: () {
                              setState(() => _showCallMenu = false);
                              _openAudioCall(context);
                            },
                            onVideoCall: () {
                              setState(() => _showCallMenu = false);
                              _openVideoCall(context);
                            },
                            onScheduleCall: (isVideoCall) {
                              setState(() => _showCallMenu = false);
                              _showScheduleCallBottomSheet(
                                context,
                                isVideoCall: isVideoCall,
                              );
                            },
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
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;

    return Container(
      padding: EdgeInsets.only(
        left: 18.w,
        right: 18.w,
        top: 10.h,
        bottom: 12.h,
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: isLightMode ? Colors.white : const Color(0xFF2A2A2A),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: isLightMode ? Colors.black : Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Profile picture
          GestureDetector(
            onTap: () {
              context.push(
                AppRoutes.socialContactInfo,
                extra: SocialContactInfoArgs(
                  contactName: widget.contactName,
                  avatarAsset: widget.avatarAsset,
                ),
              );
            },
            child: Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
              ),
              child: ClipOval(
                child: Image.asset(
                  widget.avatarAsset ??
                      'assets/images/profile/profile_abhishek_raj.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.yellow.withOpacity(0.3),
                      child: Icon(
                        Icons.headset_mic,
                        size: 30.w,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Name and status
          Expanded(
            child: GestureDetector(
              onTap: () {
                context.push(
                  AppRoutes.socialContactInfo,
                  extra: SocialContactInfoArgs(
                    contactName: widget.contactName,
                    avatarAsset: widget.avatarAsset,
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.contactName,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: isLightMode ? Colors.black : Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Text(
                        widget.isOnline
                            ? (l10n.translate('socialChatOnline') ?? 'ONLINE')
                            : (l10n.translate('socialChatOffline') ??
                                  'OFFLINE'),
                        style: GoogleFonts.inter(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: isLightMode ? Colors.black : Colors.white,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: widget.isOnline ? Colors.green : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Nike toggle button with image
          GestureDetector(
            onTap: () {
              final themeProvider = Provider.of<ThemeProvider>(
                context,
                listen: false,
              );
              themeProvider.toggleTheme();
            },
            child: Container(
              width: 40.w,
              height: 20.h,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.dashboardPink, width: 1.w),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Container(
                width: 16.w,
                height: 16.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.asset(
                    isLightMode
                        ? 'assets/images/support/nike_logo_light.png'
                        : 'assets/images/support/nike_logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.white,
                        child: Icon(
                          Icons.check,
                          size: 12.w,
                          color: AppColors.dashboardPink,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          // Call button with dropdown (gradient border button)
          GestureDetector(
            onTap: () => setState(() => _showCallMenu = !_showCallMenu),
            child: Container(
              width: 64.5.w,
              height: 40.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Container(
                margin: EdgeInsets.all(1.w),
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                decoration: BoxDecoration(
                  color: isLightMode ? Color(0xffF5F5F5) : Color(0xFF414244),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardOrange,
                        ],
                      ).createShader(bounds),
                      child: Icon(Icons.phone, color: Colors.white, size: 20.w),
                    ),
                    SizedBox(width: 3.w),
                    Transform.rotate(
                      angle: -1.5708, // -90 degrees (rotated arrow)
                      child: Image.asset(
                        'assets/icons/support/weui_arrow_filled.png',
                        width: 20.w,
                        height: 20.w,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.arrow_back_ios_new,
                            color: isLightMode ? Colors.black : Colors.white,
                            size: 20.w,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNikeHeader(
    BuildContext context,
    AppLocalizations l10n,
    bool isLightMode,
  ) {
    return Container(
      padding: EdgeInsets.only(left: 18.w, right: 18.w, top: 0.h, bottom: 12.h),
      child: Column(
        children: [
          SizedBox(height: 63.h),
          Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20.w,
                  ),
                ),
              ),
              SizedBox(width: 20.w),
              // Center: Avatar and name
              Column(
                children: [
                  Container(
                    width: 60.w,
                    height: 60.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/support/nike_logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.white,
                            child: Icon(
                              Icons.check,
                              size: 30.w,
                              color: AppColors.dashboardPink,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    widget.contactName,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ONLINE',
                        style: GoogleFonts.inter(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Spacer(),
              // Right: Mute toggle
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isMuted = !_isMuted;
                  });
                },
                child: Container(
                  width: 40.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(
                      color: AppColors.dashboardPink,
                      width: 1.w,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  padding: EdgeInsets.all(2.w),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    alignment: _isMuted
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: Image.asset(
                          'assets/images/support/nike_logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.white,
                              child: Icon(
                                Icons.check,
                                size: 12.w,
                                color: AppColors.dashboardPink,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              // Call button
              GestureDetector(
                onTap: () => setState(() => _showCallMenu = !_showCallMenu),
                child: Container(
                  width: 64.5.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Container(
                    margin: EdgeInsets.all(1.w),
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF414244),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ).createShader(bounds),
                          child: Icon(
                            Icons.phone,
                            color: Colors.white,
                            size: 20.w,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Transform.rotate(
                          angle: -1.5708,
                          child: Image.asset(
                            'assets/icons/support/weui_arrow_filled.png',
                            width: 20.w,
                            height: 20.w,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                                size: 20.w,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInputBar(BuildContext context, AppLocalizations l10n) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final provider = context.read<ChatProvider>();
    return Container(
      height: 81.h,
      padding: EdgeInsets.only(
        left: 19.5.w,
        right: 19.5.w,
        top: 14.5.h,
        bottom: 4.h,
      ),
      decoration: BoxDecoration(
        color: isLightMode ? Colors.white : const Color(0xFF0E0E0E),
        boxShadow: [
          BoxShadow(
            color: isLightMode
                ? const Color(0xFF696969).withOpacity(0.32)
                : const Color(0xFF696969).withOpacity(0.32),
            blurRadius: 15.r,
            offset: Offset(0, 4.h),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Stack(
        children: [
          Row(
            children: [
              // Plus button
              _BottomActionButton(
                icon: Icons.add,
                onTap: () async => _pickAndSendImage(provider),
                isLightMode: isLightMode,
              ),
              SizedBox(width: 10.7.w),
              // Text input field
              Expanded(
                child: Container(
                  height: 52.h,
                  padding: EdgeInsets.only(left: 19.w, right: 5.w),
                  decoration: BoxDecoration(
                    color: isLightMode
                        ? const Color(0xFF000000).withOpacity(0.23)
                        : const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            color: isLightMode ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                l10n.translate('socialChatTypePlaceholder') ??
                                'Type here..',
                            hintStyle: GoogleFonts.inter(
                              fontSize: 16.sp,
                              color: isLightMode
                                  ? Colors.black.withOpacity(0.5)
                                  : const Color(0xFF696969),
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                            ),
                            border: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(
                              top: 13.h,
                              bottom: 13.h,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      // Send button inside input
                      GestureDetector(
                        onTap: () async {
                          await _sendCurrentMessage(provider);
                        },
                        child: Container(
                          width: 41.w,
                          height: 41.w,
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.dashboardPink,
                                AppColors.dashboardOrange,
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 24.w,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.7.w),
              // Camera button
              _BottomActionButton(
                icon: Icons.camera_alt_outlined,
                onTap: () {
                  context.push(AppRoutes.camera);
                },
                isLightMode: isLightMode,
              ),
              SizedBox(width: 10.7.w),
              // Microphone button
              _BottomActionButton(
                icon: Icons.mic_outlined,
                // Voice recording is intentionally disabled for this flow.
                onTap: () {},
                isLightMode: isLightMode,
              ),
            ],
          ),
          // Bottom navigation indicator line
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 124.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: isLightMode
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNikeActionButtons(BuildContext context, AppLocalizations l10n) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(26.5.w, 24.h, 26.5.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Accept button
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                width: double.infinity,
                height: 48.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardOrange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: Text(
                    'Accept',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            // Reject button
            GestureDetector(
              onTap: () {
                context.pop();
              },
              child: Container(
                width: double.infinity,
                height: 48.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: Text(
                    'Reject',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.56),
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

  void _showScheduleCallBottomSheet(
    BuildContext context, {
    required bool isVideoCall,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _ScheduleCallBottomSheet(isVideoCall: isVideoCall),
    );
  }

  Widget _buildSearchHeader(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        // Search bar and Cancel button row
        Row(
          children: [
            // Spacer to balance Cancel button
            SizedBox(width: 18.w),
            // Spacer to center search bar
            Expanded(
              child: Container(
                height: 52.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF696969),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 19.w,
                      vertical: 13.h,
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 19.w),
                      child: Icon(
                        Icons.search,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showSearchBar = false;
                  _searchController.clear();
                });
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}

class _CallMenu extends StatelessWidget {
  const _CallMenu({
    required this.onDismiss,
    required this.onAudioCall,
    required this.onVideoCall,
    required this.onScheduleCall,
  });

  final VoidCallback onDismiss;
  final VoidCallback onAudioCall;
  final VoidCallback onVideoCall;
  final void Function(bool isVideoCall) onScheduleCall;

  @override
  Widget build(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return Container(
      width: 180.5.w,
      decoration: BoxDecoration(
        color: isLightMode ? Colors.white : Colors.black,
        border: Border.all(color: AppColors.dashboardPink, width: 0.7.w),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(11.r),
          topRight: Radius.circular(11.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CallMenuItem(
            label: 'Voice call',
            icon: Icons.phone_outlined,
            onTap: () {
              onDismiss();
              onAudioCall();
            },
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dashboardPink.withOpacity(0),
                  AppColors.dashboardPink,
                  AppColors.dashboardPink.withOpacity(0),
                ],
              ),
            ),
          ),
          _CallMenuItem(
            label: 'Video call',
            icon: Icons.videocam_outlined,
            onTap: () {
              onDismiss();
              onVideoCall();
            },
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dashboardPink.withOpacity(0),
                  AppColors.dashboardPink,
                  AppColors.dashboardPink.withOpacity(0),
                ],
              ),
            ),
          ),
          _CallMenuItem(
            label: 'Schedule audio call',
            icon: Icons.schedule_outlined,
            onTap: () {
              onDismiss();
              onScheduleCall(false);
            },
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dashboardPink.withOpacity(0),
                  AppColors.dashboardPink,
                  AppColors.dashboardPink.withOpacity(0),
                ],
              ),
            ),
          ),
          _CallMenuItem(
            label: 'Schedule video call',
            icon: Icons.video_library_outlined,
            onTap: () {
              onDismiss();
              onScheduleCall(true);
            },
          ),
        ],
      ),
    );
  }
}

class _CallMenuItem extends StatelessWidget {
  const _CallMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.5.w, vertical: 9.7.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: isLightMode ? Colors.black : Colors.white,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              icon,
              color: isLightMode ? Colors.black : Colors.white,
              size: 16.w,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  const _BottomActionButton({
    required this.icon,
    required this.onTap,
    required this.isLightMode,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42.w,
        height: 41.h,
        decoration: BoxDecoration(
          color: isLightMode
              ? const Color(0xFF000000).withOpacity(0.23)
              : Colors.white.withOpacity(0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(
          icon,
          color: isLightMode ? Colors.black : Colors.white,
          size: 24.w,
        ),
      ),
    );
  }
}

class _ScheduleCallBottomSheet extends StatefulWidget {
  const _ScheduleCallBottomSheet({required this.isVideoCall});

  final bool isVideoCall;

  @override
  State<_ScheduleCallBottomSheet> createState() =>
      _ScheduleCallBottomSheetState();
}

class _ScheduleCallBottomSheetState extends State<_ScheduleCallBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  String _selectedReminder = '30 minutes before';
  bool _showReminderDropdown = false;

  final List<String> _reminderOptions = [
    '30 minutes before',
    '1 hour before',
    '2 hours before',
    '1 day before',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.dashboardPink,
              onPrimary: Colors.white,
              surface: Color(0xFF2A2A2A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.dashboardPink,
              onPrimary: Colors.white,
              surface: Color(0xFF2A2A2A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _timeController.text = picked.format(context);
      });
    }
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
      padding: EdgeInsets.only(
        left: 21.5.w,
        right: 21.5.w,
        top: 23.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Title input
          _buildInputField(
            controller: _titleController,
            hintText: 'Add title',
            onTap: null,
          ),
          SizedBox(height: 13.h),
          // Date input
          _buildInputField(
            controller: _dateController,
            hintText: 'Add date',
            suffixIcon: Icon(
              Icons.calendar_today_outlined,
              color: Colors.white.withOpacity(0.5),
              size: 25.w,
            ),
            onTap: () => _selectDate(context),
          ),
          SizedBox(height: 13.h),
          // Time input
          _buildInputField(
            controller: _timeController,
            hintText: 'Start time',
            suffixIcon: Icon(
              Icons.access_time_outlined,
              color: Colors.white.withOpacity(0.5),
              size: 25.w,
            ),
            onTap: () => _selectTime(context),
          ),
          SizedBox(height: 13.h),
          // Add guests button
          GestureDetector(
            onTap: () {
              _showAddGuestsBottomSheet(context);
            },
            child: Container(
              height: 60.h,
              width: 350.w,
              padding: EdgeInsets.symmetric(horizontal: 18.5.w),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add guests',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.person_add_outlined,
                    color: Colors.white.withOpacity(0.5),
                    size: 25.w,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 13.h),
          // Reminder field
          GestureDetector(
            onTap: () {
              setState(() {
                _showReminderDropdown = !_showReminderDropdown;
              });
            },
            child: Container(
              height: 60.h,
              width: 350.w,
              padding: EdgeInsets.symmetric(horizontal: 18.5.w),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                    size: 25.w,
                  ),
                  SizedBox(width: 8.5.w),
                  Expanded(
                    child: Text(
                      _selectedReminder,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white.withOpacity(0.5),
                    size: 24.w,
                  ),
                ],
              ),
            ),
          ),
          if (_showReminderDropdown) ...[
            SizedBox(height: 8.h),
            Container(
              width: 350.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _reminderOptions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedReminder = option;
                            _showReminderDropdown = false;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18.5.w,
                            vertical: 12.h,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (index < _reminderOptions.length - 1)
                        Container(
                          height: 1.h,
                          margin: EdgeInsets.symmetric(horizontal: 8.5.w),
                          color: AppColors.dashboardPink.withOpacity(0.3),
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
          SizedBox(height: 20.h),
          // Save button
          GestureDetector(
            onTap: () {
              // Handle save
              Navigator.of(context).pop();
            },
            child: Container(
              width: 172.w,
              height: 51.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: Text(
                  'Save',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    Widget? suffixIcon,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60.h,
        width: 350.w,
        padding: EdgeInsets.symmetric(horizontal: 18.5.w),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                readOnly: onTap != null,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (suffixIcon != null) ...[SizedBox(width: 8.w), suffixIcon],
          ],
        ),
      ),
    );
  }

  void _showAddGuestsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _AddGuestsBottomSheet(),
    );
  }
}

class _AddGuestsBottomSheet extends StatefulWidget {
  const _AddGuestsBottomSheet();

  @override
  State<_AddGuestsBottomSheet> createState() => _AddGuestsBottomSheetState();
}

class _AddGuestsBottomSheetState extends State<_AddGuestsBottomSheet> {
  final Set<int> _selectedGuests = {};

  final List<_GuestItem> _guests = [
    _GuestItem(
      id: 1,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: '11:45 AM',
      profileImage: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _GuestItem(
      id: 2,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: 'Yesterday',
      profileImage: 'assets/images/profile/profile_steak_house.png',
    ),
    _GuestItem(
      id: 3,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: 'Yesterday',
      profileImage: 'assets/images/profile/profile_customer_care.png',
    ),
    _GuestItem(
      id: 4,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: 'Yesterday',
      profileImage: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    _GuestItem(
      id: 5,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: 'Yesterday',
      profileImage: 'assets/images/profile/profile_steak_house.png',
    ),
    _GuestItem(
      id: 6,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: 'Yesterday',
      profileImage: 'assets/images/profile/profile_customer_care.png',
    ),
    _GuestItem(
      id: 7,
      name: 'John Smith',
      lastMessage: "Heyy Man, It's been a while",
      timestamp: 'Yesterday',
      profileImage: 'assets/images/profile/profile_abhishek_raj.png',
    ),
  ];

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
      padding: EdgeInsets.only(
        top: 24.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 602.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              itemCount: _guests.length,
              separatorBuilder: (context, index) => Container(
                height: 1.h,
                margin: EdgeInsets.only(left: 60.w, top: 14.h, bottom: 14.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardPink.withOpacity(0),
                    ],
                  ),
                ),
              ),
              itemBuilder: (context, index) {
                final guest = _guests[index];
                final isSelected = _selectedGuests.contains(guest.id);
                return _GuestListItem(
                  guest: guest,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedGuests.remove(guest.id);
                      } else {
                        _selectedGuests.add(guest.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestItem {
  const _GuestItem({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.timestamp,
    required this.profileImage,
  });

  final int id;
  final String name;
  final String lastMessage;
  final String timestamp;
  final String profileImage;
}

class _GuestListItem extends StatelessWidget {
  const _GuestListItem({
    required this.guest,
    required this.isSelected,
    required this.onTap,
  });

  final _GuestItem guest;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(bottom: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile picture
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
              ),
              child: ClipOval(
                child: Image.asset(
                  guest.profileImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.withOpacity(0.3),
                      child: Icon(
                        Icons.person,
                        size: 30.w,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(width: 12.w),
            // Name and message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guest.name,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    guest.lastMessage,
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF6A6C6B),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            // Timestamp and checkbox
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  guest.timestamp,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF6A6C6B),
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  width: 18.w,
                  height: 18.w,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.dashboardPink,
                      width: 1.w,
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                    color: isSelected
                        ? AppColors.dashboardPink
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? Icon(Icons.check, size: 12.w, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.item,
    required this.localizations,
    required this.isLightMode,
  });

  final _ChatMessageItem item;
  final AppLocalizations localizations;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    final alignment = item.isOwn ? Alignment.centerRight : Alignment.centerLeft;
    final hasImage = item.imagePayload != null && item.imagePayload!.isNotEmpty;
    final hasText = item.text.trim().isNotEmpty;
    // Received messages always have light gradient background in both modes
    final bubbleColor = item.isOwn
        ? null
        : const LinearGradient(
            colors: [Color(0xFFF3F3F3), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    return Align(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: item.isOwn
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: 255.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: item.isOwn ? _bubbleGradient : bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(item.isOwn ? 18.r : 8.r),
                topRight: Radius.circular(18.r),
                bottomLeft: Radius.circular(14.r),
                bottomRight: Radius.circular(item.isOwn ? 8.r : 18.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasImage)
                  _ChatImageWidget(
                    imagePayload: item.imagePayload!,
                    isOwn: item.isOwn,
                  ),
                if (hasImage && hasText) SizedBox(height: 8.h),
                if (hasText)
                  Text(
                    item.text,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                      color: item.isOwn ? Colors.white : Colors.black,
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: item.isOwn
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              Text(
                item.timeLabel,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 8.sp,
                  color: item.isOwn
                      ? Colors.white.withOpacity(0.7)
                      : const Color(0xFF757575),
                ),
              ),
              if (item.showStatus) ...[
                SizedBox(width: 6.w),
                Icon(
                  Icons.done_all,
                  size: 14.w,
                  color: Colors.white.withOpacity(0.8),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DeletedMessageRow extends StatelessWidget {
  const _DeletedMessageRow({
    required this.timeLabel,
    required this.localizations,
    required this.isLightMode,
  });

  final String timeLabel;
  final AppLocalizations localizations;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    final message =
        localizations.translate('socialChatDeletedMessage') ??
        'You deleted this message';
    return Align(
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.unarchive_outlined,
            size: 16.w,
            color: isLightMode
                ? Colors.black.withOpacity(0.8)
                : Colors.white.withOpacity(0.8),
          ),
          SizedBox(width: 6.w),
          Text(
            message,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontStyle: FontStyle.italic,
              color: isLightMode
                  ? Colors.black.withOpacity(0.9)
                  : Colors.white.withOpacity(0.9),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            timeLabel,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10.sp,
              color: isLightMode
                  ? Colors.black.withOpacity(0.6)
                  : Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceMessageBubble extends StatelessWidget {
  const _VoiceMessageBubble({
    required this.item,
    required this.localizations,
    required this.isLightMode,
  });

  final _ChatVoiceItem item;
  final AppLocalizations localizations;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(
          assetPath: 'assets/images/profile/profile_abhishek_raj.png',
          size: 42.w,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              // Voice messages always have light gradient background in both modes
              gradient: const LinearGradient(
                colors: [Color(0xFFF5F5F5), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _VoiceButton(),
                    SizedBox(width: 12.w),
                    Expanded(child: _Waveform()),
                    SizedBox(width: 12.w),
                    Text(
                      item.duration,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        color: const Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  item.timeLabel,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10.sp,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({
    required this.item,
    required this.localizations,
    required this.isLightMode,
  });

  final _ChatAttachmentItem item;
  final AppLocalizations localizations;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    final youLabel = localizations.translate('socialChatYouLabel') ?? 'You';
    final statusLabel =
        localizations.translate('socialChatStatusLabel') ?? 'Status';
    final mediaLabelKey = item.isVideo
        ? 'socialChatAttachmentVideo'
        : 'socialChatAttachmentPhoto';
    final mediaLabel =
        localizations.translate(mediaLabelKey) ??
        (item.isVideo ? 'Video' : 'Photo');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4.w,
          height: 80.h,
          decoration: const BoxDecoration(
            gradient: _bubbleGradient,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              // Attachment cards always have light purple background in both modes
              color: const Color(0xFFF4F3FF),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(16.r),
                bottomRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$youLabel · $statusLabel',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2E2A89),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            item.isVideo
                                ? Icons.videocam_outlined
                                : Icons.photo_outlined,
                            size: 16.w,
                            color: const Color(0xFF757575),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            mediaLabel,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 11.sp,
                              color: const Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        item.timeLabel,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.asset(
                    item.imageAsset,
                    width: 72.w,
                    height: 68.h,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble({required this.isLightMode});

  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 70.w,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isLightMode
              ? const Color(0xFFE5E5E5)
              : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _TypingDot(delay: 0, isLightMode: isLightMode),
            _TypingDot(delay: 150, isLightMode: isLightMode),
            _TypingDot(delay: 300, isLightMode: isLightMode),
          ],
        ),
      ),
    );
  }
}

class _TypingDot extends StatelessWidget {
  const _TypingDot({required this.delay, required this.isLightMode});

  final int delay;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8.w,
      height: 8.w,
      decoration: BoxDecoration(
        color: isLightMode ? Colors.black.withOpacity(0.7) : Colors.white70,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _EmojiMessage extends StatelessWidget {
  const _EmojiMessage({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(emoji, style: TextStyle(fontSize: 42.sp)),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.label, required this.isLightMode});

  final String label;
  final bool isLightMode;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          // Date chips always have white background in both modes
          color: Colors.white,
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 10.sp,
            // Date chips always have blue text in both modes
            color: const Color(0xFF2E2A89),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.assetPath, required this.size});

  final String? assetPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final avatar = assetPath;
    if (avatar != null && avatar.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(100.r),
        child: Image.asset(
          avatar,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _bubbleGradient,
      ),
      alignment: Alignment.center,
      child: Icon(Icons.person, color: Colors.white, size: size * 0.5),
    );
  }
}

class _VoiceButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        gradient: _bubbleGradient,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(Icons.play_arrow, color: Colors.white, size: 20.w),
    );
  }
}

class _Waveform extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(24, (index) {
          final heightFactor = (index % 4) + 1;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: Container(
              width: 3.w,
              height: (heightFactor * 6).h,
              decoration: BoxDecoration(
                color: const Color(0xFFD0D0D0),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ChatImageWidget extends StatelessWidget {
  const _ChatImageWidget({required this.imagePayload, required this.isOwn});

  final String imagePayload;
  final bool isOwn;

  @override
  Widget build(BuildContext context) {
    final image = imagePayload.trim();
    final borderRadius = BorderRadius.circular(12.r);

    if (image.startsWith('http://') || image.startsWith('https://')) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          image,
          width: 180.w,
          height: 180.w,
          fit: BoxFit.cover,
        ),
      );
    }

    final base64Part = image.startsWith('data:image')
        ? image.substring(image.indexOf(',') + 1)
        : image;

    try {
      final bytes = base64Decode(base64Part);
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.memory(
          bytes,
          width: 180.w,
          height: 180.w,
          fit: BoxFit.cover,
        ),
      );
    } catch (_) {
      return Container(
        width: 180.w,
        height: 120.w,
        decoration: BoxDecoration(
          color: isOwn ? Colors.white.withOpacity(0.2) : Colors.black12,
          borderRadius: borderRadius,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.broken_image_outlined,
          color: isOwn ? Colors.white : Colors.black54,
          size: 28.w,
        ),
      );
    }
  }
}

class _ChatItem {
  const _ChatItem();
}

class _ChatMessageItem extends _ChatItem {
  const _ChatMessageItem._({
    required this.text,
    this.imagePayload,
    required this.timeLabel,
    required this.isOwn,
    this.showStatus = false,
  });

  const _ChatMessageItem.sent({
    required String text,
    required String timeLabel,
    bool showStatus = false,
  }) : this._(
         text: text,
         timeLabel: timeLabel,
         isOwn: true,
         showStatus: showStatus,
       );

  const _ChatMessageItem.received({
    required String text,
    required String timeLabel,
  }) : this._(text: text, timeLabel: timeLabel, isOwn: false);

  final String text;
  final String? imagePayload;
  final String timeLabel;
  final bool isOwn;
  final bool showStatus;
}

class _ChatDeletedItem extends _ChatItem {
  const _ChatDeletedItem({required this.timeLabel});

  final String timeLabel;
}

class _ChatDateDivider extends _ChatItem {
  const _ChatDateDivider({required this.label});

  final String label;
}

class _ChatVoiceItem extends _ChatItem {
  const _ChatVoiceItem({required this.duration, required this.timeLabel});

  final String duration;
  final String timeLabel;
}

class _ChatAttachmentItem extends _ChatItem {
  const _ChatAttachmentItem({
    required this.timeLabel,
    required this.imageAsset,
    required this.isVideo,
  });

  final String timeLabel;
  final String imageAsset;
  final bool isVideo;
}

class _ChatEmojiItem extends _ChatItem {
  const _ChatEmojiItem({required this.emoji});

  final String emoji;
}

class _ChatTypingIndicatorItem extends _ChatItem {
  const _ChatTypingIndicatorItem();
}
