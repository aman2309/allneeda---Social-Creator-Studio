import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:provider/provider.dart';

class SocialForwardPage extends StatefulWidget {
  const SocialForwardPage({super.key, required this.messageToForward});

  final String messageToForward;

  @override
  State<SocialForwardPage> createState() => _SocialForwardPageState();
}

class _SocialForwardPageState extends State<SocialForwardPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final Set<int> _selectedConversationIds = {};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();
    final query = _searchController.text.trim().toLowerCase();
    final conversations = provider.conversations.where((c) {
      return query.isEmpty || c.otherUserName.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearch(),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  final conversation = conversations[index];
                  final isSelected = _selectedConversationIds.contains(
                    conversation.conversationId,
                  );
                  return _RecipientTile(
                    conversation: conversation,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedConversationIds.remove(
                            conversation.conversationId,
                          );
                        } else {
                          _selectedConversationIds.add(
                            conversation.conversationId,
                          );
                        }
                      });
                    },
                  );
                },
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Send to',
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.sora(color: Colors.white, fontSize: 14.sp),
        decoration: InputDecoration(
          hintText: 'Search for business',
          hintStyle: GoogleFonts.sora(color: Colors.white38),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          filled: true,
          fillColor: const Color(0xFF111111),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _messageController,
            style: GoogleFonts.sora(color: Colors.white, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'Write a message...',
              hintStyle: GoogleFonts.sora(color: Colors.white38),
              border: InputBorder.none,
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF32A9FF), Color(0xFFFF126F)],
                ),
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: ElevatedButton(
                onPressed: _selectedConversationIds.isEmpty ? null : _send,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                ),
                child: Text(
                  'Send',
                  style: GoogleFonts.sora(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _send() {
    // Implement forwarding logic
    context.pop();
  }
}

class _RecipientTile extends StatelessWidget {
  const _RecipientTile({
    required this.conversation,
    required this.isSelected,
    required this.onTap,
  });

  final ChatConversation conversation;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
      leading: ClipOval(
        child: SizedBox.square(
          dimension: 48.w,
          child: conversation.otherUserAvatar != null
              ? AppCachedNetworkImage(
                  imageUrl: conversation.otherUserAvatar!,
                  fit: BoxFit.cover,
                )
              : Container(color: Colors.white12),
        ),
      ),
      title: Text(
        conversation.otherUserName,
        style: GoogleFonts.sora(color: Colors.white, fontSize: 15.sp),
      ),
      trailing: Container(
        width: 24.w,
        height: 24.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white54),
          color: isSelected ? Colors.white : Colors.transparent,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: Colors.black, size: 16)
            : null,
      ),
    );
  }
}
