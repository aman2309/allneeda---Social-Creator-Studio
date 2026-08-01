// CLEAN VERSION
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_message.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/user_block_provider.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import '../widgets/chat_profile_image.dart';
import '../widgets/forward_message_sheet.dart';
import 'social_group_info_page.dart';

class SocialChatDetailArgs {
  const SocialChatDetailArgs({
    required this.contactName,
    this.conversationId,
    this.otherUserId,
    this.avatarAsset,
    this.isOnline = false,
    this.showSearchBar = false,
    this.isGroup = false,
    this.participants = const [],
  });

  final String contactName;
  final int? conversationId;
  final int? otherUserId;
  final String? avatarAsset;
  final bool isOnline;
  final bool showSearchBar;
  final bool isGroup;
  final List<ChatParticipant> participants;
}

class SocialChatDetailPage extends StatefulWidget {
  const SocialChatDetailPage({
    super.key,
    required this.contactName,
    this.conversationId,
    this.otherUserId,
    this.avatarAsset,
    this.isOnline = false,
    this.showSearchBar = false,
    this.isGroup = false,
    this.participants = const [],
  });

  final String contactName;
  final int? conversationId;
  final int? otherUserId;
  final String? avatarAsset;
  final bool isOnline;
  final bool showSearchBar;
  final bool isGroup;
  final List<ChatParticipant> participants;

  @override
  State<SocialChatDetailPage> createState() => _SocialChatDetailPageState();
}

enum _ChatMenuAction { mute, pin, report, block, leave }

enum _MessageAction { reply, forward, copy, deleteForMe, deleteForEveryone }

class _SocialChatDetailPageState extends State<SocialChatDetailPage> {
  static const _quickEmojis = ['❤️', '👍', '😂', '🤣', '😅'];
  static const _reactionEmojis = [
    '❤️',
    '👍',
    '😂',
    '😭',
    '😡',
    '🤔',
    '😮',
    '😳',
  ];
  final _messageController = TextEditingController();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _messageFocusNode = FocusNode();
  final _imagePicker = ImagePicker();
  final _audioRecorder = AudioRecorder();

  ChatProvider? _chatProvider;
  Timer? _typingTimer;
  Timer? _searchDebounce;
  Timer? _recordingTimer;
  int? _conversationId;
  bool _initializing = true;
  bool _sendingAttachment = false;
  bool _attachmentMenuOpen = false;
  int _attachmentUploadProgress = 0;
  String? _screenError;
  String? _lastNewestMessageKey;
  ChatMessage? _replyingTo;
  final Set<int> _hiddenMessageIds = {};
  bool _isRecordingVoice = false;
  Duration _recordingDuration = Duration.zero;
  String? _recordingPath;
  DateTime? _recordingStartedAt;

  @override
  void initState() {
    super.initState();
    _conversationId = widget.conversationId;
    _scrollController.addListener(_onMessageScroll);
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final provider = _chatProvider;
      final conversationId = _conversationId;
      if (!mounted || provider == null || conversationId == null) return;
      provider.searchMessages(conversationId, _searchController.text);
    });
    if (mounted) setState(() {});
  }

  void _jumpToSearchResult(ChatMessage message) {
    final provider = _chatProvider;
    final conversationId = _conversationId;
    if (provider == null || conversationId == null) return;
    provider.includeSearchResultInHistory(message);
    _searchController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final messages = provider.getMessagesForConversation(conversationId);
      final index = messages.indexWhere(
        (item) => item.chatId == message.chatId,
      );
      if (index < 0) return;
      final listIndex = messages.length - 1 - index;
      final target = (listIndex * 92.h).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _onMessageScroll() async {
    final provider = _chatProvider;
    final conversationId = _conversationId;
    if (_searchController.text.trim().isNotEmpty) {
      if (provider != null &&
          conversationId != null &&
          _scrollController.hasClients &&
          _scrollController.position.extentAfter < 240.h) {
        await provider.loadMoreMessageSearch(conversationId);
      }
      return;
    }
    if (provider == null ||
        conversationId == null ||
        !_scrollController.hasClients ||
        _scrollController.position.pixels <
            _scrollController.position.maxScrollExtent - 240.h ||
        provider.isLoadingOlderHistory(conversationId) ||
        !provider.hasOlderHistory(conversationId)) {
      return;
    }
    await provider.loadOlderChatHistory(conversationId);
  }

  Future<void> _initialize() async {
    final provider = context.read<ChatProvider>();
    _chatProvider = provider;

    if (_conversationId == null && widget.otherUserId != null) {
      final conversation = await provider.createOneToOne(widget.otherUserId!);
      _conversationId = conversation?.conversationId;
    }

    final conversationId = _conversationId;
    if (conversationId == null) {
      if (mounted) {
        setState(() {
          _screenError = 'Unable to start this conversation.';
          _initializing = false;
        });
      }
      return;
    }

    await provider.openConversation(conversationId);
    final loaded = await provider.loadChatHistory(
      conversationId: conversationId,
    );
    if (loaded) await provider.markRead(conversationId);

    if (!mounted) return;
    setState(() {
      _initializing = false;
      _screenError = loaded
          ? null
          : provider.error?.message ?? 'Unable to load this conversation.';
    });
    if (loaded) _scrollToBottom();
  }

  ChatConversation? _conversation(ChatProvider provider) {
    final id = _conversationId;
    if (id == null) return null;
    for (final conversation in provider.conversations) {
      if (conversation.conversationId == id) return conversation;
    }
    return null;
  }

  Future<void> _sendText([String? preset]) async {
    final provider = _chatProvider ?? context.read<ChatProvider>();
    final conversationId = _conversationId;
    final text = (preset ?? _messageController.text).trim();
    if (conversationId == null || text.isEmpty) return;
    if (provider.isSending(conversationId)) return;

    final reply = _replyingTo;
    if (preset == null) {
      _messageController.clear();
      setState(() => _replyingTo = null);
    }

    final sent = await provider.sendMessage(
      conversationId: conversationId,
      type: preset == null ? 'text' : 'emoji',
      text: text,
      replyTo: preset == null ? reply?.chatId : null,
    );
    if (!mounted) return;
    if (!sent) {
      if (preset == null && _messageController.text.isEmpty) {
        _messageController.text = text;
        _messageController.selection = TextSelection.collapsed(
          offset: text.length,
        );
        setState(() => _replyingTo = reply);
      }
      _showMessage(provider.error?.message ?? 'Message not sent. Try again.');
      return;
    }
    await provider.sendTypingIndicator(
      conversationId: conversationId,
      isTyping: false,
    );
    _scrollToBottom();
  }

  void _onTextChanged(String value) {
    final provider = _chatProvider;
    final conversationId = _conversationId;
    if (provider == null || conversationId == null) return;

    provider.sendTypingIndicator(
      conversationId: conversationId,
      isTyping: value.trim().isNotEmpty,
    );
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      provider.sendTypingIndicator(
        conversationId: conversationId,
        isTyping: false,
      );
    });
  }

  void _toggleAttachmentMenu() {
    if (_sendingAttachment) return;
    FocusScope.of(context).unfocus();
    setState(() => _attachmentMenuOpen = !_attachmentMenuOpen);
  }

  Future<void> _pickAndSendPhoto() async {
    if (_sendingAttachment) return;
    setState(() => _attachmentMenuOpen = false);
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
      );
      if (picked == null) return;
      await _uploadAndSendAttachment(path: picked.path, messageType: 'image');
    } catch (_) {
      _showMessage('Unable to select this photo.');
    }
  }

  Future<void> _pickAndSendVideo() async {
    if (_sendingAttachment) return;
    setState(() => _attachmentMenuOpen = false);
    try {
      final picked = await _imagePicker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;
      await _uploadAndSendAttachment(path: picked.path, messageType: 'video');
    } catch (_) {
      _showMessage('Unable to select this video.');
    }
  }

  Future<void> _pickAndSendDocument() async {
    if (_sendingAttachment) return;
    setState(() => _attachmentMenuOpen = false);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx',
          'ppt',
          'pptx',
          'txt',
          'csv',
          'zip',
        ],
      );
      final selected = result?.files.singleOrNull;
      final path = selected?.path;
      if (path == null || path.isEmpty) {
        if (result != null) _showMessage('Unable to access this document.');
        return;
      }
      await _uploadAndSendAttachment(
        path: path,
        messageType: 'file',
        displayName: selected?.name,
      );
    } catch (_) {
      _showMessage('Unable to select this document.');
    }
  }

  Future<void> _toggleVoiceRecording() async {
    if (_sendingAttachment) return;
    if (_isRecordingVoice) {
      await _stopAndSendVoiceMessage();
    } else {
      await _startVoiceRecording();
    }
  }

  Future<void> _startVoiceRecording() async {
    try {
      if (!await _audioRecorder.hasPermission()) {
        _showMessage('Microphone permission is required for voice messages.');
        return;
      }
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/chat_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          bitRate: 128000,
        ),
        path: path,
      );
      if (!mounted) return;
      setState(() {
        _attachmentMenuOpen = false;
        _isRecordingVoice = true;
        _recordingDuration = Duration.zero;
        _recordingPath = path;
        _recordingStartedAt = DateTime.now();
      });
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || !_isRecordingVoice) return;
        final startedAt = _recordingStartedAt;
        if (startedAt == null) return;
        final next = DateTime.now().difference(startedAt);
        setState(() => _recordingDuration = next);
        if (next.inMinutes >= 5) {
          unawaited(_stopAndSendVoiceMessage());
        }
      });
    } catch (error) {
      debugPrint('Unable to start voice recording: $error');
      _showMessage('Unable to start voice recording.');
    }
  }

  Future<void> _stopAndSendVoiceMessage() async {
    if (!_isRecordingVoice) return;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    try {
      final stoppedPath = await _audioRecorder.stop();
      final path = stoppedPath ?? _recordingPath;
      final startedAt = _recordingStartedAt;
      final duration = startedAt == null
          ? _recordingDuration
          : DateTime.now().difference(startedAt);
      if (mounted) {
        setState(() {
          _isRecordingVoice = false;
          _recordingDuration = Duration.zero;
          _recordingPath = null;
          _recordingStartedAt = null;
        });
      }
      if (path == null || duration.inMilliseconds < 500) {
        await _deleteTemporaryRecording(path);
        _showMessage('Voice message is too short.');
        return;
      }
      await _uploadAndSendAttachment(
        path: path,
        messageType: 'audio',
        displayName: _formatDuration(duration),
      );
      await _deleteTemporaryRecording(path);
    } catch (error) {
      debugPrint('Unable to stop voice recording: $error');
      if (mounted) {
        setState(() {
          _isRecordingVoice = false;
          _recordingDuration = Duration.zero;
          _recordingPath = null;
          _recordingStartedAt = null;
        });
      }
      _showMessage('Unable to send voice message.');
    }
  }

  Future<void> _cancelVoiceRecording() async {
    if (!_isRecordingVoice) return;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    String? stoppedPath;
    try {
      stoppedPath = await _audioRecorder.stop();
    } catch (error) {
      debugPrint('Unable to cancel voice recording: $error');
    } finally {
      final path = stoppedPath ?? _recordingPath;
      if (mounted) {
        setState(() {
          _isRecordingVoice = false;
          _recordingDuration = Duration.zero;
          _recordingPath = null;
          _recordingStartedAt = null;
        });
      }
      await _deleteTemporaryRecording(path);
    }
  }

  Future<void> _deleteTemporaryRecording(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Temporary recording cleanup is best effort.
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _uploadAndSendAttachment({
    required String path,
    required String messageType,
    String? displayName,
  }) async {
    final conversationId = _conversationId;
    if (conversationId == null || _sendingAttachment) return;
    setState(() {
      _attachmentMenuOpen = false;
      _sendingAttachment = true;
      _attachmentUploadProgress = 0;
    });

    final result = await di.sl<UploadFile>()(
      path,
      onProgress: (progress) {
        if (mounted) setState(() => _attachmentUploadProgress = progress);
      },
    );
    await result.fold(
      (failure) async => _showMessage(failure.message ?? 'Upload failed'),
      (file) async {
        if (!mounted) return;
        final sent = await (_chatProvider ?? context.read<ChatProvider>())
            .sendMessage(
              conversationId: conversationId,
              type: messageType,
              text: messageType == 'file' || messageType == 'document'
                  ? (displayName ?? file.serverFile)
                  : null,
              mediaUrl: file.url,
              replyTo: _replyingTo?.chatId,
            );
        if (!mounted) return;
        if (sent) {
          setState(() => _replyingTo = null);
          _scrollToBottom();
        } else {
          _showMessage('Unable to send attachment.');
        }
      },
    );
    if (mounted) {
      setState(() {
        _sendingAttachment = false;
        _attachmentUploadProgress = 0;
      });
    }
  }

  Future<void> _showMessageActions(ChatMessage message, {required bool isOwn}) {
    FocusScope.of(context).unfocus();
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, _, __) => _MessageActionOverlay(
        message: message,
        isOwn: isOwn,
        avatar: widget.avatarAsset,
        name: widget.contactName,
        emojis: _reactionEmojis,
        selectedReaction: (_chatProvider ?? context.read<ChatProvider>())
            .reactionForMessage(message.chatId),
        onDismiss: () => Navigator.pop(dialogContext),
        onReaction: (emoji) async {
          Navigator.pop(dialogContext);
          if (!mounted || message.chatId <= 0) return;
          final provider = _chatProvider ?? context.read<ChatProvider>();
          final success = await provider.setMessageReaction(
            message.chatId,
            emoji,
          );
          if (!success) {
            _showMessage(provider.error?.message ?? 'Reaction not updated.');
          }
        },
        onAction: (action) {
          Navigator.pop(dialogContext);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _handleMessageAction(action, message);
          });
        },
      ),
      transitionBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }

  Future<void> _handleMessageAction(
    _MessageAction action,
    ChatMessage message,
  ) async {
    switch (action) {
      case _MessageAction.reply:
        if (message.chatId <= 0) {
          _showMessage('Please wait until this message has been delivered.');
          return;
        }
        setState(() => _replyingTo = message);
        _messageFocusNode.requestFocus();
      case _MessageAction.forward:
        await _showForwardSheet(message);
      case _MessageAction.copy:
        final copyValue = _messageCopyValue(message);
        if (copyValue.isEmpty) {
          _showMessage('This message cannot be copied.');
          return;
        }
        await Clipboard.setData(ClipboardData(text: copyValue));
        _showMessage('Message copied');
      case _MessageAction.deleteForMe:
        if (message.chatId <= 0) return;
        final conversationId = _conversationId;
        if (conversationId == null) return;
        final provider = _chatProvider ?? context.read<ChatProvider>();
        final deleted = await provider.deleteMessageForMe(
          conversationId,
          message.chatId,
        );
        if (!mounted) return;
        if (deleted) {
          if (_replyingTo?.chatId == message.chatId) {
            setState(() => _replyingTo = null);
          }
        } else {
          _showMessage(provider.error?.message ?? 'Message was not deleted.');
        }
      case _MessageAction.deleteForEveryone:
        if (message.chatId <= 0) return;
        final conversationId = _conversationId;
        if (conversationId == null) return;
        final provider = _chatProvider ?? context.read<ChatProvider>();
        final deleted = await provider.deleteMessageForEveryone(
          conversationId,
          message.chatId,
        );
        if (!mounted || deleted) return;
        _showMessage(provider.error?.message ?? 'Message was not deleted.');
    }
  }

  String _messageCopyValue(ChatMessage message) {
    final text = message.textMessage?.trim() ?? message.emozi?.trim() ?? '';
    final media = message.fileImage?.trim() ?? '';
    if (text.isEmpty) return media;
    if (media.isEmpty) return text;
    return '$text\n$media';
  }

  Future<void> _showForwardSheet(ChatMessage message) async {
    final provider = _chatProvider ?? context.read<ChatProvider>();
    final conversations = provider.conversations
        .where(
          (conversation) =>
              conversation.conversationId != _conversationId &&
              conversation.conversationId > 0,
        )
        .toList(growable: false);
    if (conversations.isEmpty) {
      _showMessage('No other conversations available.');
      return;
    }

    final result = await showModalBottomSheet<ForwardSendResult>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      useSafeArea: false,
      builder: (_) => ForwardMessageSheet(
        conversations: conversations,
        onSend: (recipients, accompanyingMessage) =>
            _forwardMessageToRecipients(
              provider: provider,
              sourceMessage: message,
              recipients: recipients,
              accompanyingMessage: accompanyingMessage,
            ),
      ),
    );
    if (result == null || !mounted) return;

    if (result.hasFailures) {
      _showMessage(
        'Forwarded to ${result.sentCount}. Unable to send to '
        '${result.failedRecipients.join(', ')}.',
      );
    } else {
      _showMessage(
        result.sentCount == 1
            ? 'Message forwarded'
            : 'Message forwarded to ${result.sentCount} conversations',
      );
    }
  }

  Future<ForwardSendResult> _forwardMessageToRecipients({
    required ChatProvider provider,
    required ChatMessage sourceMessage,
    required List<ChatConversation> recipients,
    required String accompanyingMessage,
  }) async {
    var sentCount = 0;
    final failedRecipients = <String>[];

    for (final recipient in recipients) {
      if (accompanyingMessage.isNotEmpty) {
        final noteSent = await provider.sendMessage(
          conversationId: recipient.conversationId,
          type: 'text',
          text: accompanyingMessage,
        );
        if (!noteSent) {
          failedRecipients.add(recipient.otherUserName);
          continue;
        }
      }

      final forwarded = await provider.sendMessage(
        conversationId: recipient.conversationId,
        type: sourceMessage.type,
        text: sourceMessage.textMessage ?? sourceMessage.emozi,
        mediaUrl: sourceMessage.fileImage,
      );
      if (forwarded) {
        sentCount++;
      } else {
        failedRecipients.add(recipient.otherUserName);
      }
    }

    return ForwardSendResult(
      sentCount: sentCount,
      failedRecipients: failedRecipients,
    );
  }

  Future<void> _handleMenuAction(
    _ChatMenuAction action,
    ChatConversation? conversation,
  ) async {
    final provider = _chatProvider ?? context.read<ChatProvider>();
    final conversationId = _conversationId;
    if (conversationId == null) return;

    switch (action) {
      case _ChatMenuAction.mute:
        await _showMuteOptions();
        break;
      case _ChatMenuAction.pin:
        final pinned = !(conversation?.isPinned ?? false);
        final success = await provider.setConversationPinned(
          conversationId,
          pinned,
        );
        if (success) {
          _showMessage(pinned ? 'Chat pinned to top' : 'Chat unpinned');
        }
        break;
      case _ChatMenuAction.report:
        await _showReportDialog();
        break;
      case _ChatMenuAction.block:
        await _showBlockDialog();
        break;
      case _ChatMenuAction.leave:
        await _showLeaveDialog();
        break;
    }
  }

  Future<void> _showMuteOptions() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Text(
                'Mute notifications',
                style: GoogleFonts.sora(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _muteOption('5 minutes'),
            _muteOption('15 minutes'),
            _muteOption('30 minutes'),
            _muteOption('1 hour'),
            _muteOption('Until I change it'),
            SizedBox(height: 24.h),
          ],
        );
      },
    );
    if (result != null && mounted) {
      final provider = _chatProvider ?? context.read<ChatProvider>();
      await provider.setConversationMuted(_conversationId!, true);
      _showMessage('Notifications muted for $result');
    }
  }

  Widget _muteOption(String label) {
    return ListTile(
      onTap: () => Navigator.pop(context, label),
      title: Text(
        label,
        style: GoogleFonts.sora(color: Colors.white, fontSize: 15.sp),
      ),
      trailing: Container(
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
      ),
    );
  }

  Future<void> _showReportDialog() async {
    final reasonController = TextEditingController(text: 'Spam');
    final descriptionController = TextEditingController();
    final shouldReport = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          'Report conversation',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonController,
              style: GoogleFonts.poppins(color: Colors.white),
              decoration: _dialogInputDecoration('Reason'),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              style: GoogleFonts.poppins(color: Colors.white),
              decoration: _dialogInputDecoration('Description (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Report',
              style: GoogleFonts.poppins(color: AppColors.dashboardPink),
            ),
          ),
        ],
      ),
    );

    if (shouldReport != true || !mounted) {
      reasonController.dispose();
      descriptionController.dispose();
      return;
    }
    final success = await (_chatProvider ?? context.read<ChatProvider>())
        .reportConversation(
          _conversationId!,
          reason: reasonController.text.trim().isEmpty
              ? 'Other'
              : reasonController.text,
          description: descriptionController.text,
        );
    reasonController.dispose();
    descriptionController.dispose();
    if (success) _showMessage('Conversation reported');
  }

  Future<void> _showBlockDialog() async {
    final userId = widget.otherUserId;
    if (userId == null || userId <= 0) {
      _showMessage('This user cannot be blocked from this chat.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          'Block ${widget.contactName}?',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: Text(
          'They will no longer be able to interact with you.',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Block', style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final success = await di.sl<UserBlockProvider>().blockUser(
      userId.toString(),
    );
    if (!mounted) return;
    if (success) {
      _showMessage('${widget.contactName} blocked');
      context.pop();
    } else {
      _showMessage('Unable to block this user');
    }
  }

  Future<void> _showLeaveDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          'Leave Group?',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: Text(
          'You will no longer receive messages from this group.',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Leave', style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final success = await (_chatProvider ?? context.read<ChatProvider>())
        .leaveGroup(_conversationId!);
    if (!mounted) return;
    if (success) {
      context.pop();
    } else {
      _showMessage('Unable to leave this group');
    }
  }

  InputDecoration _dialogInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(color: Colors.white54),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white24),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.dashboardPink),
      ),
    );
  }

  void _openProfile() {
    if (widget.isGroup) {
      final conversationId = _conversationId;
      if (conversationId == null) return;
      final provider = _chatProvider ?? context.read<ChatProvider>();
      final conversation = _conversation(provider);
      context.push(
        AppRoutes.socialGroupInfo,
        extra: SocialGroupInfoArgs(
          conversationId: conversationId,
          groupName: widget.contactName,
          groupAvatar: widget.avatarAsset,
          description: conversation?.groupDescription ?? '',
          participants: widget.participants,
        ),
      );
      return;
    }
    final userId = widget.otherUserId;
    if (userId == null || userId <= 0) return;
    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': userId.toString(),
        'userName': widget.contactName,
        'userAvatar': widget.avatarAsset ?? '',
        'isOwnProfile': false,
      },
    );
  }

  void _openMessageSenderProfile(ChatMessage message) {
    final userId = message.userId;
    if (userId <= 0 || userId == _chatProvider?.currentUserId) return;
    ChatParticipant? participant;
    for (final member in widget.participants) {
      if (member.userId == userId) {
        participant = member;
        break;
      }
    }
    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': userId.toString(),
        'userName': participant?.name ?? message.userName,
        'userAvatar': participant?.avatar ?? '',
        'isOwnProfile': false,
      },
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF111111),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _searchDebounce?.cancel();
    _recordingTimer?.cancel();
    if (_isRecordingVoice) unawaited(_audioRecorder.stop());
    unawaited(_audioRecorder.dispose());
    final conversationId = _conversationId;
    if (conversationId != null) {
      _chatProvider?.closeConversation(conversationId);
    }
    _messageController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _messageFocusNode.dispose();
    _scrollController.removeListener(_onMessageScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<ChatProvider>(
          builder: (context, provider, _) {
            final conversation = _conversation(provider);
            final conversationId = _conversationId;
            final messages = conversationId == null
                ? const <ChatMessage>[]
                : provider.getMessagesForConversation(conversationId);
            final query = _searchController.text.trim();
            final sourceMessages = conversationId != null && query.isNotEmpty
                ? provider.messageSearchResults(conversationId)
                : messages;
            final visibleMessages = sourceMessages
                .where(
                  (message) =>
                      message.chatId <= 0 ||
                      !_hiddenMessageIds.contains(message.chatId),
                )
                .toList(growable: false);
            final isTyping =
                conversationId != null &&
                provider.isConversationTyping(conversationId);
            final canSend =
                conversation == null ||
                !conversation.isGroup ||
                conversation.isAdmin ||
                conversation.canSendMessages;

            final newestMessage = visibleMessages.lastOrNull;
            final newestMessageKey = newestMessage == null
                ? null
                : '${newestMessage.chatId}:${newestMessage.createdAt.microsecondsSinceEpoch}';
            if (newestMessageKey != _lastNewestMessageKey) {
              _lastNewestMessageKey = newestMessageKey;
              _scrollToBottom();
            }

            return Stack(
              children: [
                Column(
                  children: [
                    _ChatHeader(
                      name: conversation?.otherUserName ?? widget.contactName,
                      avatar:
                          conversation?.otherUserAvatar ?? widget.avatarAsset,
                      online: conversation?.isOnline ?? widget.isOnline,
                      conversation: conversation,
                      onBack: () => context.pop(),
                      onProfileTap: _openProfile,
                      onMenuSelected: (action) =>
                          _handleMenuAction(action, conversation),
                    ),
                    if (widget.showSearchBar)
                      _ConversationSearchField(
                        controller: _searchController,
                        loading:
                            conversationId != null &&
                            provider.isSearchingMessages(conversationId),
                      ),
                    Expanded(
                      child: _buildMessageArea(
                        provider,
                        visibleMessages,
                        isTyping: isTyping,
                        searchActive: query.isNotEmpty,
                      ),
                    ),
                    _QuickEmojiRow(
                      emojis: _quickEmojis,
                      onPressed: (emoji) => _sendText(emoji),
                    ),
                    if (_replyingTo != null)
                      _ReplyComposerPreview(
                        message: _replyingTo!,
                        onClose: () => setState(() => _replyingTo = null),
                      ),
                    _MessageComposer(
                      controller: _messageController,
                      focusNode: _messageFocusNode,
                      sendingAttachment: _sendingAttachment,
                      attachmentMenuOpen: _attachmentMenuOpen,
                      uploadProgress: _attachmentUploadProgress,
                      sendingMessage:
                          conversationId != null &&
                          provider.isSending(conversationId),
                      isRecordingVoice: _isRecordingVoice,
                      recordingDuration: _recordingDuration,
                      enabled: canSend,
                      onChanged: _onTextChanged,
                      onAddPressed: _toggleAttachmentMenu,
                      onEmojiPressed: () => _messageFocusNode.requestFocus(),
                      onMicPressed: _toggleVoiceRecording,
                      onCancelRecording: _cancelVoiceRecording,
                      onSendPressed: _sendText,
                    ),
                  ],
                ),
                if (_attachmentMenuOpen)
                  Positioned(
                    left: 16.w,
                    bottom: 76.h,
                    child: _AttachmentQuickMenu(
                      onDocument: _pickAndSendDocument,
                      onVideo: _pickAndSendVideo,
                      onPhoto: _pickAndSendPhoto,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMessageArea(
    ChatProvider provider,
    List<ChatMessage> messages, {
    required bool isTyping,
    bool searchActive = false,
  }) {
    if (_initializing) {
      return const ShimmerMessageListLoader();
    }
    if (_screenError != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(28.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _screenError!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
              SizedBox(height: 14.h),
              TextButton(
                onPressed: () {
                  setState(() {
                    _initializing = true;
                    _screenError = null;
                  });
                  _initialize();
                },
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    if (messages.isEmpty && !isTyping) {
      if (searchActive) {
        return Center(
          child: Text(
            'No matching messages',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13.sp),
          ),
        );
      }
      if (widget.isGroup) {
        final conversation = _conversation(provider);
        final canAddMembers =
            conversation?.isAdmin == true || conversation?.canAddMembers == true;
        return _GroupConversationHero(
          name: widget.contactName,
          avatar: widget.avatarAsset,
          onInfoTap: _openProfile,
          showAddMembers: canAddMembers,
        );
      }
      return Center(
        child: Text(
          'Say hello to ${widget.contactName}',
          style: GoogleFonts.poppins(color: Colors.white38, fontSize: 13.sp),
        ),
      );
    }

    final loadingOlder =
        _conversationId != null &&
        provider.isLoadingOlderHistory(_conversationId!);
    final totalCount =
        messages.length + (isTyping ? 1 : 0) + (loadingOlder ? 1 : 0);

    return ListView.separated(
      controller: _scrollController,
      reverse: true,
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 24.h),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: totalCount,
      separatorBuilder: (_, __) => SizedBox(height: 14.h),
      itemBuilder: (context, index) {
        if (isTyping && index == 0) {
          return _TypingBubble(
            avatar: widget.avatarAsset,
            name: widget.contactName,
          );
        }
        if (loadingOlder && index == totalCount - 1) {
          return const ShimmerMessageListLoader(
            itemCount: 1,
            padding: EdgeInsets.zero,
          );
        }

        final messageIndexInList = index - (isTyping ? 1 : 0);
        final messageIndexInArray = messages.length - 1 - messageIndexInList;

        if (messageIndexInArray < 0 || messageIndexInArray >= messages.length) {
          return const SizedBox.shrink();
        }

        final message = messages[messageIndexInArray];
        ChatMessage? repliedMessage;
        final replyTo = message.replyTo;
        if (replyTo != null) {
          for (final candidate in messages) {
            if (candidate.chatId == replyTo) {
              repliedMessage = candidate;
              break;
            }
          }
        }
        final isOwn =
            provider.currentUserId != null &&
            message.userId == provider.currentUserId;
        final sender = widget.participants
            .where((member) => member.userId == message.userId)
            .firstOrNull;
        return RepaintBoundary(
          child: _MessageRow(
            message: message,
            isOwn: isOwn,
            avatar: widget.isGroup ? sender?.avatar : widget.avatarAsset,
            name: widget.isGroup
                ? (sender?.name ?? message.userName)
                : widget.contactName,
            reaction: provider.reactionForMessage(message.chatId),
            repliedMessage: repliedMessage,
            onAvatarTap: widget.isGroup && !isOwn
                ? () => _openMessageSenderProfile(message)
                : null,
            onLongPress: () => _showMessageActions(message, isOwn: isOwn),
            onTap: searchActive ? () => _jumpToSearchResult(message) : null,
          ),
        );
      },
    );
  }
}

class _GroupConversationHero extends StatelessWidget {
  const _GroupConversationHero({
    required this.name,
    required this.avatar,
    required this.onInfoTap,
    this.showAddMembers = true,
  });

  final String name;
  final String? avatar;
  final VoidCallback onInfoTap;
  final bool showAddMembers;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ChatAvatar(image: avatar, name: name, size: 104.w),
            SizedBox(height: 18.h),
            Text(
              name,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: onInfoTap,
              child: Text(
                'Edit group info',
                style: GoogleFonts.poppins(
                  color: AppColors.dashboardPink,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showAddMembers) ...[
                  _GroupHeroAction(
                    icon: Icons.person_add_alt_1_outlined,
                    label: 'Add people',
                    onTap: onInfoTap,
                  ),
                  SizedBox(width: 34.w),
                ],
                _GroupHeroAction(
                  icon: Icons.send_outlined,
                  label: 'Share link',
                  onTap: onInfoTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHeroAction extends StatelessWidget {
  const _GroupHeroAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(38.r),
      child: Column(
        children: [
          Container(
            width: 58.w,
            height: 58.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF111111),
              border: Border.all(color: Colors.white12),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}

class _ConversationSearchField extends StatelessWidget {
  const _ConversationSearchField({
    required this.controller,
    required this.loading,
  });

  final TextEditingController controller;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
      child: TextField(
        controller: controller,
        autofocus: true,
        style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.sp),
        decoration: InputDecoration(
          hintText: 'Search messages',
          hintStyle: GoogleFonts.poppins(color: Colors.white38),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          suffixIcon: loading
              ? Padding(
                  padding: EdgeInsets.all(13.r),
                  child: const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close, color: Colors.white54),
                ),
          filled: true,
          fillColor: const Color(0xFF111111),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.name,
    required this.avatar,
    required this.online,
    required this.conversation,
    required this.onBack,
    required this.onProfileTap,
    required this.onMenuSelected,
  });

  final String name;
  final String? avatar;
  final bool online;
  final ChatConversation? conversation;
  final VoidCallback onBack;
  final VoidCallback onProfileTap;
  final ValueChanged<_ChatMenuAction> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 10.w, 12.h),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          GestureDetector(
            onTap: onProfileTap,
            child: _ChatAvatar(image: avatar, name: name, size: 54.w),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              onTap: onProfileTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: online
                              ? const Color(0xFF53D769)
                              : Colors.white54,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 9.w),
                      Expanded(
                        child: Text(
                          online ? 'Online' : 'Recently active',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          PopupMenuButton<_ChatMenuAction>(
            color: const Color(0xFF111111),
            offset: Offset(-8.w, 46.h),
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
              side: const BorderSide(color: Colors.white12),
            ),
            onSelected: onMenuSelected,
            icon: const Icon(Icons.more_horiz, color: Colors.white, size: 28),
            itemBuilder: (context) => [
              _menuItem(
                _ChatMenuAction.mute,
                conversation?.muted == true
                    ? 'Unmute notifications'
                    : 'Mute notifications',
                conversation?.muted == true
                    ? Icons.notifications_outlined
                    : Icons.notifications_off_outlined,
              ),
              _menuItem(
                _ChatMenuAction.pin,
                conversation?.isPinned == true ? 'Unpin' : 'Pin to top',
                conversation?.isPinned == true
                    ? Icons.push_pin_outlined
                    : Icons.vertical_align_top,
              ),
              _menuItem(_ChatMenuAction.report, 'Report', Icons.outlined_flag),
              if (conversation?.isGroup != true)
                _menuItem(
                  _ChatMenuAction.block,
                  'Block',
                  Icons.block,
                  destructive: true,
                ),
              if (conversation?.isGroup == true)
                _menuItem(
                  _ChatMenuAction.leave,
                  'Leave Group',
                  Icons.logout,
                  destructive: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<_ChatMenuAction> _menuItem(
    _ChatMenuAction value,
    String label,
    IconData icon, {
    bool destructive = false,
  }) {
    final color = destructive ? const Color(0xFFFF3B3B) : Colors.white;
    return PopupMenuItem(
      value: value,
      height: 58.h,
      child: Row(
        children: [
          Icon(icon, color: color, size: 25.w),
          SizedBox(width: 14.w),
          Text(
            label,
            style: GoogleFonts.poppins(color: color, fontSize: 16.sp),
          ),
        ],
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.message,
    required this.isOwn,
    required this.avatar,
    required this.name,
    required this.reaction,
    required this.repliedMessage,
    required this.onAvatarTap,
    required this.onLongPress,
    this.onTap,
  });

  final ChatMessage message;
  final bool isOwn;
  final String? avatar;
  final String name;
  final String? reaction;
  final ChatMessage? repliedMessage;
  final VoidCallback? onAvatarTap;
  final VoidCallback onLongPress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = message.isDeleted
        ? const _DeletedMessage()
        : _MessageContent(
            message: message,
            isOwn: isOwn,
            repliedMessage: repliedMessage,
          );

    if (isOwn) {
      final isRead = message.readUserIds.isNotEmpty || message.readAt != null;
      final isDelivered = message.deliveredUserIds.isNotEmpty || message.deliveredAt != null;
      final isSent = message.chatId > 0;

      return Align(
        alignment: Alignment.centerRight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _MessageBubble(message: message, isOwn: true, child: content),
              SizedBox(height: 3.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reaction != null) ...[
                    _MessageReactionBadge(reaction: reaction!),
                    SizedBox(width: 7.w),
                  ],
                  Text(
                    DateFormat('h:mm a').format(message.createdAt.toLocal()),
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 11.sp,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Icon(
                    isRead || isDelivered ? Icons.done_all : Icons.done,
                    color: isRead
                        ? const Color(0xFF4CAF50) // Green for read
                        : isSent
                            ? Colors.white54
                            : Colors.white24, // Faded for pending
                    size: 17,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: onAvatarTap,
                  behavior: HitTestBehavior.opaque,
                  child: _ChatAvatar(image: avatar, name: name, size: 38.w),
                ),
                SizedBox(width: 9.w),
                Flexible(
                  child: _MessageBubble(
                    message: message,
                    isOwn: false,
                    child: content,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('h:mm a').format(message.createdAt.toLocal()),
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 11.sp,
                  ),
                ),
                if (reaction != null) ...[
                  SizedBox(width: 10.w),
                  _MessageReactionBadge(reaction: reaction!),
                ],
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
    required this.message,
    required this.isOwn,
    required this.child,
  });

  final ChatMessage message;
  final bool isOwn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 0.76.sw),
      padding: message.fileImage != null
          ? EdgeInsets.all(4.w)
          : EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isOwn ? Colors.white : const Color(0xFF111111),
        borderRadius: BorderRadius.circular(17.r),
      ),
      child: child,
    );
  }
}

class _MessageReactionBadge extends StatelessWidget {
  const _MessageReactionBadge({required this.reaction});

  final String reaction;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 31.r, minHeight: 31.r),
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(reaction, style: GoogleFonts.poppins(fontSize: 17.sp)),
    );
  }
}

class _MessageContent extends StatelessWidget {
  const _MessageContent({
    required this.message,
    required this.isOwn,
    required this.repliedMessage,
  });

  final ChatMessage message;
  final bool isOwn;
  final ChatMessage? repliedMessage;

  @override
  Widget build(BuildContext context) {
    final media = message.fileImage?.trim();
    final text = message.textMessage?.trim() ?? message.emozi?.trim() ?? '';
    final messageType = message.type.trim().toLowerCase();
    final replyPreview = repliedMessage == null
        ? null
        : _ReplyMessagePreview(message: repliedMessage!, isOwnBubble: isOwn);
    if (media != null && media.isNotEmpty) {
      if (messageType == 'document' || messageType == 'file') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (replyPreview != null) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(6.w, 6.h, 6.w, 4.h),
                child: replyPreview,
              ),
              SizedBox(height: 4.h),
            ],
            _ChatDocument(
              source: media,
              fileName: text.isEmpty ? _fileNameFromUrl(media) : text,
              isOwn: isOwn,
            ),
          ],
        );
      }
      if (messageType == 'audio' ||
          messageType == 'voice' ||
          messageType == 'voice_message') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (replyPreview != null) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(6.w, 6.h, 6.w, 4.h),
                child: replyPreview,
              ),
              SizedBox(height: 4.h),
            ],
            _ChatAudio(source: media, isOwn: isOwn),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (replyPreview != null) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(6.w, 6.h, 6.w, 4.h),
              child: replyPreview,
            ),
            SizedBox(height: 4.h),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(14.r),
            child: messageType == 'video'
                ? _ChatVideo(source: media)
                : _ChatImage(source: media),
          ),
          if (text.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
              child: Text(
                text,
                style: GoogleFonts.poppins(
                  color: isOwn ? Colors.black : Colors.white,
                  fontSize: 15.sp,
                ),
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (replyPreview != null) ...[replyPreview, SizedBox(height: 7.h)],
        Text(
          text,
          style: GoogleFonts.poppins(
            color: isOwn ? Colors.black : Colors.white,
            fontSize: message.type == 'emoji' ? 24.sp : 16.sp,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class _ReplyMessagePreview extends StatelessWidget {
  const _ReplyMessagePreview({
    required this.message,
    required this.isOwnBubble,
  });

  final ChatMessage message;
  final bool isOwnBubble;

  @override
  Widget build(BuildContext context) {
    final text =
        message.textMessage?.trim() ??
        message.emozi?.trim() ??
        (message.fileImage?.trim().isNotEmpty == true ? 'Photo' : 'Message');
    final foreground = isOwnBubble ? Colors.black87 : Colors.white70;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: isOwnBubble ? Colors.black12 : Colors.white10,
        borderRadius: BorderRadius.circular(9.r),
        border: Border(
          left: BorderSide(color: AppColors.socialPrimaryAction, width: 3.w),
        ),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(color: foreground, fontSize: 11.sp),
      ),
    );
  }
}

class _DeletedMessage extends StatelessWidget {
  const _DeletedMessage();

  @override
  Widget build(BuildContext context) {
    return Text(
      'This message was deleted',
      style: GoogleFonts.poppins(
        color: Colors.white54,
        fontSize: 14.sp,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.avatar, required this.name});

  final String? avatar;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _ChatAvatar(image: avatar, name: name, size: 38.w),
        SizedBox(width: 9.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Text(
            'typing…',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13.sp),
          ),
        ),
      ],
    );
  }
}

class _MessageActionOverlay extends StatelessWidget {
  const _MessageActionOverlay({
    required this.message,
    required this.isOwn,
    required this.avatar,
    required this.name,
    required this.emojis,
    required this.selectedReaction,
    required this.onDismiss,
    required this.onReaction,
    required this.onAction,
  });

  final ChatMessage message;
  final bool isOwn;
  final String? avatar;
  final String name;
  final List<String> emojis;
  final String? selectedReaction;
  final VoidCallback onDismiss;
  final ValueChanged<String> onReaction;
  final ValueChanged<_MessageAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDismiss,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.62)),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    if (emojis.isNotEmpty) ...[
                      _ReactionSlider(
                        emojis: emojis,
                        selected: selectedReaction,
                        onSelected: onReaction,
                      ),
                      SizedBox(height: 12.h),
                    ],
                    _SelectedMessagePreview(
                      message: message,
                      isOwn: isOwn,
                      avatar: avatar,
                      name: name,
                    ),
                    SizedBox(height: 12.h),
                    _MessageActionsMenu(
                      isOwn: isOwn,
                      onAction: onAction,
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
}

class _ReactionSlider extends StatelessWidget {
  const _ReactionSlider({
    required this.emojis,
    required this.selected,
    required this.onSelected,
  });

  final List<String> emojis;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: Colors.white12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: emojis.map((emoji) {
          final isSelected = emoji == selected;
          return GestureDetector(
            onTap: () => onSelected(emoji),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Text(
                emoji,
                style: TextStyle(fontSize: 24.sp),
              ),
            ),
          );
        }).toList(),
        ),
      ),
    );
  }
}

class _SelectedMessagePreview extends StatelessWidget {
  const _SelectedMessagePreview({
    required this.message,
    required this.isOwn,
    required this.avatar,
    required this.name,
  });

  final ChatMessage message;
  final bool isOwn;
  final String? avatar;
  final String name;

  @override
  Widget build(BuildContext context) {
    final bubble = _MessageBubble(
      message: message,
      isOwn: isOwn,
      child: message.isDeleted
          ? const _DeletedMessage()
          : _MessageContent(
              message: message,
              isOwn: isOwn,
              repliedMessage: null,
            ),
    );
    if (isOwn) return bubble;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _ChatAvatar(image: avatar, name: name, size: 38.w),
        SizedBox(width: 9.w),
        Flexible(child: bubble),
      ],
    );
  }
}

class _MessageActionsMenu extends StatelessWidget {
  const _MessageActionsMenu({required this.isOwn, required this.onAction});

  final bool isOwn;
  final ValueChanged<_MessageAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 198.w,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(17.r),
        border: Border.all(color: Colors.white24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MessageActionTile(
            label: 'Reply',
            asset: 'assets/icons/social/chat_reply.webp',
            onTap: () => onAction(_MessageAction.reply),
          ),
          _MessageActionTile(
            label: 'Forward',
            asset: 'assets/icons/social/chat_forward.webp',
            onTap: () => onAction(_MessageAction.forward),
          ),
          _MessageActionTile(
            label: 'Copy',
            asset: 'assets/icons/social/chat_copy.webp',
            onTap: () => onAction(_MessageAction.copy),
          ),
          _MessageActionTile(
            label: 'Delete for me',
            asset: 'assets/icons/social/chat_delete.webp',
            destructive: true,
            showDivider: isOwn,
            onTap: () => onAction(_MessageAction.deleteForMe),
          ),
          if (isOwn)
            _MessageActionTile(
              label: 'Delete for everyone',
              asset: 'assets/icons/social/chat_delete.webp',
              destructive: true,
              showDivider: false,
              onTap: () => onAction(_MessageAction.deleteForEveryone),
            ),
        ],
      ),
    );
  }
}

class _MessageActionTile extends StatelessWidget {
  const _MessageActionTile({
    required this.label,
    required this.asset,
    required this.onTap,
    this.destructive = false,
    this.showDivider = true,
  });

  final String label;
  final String asset;
  final VoidCallback onTap;
  final bool destructive;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? const Color(0xFFFF3B30) : Colors.white;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 59.h,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: Colors.white12))
              : null,
        ),
        child: Row(
          children: [
            Image.asset(
              asset,
              width: 24.w,
              height: 24.w,
              color: color,
              colorBlendMode: BlendMode.srcIn,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(color: color, fontSize: 16.sp),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyComposerPreview extends StatelessWidget {
  const _ReplyComposerPreview({required this.message, required this.onClose});

  final ChatMessage message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text =
        message.textMessage?.trim() ??
        message.emozi?.trim() ??
        (message.fileImage?.trim().isNotEmpty == true ? 'Photo' : 'Message');
    return Container(
      margin: EdgeInsets.fromLTRB(80.w, 2.h, 18.w, 2.h),
      padding: EdgeInsets.fromLTRB(12.w, 9.h, 6.w, 9.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(12.r),
        border: Border(
          left: BorderSide(color: AppColors.socialPrimaryAction, width: 3.w),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replying to ${message.userName.isEmpty ? 'message' : message.userName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: AppColors.socialPrimaryAction,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Colors.white54, size: 20),
          ),
        ],
      ),
    );
  }
}

class _QuickEmojiRow extends StatelessWidget {
  const _QuickEmojiRow({required this.emojis, required this.onPressed});

  final List<String> emojis;
  final ValueChanged<String> onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 88.w, vertical: 9.h),
        scrollDirection: Axis.horizontal,
        itemCount: emojis.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) => InkWell(
          onTap: () => onPressed(emojis[index]),
          borderRadius: BorderRadius.circular(30.r),
          child: Container(
            width: 50.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Text(
              emojis[index],
              style: GoogleFonts.poppins(fontSize: 20.sp),
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentQuickMenu extends StatelessWidget {
  const _AttachmentQuickMenu({
    required this.onDocument,
    required this.onVideo,
    required this.onPhoto,
  });

  final VoidCallback onDocument;
  final VoidCallback onVideo;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AttachmentMenuButton(
          tooltip: 'Document',
          icon: Icons.description_outlined,
          onTap: onDocument,
        ),
        SizedBox(height: 10.h),
        _AttachmentMenuButton(
          tooltip: 'Video',
          icon: Icons.videocam_outlined,
          onTap: onVideo,
        ),
        SizedBox(height: 10.h),
        _AttachmentMenuButton(
          tooltip: 'Photo',
          icon: Icons.photo_outlined,
          onTap: onPhoto,
        ),
      ],
    );
  }
}

class _AttachmentMenuButton extends StatelessWidget {
  const _AttachmentMenuButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: const Color(0xFF111111),
        shape: CircleBorder(side: BorderSide(color: Colors.white24)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 54.w,
            child: Icon(icon, color: Colors.white, size: 27.w),
          ),
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.sendingAttachment,
    required this.attachmentMenuOpen,
    required this.uploadProgress,
    required this.sendingMessage,
    required this.isRecordingVoice,
    required this.recordingDuration,
    required this.onChanged,
    required this.onAddPressed,
    required this.onEmojiPressed,
    required this.onMicPressed,
    required this.onCancelRecording,
    required this.onSendPressed,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool sendingAttachment;
  final bool attachmentMenuOpen;
  final int uploadProgress;
  final bool sendingMessage;
  final bool isRecordingVoice;
  final Duration recordingDuration;
  final ValueChanged<String> onChanged;
  final VoidCallback onAddPressed;
  final VoidCallback onEmojiPressed;
  final VoidCallback onMicPressed;
  final VoidCallback onCancelRecording;
  final VoidCallback onSendPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 10.h),
      child: Row(
        children: [
          InkWell(
            onTap: !enabled || sendingAttachment ? null : onAddPressed,
            borderRadius: BorderRadius.circular(32.r),
            child: Container(
              width: 53.w,
              height: 53.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: sendingAttachment
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.square(
                          dimension: 31.w,
                          child: CircularProgressIndicator(
                            value: uploadProgress > 0
                                ? uploadProgress / 100
                                : null,
                            strokeWidth: 2,
                            color: AppColors.socialPrimaryAction,
                            backgroundColor: Colors.white12,
                          ),
                        ),
                        Text(
                          uploadProgress > 0 ? '$uploadProgress' : '',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : Icon(
                      attachmentMenuOpen ? Icons.close : Icons.add,
                      color: enabled ? Colors.white : Colors.white24,
                      size: 30.w,
                    ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Container(
              height: 54.h,
              padding: EdgeInsets.only(left: 18.w, right: 5.w),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(30.r),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  if (isRecordingVoice) ...[
                    IconButton(
                      onPressed: onCancelRecording,
                      tooltip: 'Cancel recording',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white70,
                      ),
                    ),
                    Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        _durationLabel(recordingDuration),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onMicPressed,
                      tooltip: 'Stop and send',
                      icon: const Icon(
                        Icons.stop_circle_outlined,
                        color: AppColors.dashboardPink,
                        size: 30,
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: onChanged,
                        onSubmitted: (_) {
                          if (enabled && !sendingMessage) onSendPressed();
                        },
                        enabled: enabled,
                        textInputAction: TextInputAction.send,
                        style: GoogleFonts.poppins(
                          color: enabled ? Colors.white : Colors.white24,
                          fontSize: 15.sp,
                        ),
                        decoration: InputDecoration(
                          hintText: enabled ? 'Type here...' : 'Only admins can post',
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 15.sp,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: enabled ? onMicPressed : null,
                      tooltip: 'Record voice message',
                      icon: Icon(
                        Icons.mic_none_outlined,
                        color: enabled ? Colors.white : Colors.white24,
                      ),
                    ),
                    IconButton(
                      onPressed: enabled ? onEmojiPressed : null,
                      icon: Icon(
                        Icons.sentiment_satisfied_alt_outlined,
                        color: enabled ? Colors.white : Colors.white24,
                      ),
                    ),
                    InkWell(
                      onTap: !enabled || sendingMessage ? null : onSendPressed,
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        width: 46.w,
                        height: 46.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: enabled
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF6094FF),
                                    Color(0xFF9F5BFF),
                                    AppColors.dashboardPink,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: enabled ? null : Colors.white12,
                        ),
                        child: sendingMessage
                            ? Padding(
                                padding: EdgeInsets.all(13.w),
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                Icons.arrow_upward,
                                color: enabled ? Colors.white : Colors.white24,
                                size: 26.w,
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _durationLabel(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({
    required this.image,
    required this.name,
    required this.size,
  });

  final String? image;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ChatProfileImage(
      source: image,
      displayName: name,
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size * 0.32),
    );
  }
}

class _ChatVideo extends StatefulWidget {
  const _ChatVideo({required this.source});

  final String source;

  @override
  State<_ChatVideo> createState() => _ChatVideoState();
}

class _ChatVideoState extends State<_ChatVideo> {
  late final VideoPlayerController _controller;
  bool _hasController = false;
  bool _ready = false;
  bool _failed = false;
  bool _wasPlaying = false;

  @override
  void initState() {
    super.initState();
    final uri = Uri.tryParse(widget.source);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      _controller = VideoPlayerController.networkUrl(uri);
    } else if (widget.source.isNotEmpty) {
      _controller = VideoPlayerController.file(File(widget.source));
    } else {
      _failed = true;
      return;
    }
    _hasController = true;
    _controller.addListener(_onVideoChanged);
    _controller
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  void _onVideoChanged() {
    if (!mounted || !_ready) return;
    if (_controller.value.hasError) {
      setState(() => _failed = true);
      return;
    }
    final isPlaying = _controller.value.isPlaying;
    if (isPlaying != _wasPlaying) {
      _wasPlaying = isPlaying;
      setState(() {});
    }
  }

  void _togglePlayback() {
    if (!_ready) return;
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {});
  }

  @override
  void dispose() {
    if (_hasController) {
      _controller.removeListener(_onVideoChanged);
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return _MediaFallback(
        icon: Icons.videocam_off_outlined,
        label: 'Video unavailable',
      );
    }
    if (!_ready) {
      return const SizedBox(
        width: 230,
        height: 160,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.socialPrimaryAction,
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: _togglePlayback,
      child: SizedBox(
        width: 230.w,
        height: 170.h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: _controller.value.isPlaying ? 0 : 1,
              child: ColoredBox(
                color: Colors.black26,
                child: Center(
                  child: Container(
                    width: 52.r,
                    height: 52.r,
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 8.w,
              right: 8.w,
              bottom: 7.h,
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: AppColors.socialPrimaryAction,
                  bufferedColor: Colors.white30,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatAudio extends StatefulWidget {
  const _ChatAudio({required this.source, required this.isOwn});

  final String source;
  final bool isOwn;

  @override
  State<_ChatAudio> createState() => _ChatAudioState();
}

class _ChatAudioState extends State<_ChatAudio> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _positionSubscription = _player.positionStream.listen((position) {
      if (mounted) setState(() => _position = position);
    });
    _durationSubscription = _player.durationStream.listen((duration) {
      if (mounted && duration != null) setState(() => _duration = duration);
    });
    _stateSubscription = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        _player.seek(Duration.zero);
        _player.pause();
      }
      setState(() {});
    });
  }

  Future<void> _toggle() async {
    if (_loading) return;
    if (_player.playing) {
      await _player.pause();
      return;
    }
    try {
      if (_player.processingState == ProcessingState.idle || _failed) {
        setState(() {
          _loading = true;
          _failed = false;
        });
        if (widget.source.startsWith('http://') ||
            widget.source.startsWith('https://')) {
          await _player.setUrl(widget.source);
        } else {
          await _player.setFilePath(widget.source);
        }
      }
      unawaited(_player.play());
    } catch (error) {
      debugPrint('Unable to play voice message: $error');
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _stateSubscription?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foreground = widget.isOwn ? Colors.black87 : Colors.white;
    final durationMs = _duration.inMilliseconds;
    final progress = durationMs <= 0
        ? 0.0
        : (_position.inMilliseconds / durationMs).clamp(0.0, 1.0);
    return SizedBox(
      width: 230.w,
      child: Row(
        children: [
          IconButton(
            onPressed: _toggle,
            color: foreground,
            icon: _loading
                ? SizedBox.square(
                    dimension: 20.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                : Icon(
                    _failed
                        ? Icons.refresh_rounded
                        : _player.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 30.r,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.h,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 5.r),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: progress,
                    activeColor: AppColors.socialPrimaryAction,
                    inactiveColor: widget.isOwn
                        ? Colors.black26
                        : Colors.white24,
                    onChanged: durationMs <= 0
                        ? null
                        : (value) => _player.seek(
                            Duration(
                              milliseconds: (durationMs * value).round(),
                            ),
                          ),
                  ),
                ),
                Text(
                  _audioDurationLabel(
                    _duration == Duration.zero ? _position : _duration,
                  ),
                  style: GoogleFonts.poppins(
                    color: widget.isOwn ? Colors.black54 : Colors.white54,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Icon(Icons.mic_rounded, color: foreground, size: 20.r),
          SizedBox(width: 8.w),
        ],
      ),
    );
  }
}

String _audioDurationLabel(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

class _ChatDocument extends StatelessWidget {
  const _ChatDocument({
    required this.source,
    required this.fileName,
    required this.isOwn,
  });

  final String source;
  final String fileName;
  final bool isOwn;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(source);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this document.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = isOwn ? Colors.black87 : Colors.white;
    final extension = fileName.contains('.')
        ? fileName.split('.').last.toUpperCase()
        : 'FILE';
    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(13.r),
      child: Container(
        width: 230.w,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isOwn ? Colors.black.withValues(alpha: 0.08) : Colors.white10,
          borderRadius: BorderRadius.circular(13.r),
        ),
        child: Row(
          children: [
            Container(
              width: 46.r,
              height: 46.r,
              decoration: BoxDecoration(
                color: AppColors.socialPrimaryAction.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.socialPrimaryAction,
                size: 27,
              ),
            ),
            SizedBox(width: 11.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: foreground,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    extension,
                    style: GoogleFonts.poppins(
                      color: isOwn ? Colors.black54 : Colors.white54,
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              color: isOwn ? Colors.black54 : Colors.white54,
              size: 19.w,
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230.w,
      height: 120.h,
      color: const Color(0xFF111111),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white54),
          SizedBox(height: 5.h),
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}

String _fileNameFromUrl(String source) {
  final uri = Uri.tryParse(source);
  if (uri != null && uri.pathSegments.isNotEmpty) {
    final name = Uri.decodeComponent(uri.pathSegments.last).trim();
    if (name.isNotEmpty) return name;
  }
  return 'Document';
}

class _ChatImage extends StatelessWidget {
  const _ChatImage({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showImagePreview(context),
      child: _buildImage(),
    );
  }

  Widget _buildImage({
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        width: width ?? 230.w,
        height: height ?? 180.h,
        fit: fit,
        errorBuilder: (_, __, ___) => _error(),
      );
    }
    try {
      final encoded = source.startsWith('data:image')
          ? source.substring(source.indexOf(',') + 1)
          : source;
      return Image.memory(
        base64Decode(encoded),
        width: width ?? 230.w,
        height: height ?? 180.h,
        fit: fit,
        errorBuilder: (_, __, ___) => _error(),
      );
    } catch (_) {
      return _error();
    }
  }

  Future<void> _showImagePreview(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 5,
                  child: Center(
                    child: _buildImage(
                      fit: BoxFit.contain,
                      width: MediaQuery.sizeOf(dialogContext).width,
                      height: MediaQuery.sizeOf(dialogContext).height,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8.h,
                left: 8.w,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _error() => Container(
    width: 230.w,
    height: 120.h,
    color: const Color(0xFF111111),
    alignment: Alignment.center,
    child: const Icon(Icons.broken_image_outlined, color: Colors.white54),
  );
}
