import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/app_cached_network_image.dart';
import '../../domain/entities/chat_conversation.dart';

class ForwardSendResult {
  const ForwardSendResult({
    required this.sentCount,
    this.failedRecipients = const [],
  });

  final int sentCount;
  final List<String> failedRecipients;

  bool get hasFailures => failedRecipients.isNotEmpty;
}

typedef ForwardSendCallback =
    Future<ForwardSendResult> Function(
      List<ChatConversation> recipients,
      String accompanyingMessage,
    );

class ForwardMessageSheet extends StatefulWidget {
  const ForwardMessageSheet({
    super.key,
    required this.conversations,
    required this.onSend,
  });

  final List<ChatConversation> conversations;
  final ForwardSendCallback onSend;

  @override
  State<ForwardMessageSheet> createState() => _ForwardMessageSheetState();
}

class _ForwardMessageSheetState extends State<ForwardMessageSheet> {
  static const _sendGradient = LinearGradient(
    colors: [
      Color(0xFF28A8F5),
      Color(0xFFB83FE0),
      AppColors.socialPrimaryAction,
    ],
  );

  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final Set<int> _selectedConversationIds = {};
  bool _isSending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_refresh);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_refresh)
      ..dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<ChatConversation> get _filteredConversations {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.conversations;
    return widget.conversations
        .where(
          (conversation) =>
              conversation.otherUserName.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  List<ChatConversation> get _selectedConversations => widget.conversations
      .where(
        (conversation) =>
            _selectedConversationIds.contains(conversation.conversationId),
      )
      .toList(growable: false);

  void _toggleRecipient(ChatConversation conversation) {
    if (_isSending) return;
    setState(() {
      _error = null;
      if (!_selectedConversationIds.add(conversation.conversationId)) {
        _selectedConversationIds.remove(conversation.conversationId);
      }
    });
  }

  Future<void> _send() async {
    final recipients = _selectedConversations;
    if (recipients.isEmpty || _isSending) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      final result = await widget.onSend(
        recipients,
        _messageController.text.trim(),
      );
      if (!mounted) return;
      if (result.sentCount == 0) {
        setState(() {
          _isSending = false;
          _error = result.failedRecipients.isEmpty
              ? 'Unable to forward this message. Try again.'
              : 'Unable to send to ${result.failedRecipients.join(', ')}.';
        });
        return;
      }
      Navigator.pop(context, result);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = 'Unable to forward this message. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredConversations;
    final hasSelection = _selectedConversationIds.isNotEmpty;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            child: Column(
              children: [
                _buildHeader(context),
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 10.h),
                  child: _ForwardSearchField(controller: _searchController),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No conversations found',
                            style: GoogleFonts.poppins(
                              color: Colors.white54,
                              fontSize: 14.sp,
                            ),
                          ),
                        )
                      : ListView.builder(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 18.h),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final conversation = filtered[index];
                            return _ForwardRecipientTile(
                              conversation: conversation,
                              selected: _selectedConversationIds.contains(
                                conversation.conversationId,
                              ),
                              enabled: !_isSending,
                              onTap: () => _toggleRecipient(conversation),
                            );
                          },
                        ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: hasSelection
                      ? _buildSendArea()
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 82.h,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Send to',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: _isSending ? null : () => Navigator.pop(context),
            icon: Icon(Icons.close, color: Colors.white, size: 29.w),
          ),
        ],
      ),
    );
  }

  Widget _buildSendArea() {
    return Container(
      key: const ValueKey('forward-send-area'),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 18.h),
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _messageController,
              enabled: !_isSending,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 16.sp),
              decoration: InputDecoration(
                hintText: 'Write a message...',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.white54,
                  fontSize: 16.sp,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.only(bottom: 14.h),
              ),
            ),
            if (_error != null) ...[
              Text(
                _error!,
                style: GoogleFonts.poppins(
                  color: Colors.redAccent,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 10.h),
            ],
            SizedBox(
              width: double.infinity,
              height: 54.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: _isSending ? null : _sendGradient,
                  color: _isSending ? Colors.white12 : null,
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: TextButton(
                  onPressed: _isSending ? null : _send,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: _isSending
                      ? SizedBox.square(
                          dimension: 22.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Send',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17.sp,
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
}

class _ForwardSearchField extends StatelessWidget {
  const _ForwardSearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 15.sp),
      decoration: InputDecoration(
        hintText: 'Search people or groups',
        hintStyle: GoogleFonts.poppins(color: Colors.white54, fontSize: 15.sp),
        prefixIcon: Icon(Icons.search, color: Colors.white, size: 28.w),
        filled: true,
        fillColor: const Color(0xFF111111),
        contentPadding: EdgeInsets.symmetric(vertical: 17.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Colors.white24),
        ),
      ),
    );
  }
}

class _ForwardRecipientTile extends StatelessWidget {
  const _ForwardRecipientTile({
    required this.conversation,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final ChatConversation conversation;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: 'Send to ${conversation.otherUserName}',
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox(
          height: 68.h,
          child: Row(
            children: [
              _ForwardAvatar(conversation: conversation, size: 48.w),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  conversation.otherUserName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.socialPrimaryAction
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? AppColors.socialPrimaryAction
                        : Colors.white54,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, color: Colors.black, size: 20.w)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForwardAvatar extends StatelessWidget {
  const _ForwardAvatar({required this.conversation, required this.size});

  final ChatConversation conversation;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = conversation.otherUserAvatar?.trim() ?? '';
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: image.isNotEmpty
            ? AppCachedNetworkImage(imageUrl: image, fit: BoxFit.cover)
            : ColoredBox(
                color: const Color(0xFF242424),
                child: Center(
                  child: conversation.isGroup
                      ? Icon(Icons.groups, color: Colors.white, size: 24.w)
                      : Text(
                          conversation.otherUserName.isEmpty
                              ? '?'
                              : conversation.otherUserName[0].toUpperCase(),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
      ),
    );
  }
}
