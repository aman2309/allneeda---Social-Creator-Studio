import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'social_chat_detail_page.dart';

class SocialGroupInfoArgs {
  const SocialGroupInfoArgs({
    required this.conversationId,
    required this.groupName,
    this.groupAvatar,
    this.participants = const [],
  });

  final int conversationId;
  final String groupName;
  final String? groupAvatar;
  final List<ChatParticipant> participants;
}

class SocialGroupInfoPage extends StatelessWidget {
  const SocialGroupInfoPage({super.key, required this.args});

  final SocialGroupInfoArgs args;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();
    final conversation = provider.conversations
        .where((item) => item.conversationId == args.conversationId)
        .firstOrNull;
    final participants = conversation?.participants.isNotEmpty == true
        ? conversation!.participants
        : args.participants;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _GroupPhoto(
                    image: conversation?.otherUserAvatar ?? args.groupAvatar,
                    participants: participants,
                    size: 104.w,
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    conversation?.otherUserName ?? args.groupName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 21.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showUnavailable(
                      context,
                      'Group editing needs the group-update API.',
                    ),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RoundAction(
                        icon: Icons.person_add_alt_1_outlined,
                        label: 'Add people',
                        onTap: () => _showUnavailable(
                          context,
                          'Adding members needs the group-members API.',
                        ),
                      ),
                      SizedBox(width: 26.w),
                      _RoundAction(
                        icon: Icons.send_outlined,
                        label: 'Share link',
                        onTap: () =>
                            Share.share('Join ${args.groupName} on Allneeda'),
                      ),
                      SizedBox(width: 26.w),
                      _RoundAction(
                        icon: Icons.search,
                        label: 'Search',
                        onTap: () => context.push(
                          AppRoutes.socialMessageDetail,
                          extra: SocialChatDetailArgs(
                            contactName: args.groupName,
                            conversationId: args.conversationId,
                            avatarAsset: args.groupAvatar,
                            isGroup: true,
                            participants: participants,
                            showSearchBar: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32.h),
                  _SettingsCard(
                    muted: conversation?.muted ?? false,
                    pinned: conversation?.isPinned ?? false,
                    onMute: (value) => provider.setConversationMuted(
                      args.conversationId,
                      value,
                    ),
                    onPin: (value) => provider.setConversationPinned(
                      args.conversationId,
                      value,
                    ),
                    onReport: () => provider.reportConversation(
                      args.conversationId,
                      reason: 'Group report',
                    ),
                    onManage: () => _showUnavailable(
                      context,
                      'Group management needs the group-members API.',
                    ),
                  ),
                  SizedBox(height: 14.h),
                  _LeaveGroupTile(
                    onTap: () => _confirmLeave(context, provider),
                  ),
                  SizedBox(height: 26.h),
                ],
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 20.h),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Group members (${participants.length})',
                    style: GoogleFonts.poppins(
                      color: Colors.white60,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  ...participants.map((member) => _MemberTile(member: member)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnavailable(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmLeave(
    BuildContext context,
    ChatProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          'Leave group?',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: Text(
          'You will stop receiving messages from this group.',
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
    if (confirmed != true || !context.mounted) return;
    provider.removeConversationLocally(args.conversationId);
    context.go(AppRoutes.socialMessages);
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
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
      borderRadius: BorderRadius.circular(44.r),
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
            child: Icon(icon, color: Colors.white, size: 27.w),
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

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.muted,
    required this.pinned,
    required this.onMute,
    required this.onPin,
    required this.onReport,
    required this.onManage,
  });

  final bool muted;
  final bool pinned;
  final ValueChanged<bool> onMute;
  final ValueChanged<bool> onPin;
  final VoidCallback onReport;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 22.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _SettingRow(
            icon: Icons.notifications_off_outlined,
            label: 'Mute notifications',
            trailing: Switch(
              value: muted,
              activeTrackColor: const Color(0xFF2DD568),
              onChanged: onMute,
            ),
          ),
          _SettingRow(
            icon: Icons.vertical_align_top,
            label: 'Pin to top',
            trailing: Switch(
              value: pinned,
              activeTrackColor: const Color(0xFF2DD568),
              onChanged: onPin,
            ),
          ),
          _SettingRow(
            icon: Icons.outlined_flag,
            label: 'Report',
            onTap: onReport,
          ),
          _SettingRow(
            icon: Icons.settings_outlined,
            label: 'Manage group',
            onTap: onManage,
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white),
      title: Text(
        label,
        style: GoogleFonts.poppins(color: Colors.white, fontSize: 15.sp),
      ),
      trailing:
          trailing ??
          const Icon(Icons.chevron_right, color: Colors.white, size: 28),
    );
  }
}

class _LeaveGroupTile extends StatelessWidget {
  const _LeaveGroupTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 22.w),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.logout, color: Colors.red),
        title: Text(
          'Leave group',
          style: GoogleFonts.poppins(color: Colors.red, fontSize: 15.sp),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});

  final ChatParticipant member;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          _MemberAvatar(member: member, size: 46.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              member.name,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 15.sp),
            ),
          ),
          if (member.isOwner || member.isAdmin)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Text(
                member.isOwner ? 'Owner' : 'Admin',
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
            )
          else
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
              ),
              child: const Text('Message'),
            ),
        ],
      ),
    );
  }
}

class _GroupPhoto extends StatelessWidget {
  const _GroupPhoto({
    required this.image,
    required this.participants,
    required this.size,
  });

  final String? image;
  final List<ChatParticipant> participants;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = image?.trim() ?? '';
    if (url.isNotEmpty) {
      return ClipOval(
        child: AppCachedNetworkImage(imageUrl: url, width: size, height: size),
      );
    }
    final visible = participants.take(2).toList();
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: visible.isEmpty
            ? const ColoredBox(
                color: Color(0xFF111111),
                child: Icon(Icons.groups, color: Colors.white, size: 44),
              )
            : Row(
                children: visible
                    .map(
                      (member) => Expanded(
                        child: _MemberAvatar(member: member, size: size),
                      ),
                    )
                    .toList(growable: false),
              ),
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.member, required this.size});

  final ChatParticipant member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = member.avatar?.trim() ?? '';
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url.isNotEmpty
            ? AppCachedNetworkImage(imageUrl: url, fit: BoxFit.cover)
            : ColoredBox(
                color: const Color(0xFF111111),
                child: Center(
                  child: Text(
                    member.name.isEmpty ? '?' : member.name[0].toUpperCase(),
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              ),
      ),
    );
  }
}
