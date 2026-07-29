import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class ChatSupportPage extends StatefulWidget {
  const ChatSupportPage({super.key});

  @override
  State<ChatSupportPage> createState() => _ChatSupportPageState();
}

class _ChatSupportPageState extends State<ChatSupportPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  final List<_ChatMessage> _messages = [];
  bool _showCallMenu = false;
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;

  DatabaseReference? _messagesRef;
  StreamSubscription<DatabaseEvent>? _messagesSub;
  String _chatPath = '';
  String _chatUserId = '';

  @override
  void initState() {
    super.initState();
    _setupChat();
  }

  Future<void> _setupChat() async {
    try {
      final resolvedUserId = await _resolveChatUserId();
      if (!mounted) return;
      _chatUserId = resolvedUserId;
      _chatPath = 'support_chats/$_chatUserId/messages';
      _messagesRef = FirebaseDatabase.instance.ref(_chatPath);
      await _messagesSub?.cancel();

      _messagesSub = _messagesRef!.onChildAdded.listen(
        (event) {
          if (!mounted) return;
          final value = event.snapshot.value;
          if (value is! Map) return;
          final message = _ChatMessage.fromRealtime(
            Map<String, dynamic>.from(value),
          );
          setState(() => _messages.add(message));
          _scrollToBottom();
        },
        onError: (Object _) {
          if (mounted) {
            setState(() => _error = 'Unable to receive support messages.');
          }
        },
      );

      setState(() {
        _isLoading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Unable to connect to support chat.';
      });
    }
  }

  Future<String> _resolveChatUserId() async {
    final userId = await TokenStorage.getUserId();
    if (userId != null && userId.trim().isNotEmpty) {
      return userId.trim();
    }
    final mongoId = await TokenStorage.getMongoUserId();
    if (mongoId != null && mongoId.trim().isNotEmpty) {
      return mongoId.trim();
    }
    return 'guest_device';
  }

  Future<void> _sendTextMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _messagesRef == null || _isSending) return;
    _messageController.clear();
    setState(() => _isSending = true);
    try {
      await _messagesRef!.push().set({
        'senderType': 'user',
        'text': text,
        'imageBase64': '',
        'createdAt': ServerValue.timestamp,
      });
    } catch (_) {
      if (!mounted) return;
      _messageController.text = text;
      _messageController.selection = TextSelection.collapsed(
        offset: text.length,
      );
      _showError('Message not sent. Try again.');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _pickAndSendImage(ImageSource source) async {
    if (_messagesRef == null || _isSending) return;
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked == null || !mounted) return;
      setState(() => _isSending = true);
      final bytes = await File(picked.path).readAsBytes();
      await _messagesRef!.push().set({
        'senderType': 'user',
        'text': '',
        'imageBase64': base64Encode(bytes),
        'createdAt': ServerValue.timestamp,
      });
    } catch (_) {
      _showError('Image not sent. Try again.');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF222222),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120.h,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLightMode = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      backgroundColor: isLightMode ? Colors.white : const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Background with pattern overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: isLightMode ? Colors.white : const Color(0xFF111111),
                ),
              ),
            ),
            Positioned.fill(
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
                _buildHeader(context, l10n),
                // Divider
                Container(
                  height: 1.h,
                  margin: EdgeInsets.symmetric(horizontal: 18.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardPink.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                // Chat messages area
                Expanded(
                  child: _isLoading
                      ? const Center(child: ThemedLoader())
                      : _error != null && _messages.isEmpty
                      ? _SupportChatError(
                          message: _error!,
                          onRetry: () {
                            setState(() {
                              _isLoading = true;
                              _error = null;
                            });
                            _setupChat();
                          },
                        )
                      : ListView.separated(
                          controller: _scrollController,
                          padding: EdgeInsets.symmetric(
                            horizontal: 27.w,
                            vertical: 8.h,
                          ),
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            return _ChatBubble(message: message);
                          },
                          separatorBuilder: (_, __) => SizedBox(height: 8.h),
                          itemCount: _messages.length,
                        ),
                ),
                // Bottom input bar
                _buildBottomInputBar(context, l10n),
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
                        right: 18
                            .w, // Align with right edge of screen (same as header padding)
                        child: GestureDetector(
                          onTap: () {}, // Prevent closing when clicking menu
                          child: _CallMenu(
                            onDismiss: () =>
                                setState(() => _showCallMenu = false),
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
          SizedBox(width: 12.w),
          // Profile picture
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/profile/profile_customer_care.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.yellow.withValues(alpha: 0.3),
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
          SizedBox(width: 12.w),
          // Name and status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chatSupportCustomerCare,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Text(
                      l10n.socialChatOnline,
                      style: GoogleFonts.inter(
                        fontSize: 10.sp,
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
          ),
          // Nike toggle button with image
          Container(
            width: 40.w,
            height: 20.h,
            decoration: BoxDecoration(
              color: Colors.black,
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
    );
  }

  Widget _buildBottomInputBar(BuildContext context, AppLocalizations l10n) {
    return Container(
      height: 81.h,
      padding: EdgeInsets.only(
        left: 19.5.w,
        right: 19.5.w,
        top: 14.5.h,
        bottom: 4.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E0E),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF696969).withValues(alpha: 0.32),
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
                onTap: () => _pickAndSendImage(ImageSource.gallery),
              ),
              SizedBox(width: 10.7.w),
              // Text input field
              Expanded(
                child: Container(
                  height: 52.h,
                  padding: EdgeInsets.only(left: 19.w, right: 5.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          enabled: !_isSending,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendTextMessage(),
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type here..',
                            hintStyle: GoogleFonts.inter(
                              fontSize: 16.sp,
                              color: const Color(0xFF696969),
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
                        onTap: _isSending ? null : _sendTextMessage,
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
                          child: _isSending
                              ? const ThemedLoader.small(color: Colors.white)
                              : Icon(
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
                onTap: () => _pickAndSendImage(ImageSource.camera),
              ),
              SizedBox(width: 10.7.w),
              // Microphone button
              _BottomActionButton(
                icon: Icons.mic_outlined,
                onTap: () {
                  // Recording intentionally disabled for support chat.
                },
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
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
          ),
        ],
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
}

class _SupportChatError extends StatelessWidget {
  const _SupportChatError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.support_agent_rounded,
              color: Colors.white54,
              size: 44,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.white70),
            ),
            SizedBox(height: 10.h),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _CallMenu extends StatelessWidget {
  const _CallMenu({required this.onDismiss, required this.onScheduleCall});

  final VoidCallback onDismiss;
  final void Function(bool isVideoCall) onScheduleCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180.5.w,
      decoration: BoxDecoration(
        color: Colors.black,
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
              // Handle voice call
            },
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dashboardPink.withValues(alpha: 0),
                  AppColors.dashboardPink,
                  AppColors.dashboardPink.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          _CallMenuItem(
            label: 'Video call',
            icon: Icons.videocam_outlined,
            onTap: () {
              onDismiss();
              // Handle video call
            },
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dashboardPink.withValues(alpha: 0),
                  AppColors.dashboardPink,
                  AppColors.dashboardPink.withValues(alpha: 0),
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
                  AppColors.dashboardPink.withValues(alpha: 0),
                  AppColors.dashboardPink,
                  AppColors.dashboardPink.withValues(alpha: 0),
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
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Icon(icon, color: Colors.white, size: 16.w),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Row(
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Message bubble
        Container(
          constraints: BoxConstraints(maxWidth: 0.7.sw),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            gradient: isUser
                ? const LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardOrange,
                    ],
                  )
                : null,
            color: isUser ? null : const Color(0xFFE5E5E5),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isUser ? 16.r : 4.r),
              topRight: Radius.circular(16.r),
              bottomRight: Radius.circular(isUser ? 4.r : 16.r),
              bottomLeft: Radius.circular(isUser ? 16.r : 4.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.memory(
                    base64Decode(message.imageBase64!),
                    width: 180.w,
                    height: 180.w,
                    fit: BoxFit.cover,
                  ),
                ),
              if (message.hasImage && message.text.isNotEmpty)
                SizedBox(height: 8.h),
              if (message.text.isNotEmpty)
                Text(
                  message.text,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: isUser ? Colors.white : Colors.black,
                  ),
                ),
              SizedBox(height: 4.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.timestamp,
                    style: GoogleFonts.inter(
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w400,
                      color: isUser
                          ? Colors.white.withValues(alpha: 0.7)
                          : const Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  const _BottomActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42.w,
        height: 41.h,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.23),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(icon, color: Colors.white, size: 24.w),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    this.imageBase64,
    required this.timestamp,
    required this.isUser,
  });

  final String text;
  final String? imageBase64;
  final String timestamp;
  final bool isUser;

  bool get hasImage => imageBase64 != null && imageBase64!.trim().isNotEmpty;

  factory _ChatMessage.fromRealtime(Map<String, dynamic> json) {
    final senderType = (json['senderType'] as String? ?? '').toLowerCase();
    final millis = json['createdAt'];
    DateTime createdAt;
    if (millis is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(millis);
    } else {
      createdAt = DateTime.now();
    }
    final tod = TimeOfDay.fromDateTime(createdAt);
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    final ts = '$hour:$minute $period';
    return _ChatMessage(
      text: (json['text'] as String? ?? '').trim(),
      imageBase64: (json['imageBase64'] as String? ?? '').trim(),
      timestamp: ts,
      isUser: senderType == 'user',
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
              color: Colors.white.withValues(alpha: 0.5),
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
              color: Colors.white.withValues(alpha: 0.5),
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
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.person_add_outlined,
                    color: Colors.white.withValues(alpha: 0.5),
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
                    color: Colors.white.withValues(alpha: 0.5),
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
                          color: AppColors.dashboardPink.withValues(alpha: 0.3),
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
                    color: Colors.white.withValues(alpha: 0.5),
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
                      AppColors.dashboardPink.withValues(alpha: 0),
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
                color: Colors.white.withValues(alpha: 0.2),
              ),
              child: ClipOval(
                child: Image.asset(
                  guest.profileImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.withValues(alpha: 0.3),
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
