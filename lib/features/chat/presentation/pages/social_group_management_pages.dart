import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/app_cached_network_image.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../file_upload/domain/usecases/upload_file.dart';
import '../../domain/entities/chat_conversation.dart';
import '../providers/chat_provider.dart';

class SocialGroupManagementArgs {
  const SocialGroupManagementArgs({
    required this.conversationId,
    required this.groupName,
    this.groupAvatar,
    this.description = '',
    this.participants = const [],
    this.canEditInfo = false,
    this.canSendMessages = true,
    this.canAddMembers = true,
    this.requireAdminApproval = false,
    this.allowLinkInvites = true,
  });

  final int conversationId;
  final String groupName;
  final String? groupAvatar;
  final String description;
  final List<ChatParticipant> participants;
  final bool canEditInfo;
  final bool canSendMessages;
  final bool canAddMembers;
  final bool requireAdminApproval;
  final bool allowLinkInvites;
}

class SocialGroupEditResult {
  const SocialGroupEditResult({
    required this.name,
    required this.description,
    this.localAvatarPath,
  });

  final String name;
  final String description;
  final String? localAvatarPath;
}

class SocialEditGroupInfoPage extends StatefulWidget {
  const SocialEditGroupInfoPage({super.key, required this.args});

  final SocialGroupManagementArgs args;

  @override
  State<SocialEditGroupInfoPage> createState() =>
      _SocialEditGroupInfoPageState();
}

class _SocialEditGroupInfoPageState extends State<SocialEditGroupInfoPage> {
  final _picker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  String? _localAvatarPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.args.groupName);
    _descriptionController = TextEditingController(
      text: widget.args.description,
    );
  }

  Future<void> _changePhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null && mounted) {
      setState(() => _localAvatarPath = image.path);
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a group name.')));
      return;
    }

    final provider = context.read<ChatProvider>();
    String? avatarUrl;

    if (_localAvatarPath != null) {
      final uploadResult = await di.sl<UploadFile>()(_localAvatarPath!);
      uploadResult.fold((failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message ?? 'Photo upload failed')),
        );
      }, (file) => avatarUrl = file.url);
      if (avatarUrl == null && mounted) return;
    }

    final success = await provider.updateGroupInfo(
      conversationId: widget.args.conversationId,
      name: name,
      description: description,
      avatarUrl: avatarUrl,
    );

    if (!mounted) return;
    if (success) {
      context.pop(
        SocialGroupEditResult(
          name: name,
          description: description,
          localAvatarPath: _localAvatarPath,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error?.message ?? 'Failed to update group'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 32.h),
          children: [
            SizedBox(
              height: 58.h,
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Edit group info',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _save,
                    child: Text(
                      'Save',
                      style: GoogleFonts.poppins(
                        color: AppColors.socialPrimaryAction,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 34.h),
            Center(
              child: _GroupAvatar(
                name: widget.args.groupName,
                networkImage: widget.args.groupAvatar,
                localImage: _localAvatarPath,
                participants: widget.args.participants,
                size: 98.w,
              ),
            ),
            SizedBox(height: 10.h),
            Center(
              child: TextButton(
                onPressed: _changePhoto,
                child: Text(
                  'Change photo',
                  style: GoogleFonts.poppins(
                    color: AppColors.socialPrimaryAction,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 22.h),
            _FieldLabel('Name'),
            SizedBox(height: 10.h),
            _GroupTextField(
              controller: _nameController,
              hint: 'Enter group name here',
            ),
            SizedBox(height: 22.h),
            _FieldLabel('Description'),
            SizedBox(height: 10.h),
            _GroupTextField(
              controller: _descriptionController,
              hint: 'Write something about your group...',
              maxLines: 7,
            ),
          ],
        ),
      ),
    );
  }
}

class SocialManageGroupPage extends StatefulWidget {
  const SocialManageGroupPage({super.key, required this.args});

  final SocialGroupManagementArgs args;

  @override
  State<SocialManageGroupPage> createState() => _SocialManageGroupPageState();
}

class _SocialManageGroupPageState extends State<SocialManageGroupPage> {
  List<ChatParticipant> get _admins => widget.args.participants
      .where((participant) => participant.isAdmin && !participant.isOwner)
      .toList(growable: false);

  Future<void> _openManageAdmins() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SocialManageAdminsPage(participants: widget.args.participants),
      ),
    );
  }

  Future<void> _transferOwnership() async {
    final selected = await Navigator.push<List<ChatParticipant>>(
      context,
      MaterialPageRoute(
        builder: (_) => SocialGroupMemberSelectorPage(
          title: 'Transfer ownership',
          actionLabel: 'Transfer',
          participants: widget.args.participants
              .where((participant) => !participant.isOwner)
              .toList(growable: false),
          maximumSelection: 1,
        ),
      ),
    );
    if (selected == null || selected.isEmpty || !mounted) return;
    final success = await context.read<ChatProvider>().transferOwnership(
      conversationId: widget.args.conversationId,
      newOwnerId: selected.first.userId,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ownership transferred.')));
    }
  }

  Future<void> removeMembers() async {
    final selected = await Navigator.push<List<ChatParticipant>>(
      context,
      MaterialPageRoute(
        builder: (_) => SocialGroupMemberSelectorPage(
          title: 'Remove members',
          actionLabel: 'Remove',
          destructive: true,
          participants: widget.args.participants
              .where((participant) => !participant.isOwner)
              .toList(growable: false),
        ),
      ),
    );
    if (selected == null || selected.isEmpty || !mounted) return;
    showDependencyMessage(
      'Removing ${selected.length} member${selected.length == 1 ? '' : 's'} '
      'is ready for the group-members API.',
    );
  }

  Future<void> deleteGroup() async {
    final confirmed = await showDeleteGroupDialog(context);
    if (confirmed != true || !mounted) return;
    final success = await context.read<ChatProvider>().deleteConversation(
      widget.args.conversationId,
    );
    if (success && mounted) {
      context.go('${AppRoutes.socialNavigation}?index=1');
    }
  }

  void showDependencyMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const _GroupPageHeader(title: 'Manage group'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 30.h),
                children: [
                  _ManageActionsCard(
                    children: [
                      _ManageActionRow(
                        label: 'Edit group info',
                        onTap: () => context.push(
                          AppRoutes.socialEditGroupInfo,
                          extra: SocialGroupManagementArgs(
                            conversationId: widget.args.conversationId,
                            groupName: widget.args.groupName,
                            groupAvatar: widget.args.groupAvatar,
                            description: widget.args.description,
                            participants: widget.args.participants,
                            canEditInfo: widget.args.canEditInfo,
                            canSendMessages: widget.args.canSendMessages,
                            canAddMembers: widget.args.canAddMembers,
                            requireAdminApproval:
                                widget.args.requireAdminApproval,
                            allowLinkInvites: widget.args.allowLinkInvites,
                          ),
                        ),
                      ),
                      _ManageActionRow(
                        label: 'Group permissions',
                        onTap: () => context.push(
                          AppRoutes.socialGroupPermissions,
                          extra: widget.args,
                        ),
                      ),
                      _ManageActionRow(
                        label: 'Manage admins (${_admins.length}/5)',
                        onTap: _openManageAdmins,
                      ),
                      _ManageActionRow(
                        label: 'Transfer ownership',
                        onTap: _transferOwnership,
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  _ManageActionsCard(
                    children: [
                      _ManageActionRow(
                        label: 'Group members',
                        onTap: () => context.push(
                          AppRoutes.socialGroupMembers,
                          extra: widget.args,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  _ManageActionsCard(
                    children: [
                      _ManageActionRow(
                        label: 'Delete group',
                        icon: Icons.delete_outline,
                        color: const Color(0xFFFF453A),
                        centered: true,
                        onTap: deleteGroup,
                      ),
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

class SocialGroupPermissionsPage extends StatefulWidget {
  const SocialGroupPermissionsPage({super.key, required this.args});

  final SocialGroupManagementArgs args;

  @override
  State<SocialGroupPermissionsPage> createState() =>
      _SocialGroupPermissionsPageState();
}

class _SocialGroupPermissionsPageState
    extends State<SocialGroupPermissionsPage> {
  late bool _editGroupInfo;
  late bool _sendMessages;
  late bool _addMembers;
  late bool _requireApproval;
  late bool _allowLinkInvites;

  @override
  void initState() {
    super.initState();
    _editGroupInfo = widget.args.canEditInfo;
    _sendMessages = widget.args.canSendMessages;
    _addMembers = widget.args.canAddMembers;
    _requireApproval = widget.args.requireAdminApproval;
    _allowLinkInvites = widget.args.allowLinkInvites;
  }

  Future<void> _update(String field, bool value) async {
    setState(() {
      if (field == 'editInfo') _editGroupInfo = value;
      if (field == 'sendMessages') _sendMessages = value;
      if (field == 'addMembers') _addMembers = value;
      if (field == 'requireApproval') _requireApproval = value;
      if (field == 'allowLinkInvites') _allowLinkInvites = value;
    });

    final provider = context.read<ChatProvider>();
    final success = await provider.updateGroupSettings(
      conversationId: widget.args.conversationId,
      canEditInfo: _editGroupInfo,
      canSendMessages: _sendMessages,
      canAddMembers: _addMembers,
      requireAdminApproval: _requireApproval,
      allowLinkInvites: _allowLinkInvites,
    );

    if (!mounted) return;
    if (!success) {
      setState(() {
        if (field == 'editInfo') _editGroupInfo = !value;
        if (field == 'sendMessages') _sendMessages = !value;
        if (field == 'addMembers') _addMembers = !value;
        if (field == 'requireApproval') _requireApproval = !value;
        if (field == 'allowLinkInvites') _allowLinkInvites = !value;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error?.message ?? 'Failed to update settings'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const _GroupPageHeader(title: 'Group permissions'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 30.h),
                children: [
                  Text(
                    'What can members do?',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _ManageSwitchCard(
                    title: 'Edit group info',
                    subtitle: 'Name, photo, and description',
                    value: _editGroupInfo,
                    onChanged: (value) => _update('editInfo', value),
                  ),
                  SizedBox(height: 12.h),
                  _ManageSwitchCard(
                    title: 'Send messages',
                    value: _sendMessages,
                    onChanged: (value) => _update('sendMessages', value),
                  ),
                  SizedBox(height: 12.h),
                  _ManageSwitchCard(
                    title: 'Add members',
                    value: _addMembers,
                    onChanged: (value) => _update('addMembers', value),
                  ),
                  SizedBox(height: 12.h),
                  _ManageSwitchCard(
                    title: 'Allow link invites',
                    value: _allowLinkInvites,
                    onChanged: (value) => _update('allowLinkInvites', value),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Admin approval',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _ManageSwitchCard(
                    title: 'Approve new members',
                    subtitle: 'Require admin approval to join',
                    value: _requireApproval,
                    onChanged: (value) => _update('requireApproval', value),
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

class SocialGroupMembersPage extends StatefulWidget {
  const SocialGroupMembersPage({super.key, required this.args});

  final SocialGroupManagementArgs args;

  @override
  State<SocialGroupMembersPage> createState() => _SocialGroupMembersPageState();
}

class _SocialGroupMembersPageState extends State<SocialGroupMembersPage> {
  final _searchController = TextEditingController();

  List<ChatParticipant> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.args.participants;
    return widget.args.participants
        .where((p) => p.name.toLowerCase().contains(query))
        .toList();
  }

  void _showMemberActions(ChatParticipant member) {
    if (member.isOwner) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 16.h),
            _MemberActionTile(
              label: member.isAdmin ? 'Dismiss as admin' : 'Make group admin',
              icon: Icons.admin_panel_settings_outlined,
              onTap: () async {
                context.pop();
                final success = await context
                    .read<ChatProvider>()
                    .updateMemberRole(
                      conversationId: widget.args.conversationId,
                      userId: member.userId,
                      role: member.isAdmin ? 'member' : 'admin',
                    );
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        member.isAdmin ? 'Dismissed as admin' : 'Made admin',
                      ),
                    ),
                  );
                }
              },
            ),
            _MemberActionTile(
              label: 'Transfer ownership',
              icon: Icons.swap_horiz,
              onTap: () {
                context.pop();
                _confirmTransfer(member);
              },
            ),
            _MemberActionTile(
              label: 'Remove from group',
              icon: Icons.person_remove_outlined,
              color: const Color(0xFFFF453A),
              onTap: () {
                context.pop();
                _confirmRemove(member);
              },
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  void _confirmTransfer(ChatParticipant member) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(22.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Transfer ownership?',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Are you sure you want to transfer ownership to ${member.name}? '
                'You will no longer be the group owner.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        final provider = context.read<ChatProvider>();
                        final success = await provider.transferOwnership(
                          conversationId: widget.args.conversationId,
                          newOwnerId: member.userId,
                        );
                        if (!context.mounted) return;
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ownership transferred.'),
                            ),
                          );
                          // Optionally navigate back or refresh
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                provider.error?.message ??
                                    'Failed to transfer ownership',
                              ),
                            ),
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.socialPrimaryAction,
                      ),
                      child: const Text('Transfer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmRemove(ChatParticipant member) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(22.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Remove member?',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Remove ${member.name} from the group?',
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        context.pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${member.name} removed.')),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF453A),
                      ),
                      child: const Text('Remove'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const _GroupPageHeader(title: 'Group members'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: _GroupSearchField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final member = _filtered[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => _showMemberActions(member),
                    leading: _ParticipantAvatar(
                      participant: member,
                      size: 48.w,
                    ),
                    title: Text(
                      member.name,
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                    subtitle: member.isOwner || member.isAdmin
                        ? Text(
                            member.isOwner ? 'Owner' : 'Admin',
                            style: GoogleFonts.poppins(
                              color: AppColors.dashboardPink,
                              fontSize: 12.sp,
                            ),
                          )
                        : null,
                    trailing: const Icon(
                      Icons.more_horiz,
                      color: Colors.white54,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberActionTile extends StatelessWidget {
  const _MemberActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class SocialManageAdminsPage extends StatefulWidget {
  const SocialManageAdminsPage({super.key, required this.participants});

  final List<ChatParticipant> participants;

  @override
  State<SocialManageAdminsPage> createState() => _SocialManageAdminsPageState();
}

class _SocialManageAdminsPageState extends State<SocialManageAdminsPage> {
  late final List<ChatParticipant> _admins;

  @override
  void initState() {
    super.initState();
    _admins = widget.participants
        .where((participant) => participant.isAdmin && !participant.isOwner)
        .toList();
  }

  Future<void> _addAdmins() async {
    final available = widget.participants
        .where(
          (participant) =>
              !participant.isOwner &&
              !_admins.any((admin) => admin.userId == participant.userId),
        )
        .toList(growable: false);
    final selected = await Navigator.push<List<ChatParticipant>>(
      context,
      MaterialPageRoute(
        builder: (_) => SocialGroupMemberSelectorPage(
          title: 'Select admins',
          actionLabel: 'Add',
          participants: available,
          maximumSelection: 5 - _admins.length,
        ),
      ),
    );
    if (selected == null || selected.isEmpty || !mounted) return;
    setState(() => _admins.addAll(selected));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Admin changes await the group-role API.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const _GroupPageHeader(title: 'Manage admins'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 30.h),
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin rights',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Admins can change the group name, approve join '
                          'requests, delete member messages, and remove members.',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  _ManageActionRow(
                    label: 'Add admin',
                    icon: Icons.add,
                    onTap: _admins.length >= 5 ? () {} : _addAdmins,
                  ),
                  SizedBox(height: 24.h),
                  if (_admins.isNotEmpty) ...[
                    Text(
                      'Group admins',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ..._admins.map(
                      (admin) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: _AdminTile(
                          participant: admin,
                          onRemove: () {
                            setState(
                              () => _admins.removeWhere(
                                (item) => item.userId == admin.userId,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SocialGroupMemberSelectorPage extends StatefulWidget {
  const SocialGroupMemberSelectorPage({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.participants,
    this.maximumSelection,
    this.destructive = false,
  });

  final String title;
  final String actionLabel;
  final List<ChatParticipant> participants;
  final int? maximumSelection;
  final bool destructive;

  @override
  State<SocialGroupMemberSelectorPage> createState() =>
      _SocialGroupMemberSelectorPageState();
}

class _SocialGroupMemberSelectorPageState
    extends State<SocialGroupMemberSelectorPage> {
  final _searchController = TextEditingController();
  final Set<int> _selectedIds = {};

  List<ChatParticipant> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.participants;
    return widget.participants
        .where((participant) => participant.name.toLowerCase().contains(query))
        .toList(growable: false);
  }

  void _toggle(ChatParticipant participant) {
    setState(() {
      if (!_selectedIds.add(participant.userId)) {
        _selectedIds.remove(participant.userId);
      } else {
        final maximum = widget.maximumSelection;
        if (maximum != null && _selectedIds.length > maximum) {
          _selectedIds.remove(participant.userId);
        }
      }
    });
  }

  void _submit() {
    final selected = widget.participants
        .where((participant) => _selectedIds.contains(participant.userId))
        .toList(growable: false);
    context.pop(selected);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countSuffix = widget.maximumSelection == null
        ? ''
        : ' (${_selectedIds.length}/${widget.maximumSelection})';
    final enabled = _selectedIds.isNotEmpty;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _GroupPageHeader(title: widget.title),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
              child: _GroupSearchField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final participant = _filtered[index];
                  return _ParticipantSelectionTile(
                    participant: participant,
                    selected: _selectedIds.contains(participant.userId),
                    onTap: () => _toggle(participant),
                  );
                },
              ),
            ),
            _BottomActionArea(
              label: '${widget.actionLabel}$countSuffix',
              enabled: enabled,
              destructive: widget.destructive,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class SocialGroupMessageSearchPage extends StatefulWidget {
  const SocialGroupMessageSearchPage({
    super.key,
    required this.conversationId,
    required this.groupName,
  });

  final int conversationId;
  final String groupName;

  @override
  State<SocialGroupMessageSearchPage> createState() =>
      _SocialGroupMessageSearchPageState();
}

class _SocialGroupMessageSearchPageState
    extends State<SocialGroupMessageSearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim().toLowerCase();
    final messages =
        context
            .watch<ChatProvider>()
            .getMessagesForConversation(widget.conversationId)
            .where((message) {
              if (query.isEmpty) return false;
              final searchable =
                  '${message.textMessage ?? ''} ${message.emozi ?? ''} '
                          '${message.userName}'
                      .toLowerCase();
              return searchable.contains(query);
            })
            .toList(growable: false)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _GroupPageHeader(title: 'Search ${widget.groupName}'),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 14.h),
              child: _GroupSearchField(
                controller: _controller,
                hint: 'Search messages',
                autofocus: true,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: query.isEmpty
                  ? Center(
                      child: Text(
                        'Search messages in this group',
                        style: GoogleFonts.poppins(color: Colors.white54),
                      ),
                    )
                  : messages.isEmpty
                  ? Center(
                      child: Text(
                        'No messages found',
                        style: GoogleFonts.poppins(color: Colors.white54),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: messages.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: Colors.white12),
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            message.userName,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            message.textMessage ??
                                message.emozi ??
                                message.type,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(color: Colors.white70),
                          ),
                          trailing: Text(
                            DateFormat(
                              'MMM d',
                            ).format(message.createdAt.toLocal()),
                            style: GoogleFonts.poppins(color: Colors.white38),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

enum LeaveGroupDecision { chooseOwner, leave }

Future<LeaveGroupDecision?> showLeaveGroupDialog(
  BuildContext context, {
  required bool isOwner,
}) {
  return showDialog<LeaveGroupDecision>(
    context: context,
    barrierColor: Colors.black54,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: Padding(
        padding: EdgeInsets.all(22.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isOwner ? 'Choose new group owner' : 'Leave this group?',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              isOwner
                  ? 'You can choose a new owner for this group, or one will be '
                        'automatically chosen after you leave the group.'
                  : 'You will stop receiving messages from this group.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white60,
                fontSize: 15.sp,
              ),
            ),
            if (isOwner) ...[
              SizedBox(height: 24.h),
              OutlinedButton(
                onPressed: () => Navigator.pop(
                  dialogContext,
                  LeaveGroupDecision.chooseOwner,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(52.h),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.socialPrimaryAction),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
                child: const Text('Choose group owner'),
              ),
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: Size.fromHeight(52.h),
                      side: const BorderSide(color: Colors.white12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                    ),
                    child: const Text('Keep it'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        Navigator.pop(dialogContext, LeaveGroupDecision.leave),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF453A),
                      minimumSize: Size.fromHeight(52.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                    ),
                    child: const Text('Leave'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool?> showDeleteGroupDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black54,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: Padding(
        padding: EdgeInsets.all(22.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delete_outline,
              color: const Color(0xFFFF453A),
              size: 52.w,
            ),
            SizedBox(height: 18.h),
            Text(
              'Delete this group chat?',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'All members will be removed from the group chat.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white60,
                fontSize: 15.sp,
              ),
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: Size.fromHeight(52.h),
                      side: const BorderSide(color: Colors.white12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                    ),
                    child: const Text('Keep it'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF453A),
                      minimumSize: Size.fromHeight(52.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                    ),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _GroupPageHeader extends StatelessWidget {
  const _GroupPageHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76.h,
      child: Row(
        children: [
          SizedBox(width: 8.w),
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 56.w),
        ],
      ),
    );
  }
}

class _GroupSearchField extends StatelessWidget {
  const _GroupSearchField({
    required this.controller,
    required this.onChanged,
    this.hint = 'Search',
    this.autofocus = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      style: GoogleFonts.poppins(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.white54),
        prefixIcon: const Icon(Icons.search, color: Colors.white),
        filled: true,
        fillColor: const Color(0xFF111111),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.white24),
        ),
      ),
    );
  }
}

class _ParticipantSelectionTile extends StatelessWidget {
  const _ParticipantSelectionTile({
    required this.participant,
    required this.selected,
    required this.onTap,
  });

  final ChatParticipant participant;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 64.h,
        child: Row(
          children: [
            _ParticipantAvatar(participant: participant, size: 48.w),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                participant.name,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16.sp,
                ),
              ),
            ),
            _SelectionCircle(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _SelectionCircle extends StatelessWidget {
  const _SelectionCircle({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26.w,
      height: 26.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.socialPrimaryAction : Colors.transparent,
        border: Border.all(
          color: selected ? AppColors.socialPrimaryAction : Colors.white54,
        ),
      ),
      child: selected
          ? Icon(Icons.check, color: Colors.black, size: 19.w)
          : null,
    );
  }
}

class _BottomActionArea extends StatelessWidget {
  const _BottomActionArea({
    required this.label,
    required this.enabled,
    required this.destructive,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final bool destructive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111111),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: enabled && !destructive
                ? const LinearGradient(
                    colors: [
                      Color(0xFF28A8F5),
                      Color(0xFFB83FE0),
                      AppColors.socialPrimaryAction,
                    ],
                  )
                : null,
            color: enabled
                ? destructive
                      ? const Color(0xFFFF453A)
                      : null
                : const Color(0xFF82878A),
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: TextButton(
            onPressed: enabled ? onPressed : null,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ManageSwitchCard extends StatelessWidget {
  const _ManageSwitchCard({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 10.w, 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 12.sp,
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: const Color(0xFF2DD568),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ManageActionsCard extends StatelessWidget {
  const _ManageActionsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Column(children: children),
    );
  }
}

class _ManageActionRow extends StatelessWidget {
  const _ManageActionRow({
    required this.label,
    required this.onTap,
    this.icon,
    this.color = Colors.white,
    this.centered = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.zero,
        leading: icon == null ? null : Icon(icon, color: color),
        title: Text(
          label,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w600),
        ),
        trailing: centered
            ? null
            : const Icon(Icons.chevron_right, color: Colors.white),
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({required this.participant, required this.onRemove});

  final ChatParticipant participant;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: _ParticipantAvatar(participant: participant, size: 46.w),
      title: Text(
        participant.name,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        'Admin',
        style: GoogleFonts.poppins(color: Colors.white54),
      ),
      trailing: FilledButton(
        onPressed: onRemove,
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF453A)),
        child: const Text('Remove'),
      ),
    );
  }
}

class _ParticipantAvatar extends StatelessWidget {
  const _ParticipantAvatar({required this.participant, required this.size});

  final ChatParticipant participant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = participant.avatar?.trim() ?? '';
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: image.isNotEmpty
            ? AppCachedNetworkImage(imageUrl: image, fit: BoxFit.cover)
            : ColoredBox(
                color: const Color(0xFF242424),
                child: Center(
                  child: Text(
                    participant.name.isEmpty
                        ? '?'
                        : participant.name[0].toUpperCase(),
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              ),
      ),
    );
  }
}

class _GroupAvatar extends StatelessWidget {
  const _GroupAvatar({
    required this.name,
    required this.networkImage,
    required this.localImage,
    required this.participants,
    required this.size,
  });

  final String name;
  final String? networkImage;
  final String? localImage;
  final List<ChatParticipant> participants;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (localImage != null) {
      return ClipOval(
        child: Image.file(
          File(localImage!),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final network = networkImage?.trim() ?? '';
    if (network.isNotEmpty) {
      return ClipOval(
        child: AppCachedNetworkImage(
          imageUrl: network,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final visible = participants.take(2).toList(growable: false);
    if (visible.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: const Color(0xFF242424),
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      );
    }
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: Row(
          children: visible
              .map(
                (participant) => Expanded(
                  child: _ParticipantAvatar(
                    participant: participant,
                    size: size,
                  ),
                ),
              )
              .toList(growable: false),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 17.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _GroupTextField extends StatelessWidget {
  const _GroupTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: maxLines == 1 ? 1 : maxLines,
      maxLines: maxLines,
      style: GoogleFonts.poppins(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF111111),
        contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 17.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Colors.white24),
        ),
      ),
    );
  }
}
