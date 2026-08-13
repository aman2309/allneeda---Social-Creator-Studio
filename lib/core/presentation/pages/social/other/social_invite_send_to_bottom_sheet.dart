import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../features/referral/domain/entities/referral_contact.dart';
import '../../../../../features/referral/presentation/providers/referral_provider.dart';
import '../../../../widgets/app_cached_network_image.dart';
import '../../../../widgets/bottom_sheets/share_reel_bottom_sheet.dart';
import 'social_invite_refer_success_dialog.dart';

class SocialInviteSendToBottomSheet extends StatefulWidget {
  const SocialInviteSendToBottomSheet({
    super.key,
    required this.shareText,
    this.realPostId,
    this.thumbnailUrl,
    this.title,
  });

  final String shareText;
  final int? realPostId;
  final String? thumbnailUrl;
  final String? title;

  @override
  State<SocialInviteSendToBottomSheet> createState() =>
      _SocialInviteSendToBottomSheetState();
}

class _SocialInviteSendToBottomSheetState
    extends State<SocialInviteSendToBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedUserIds = {};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ReferralProvider>();
      if (provider.screenData == null) {
        provider.loadScreen();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ReferralContact> _filterContacts(List<ReferralContact> contacts) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return contacts;
    return contacts.where((contact) {
      final phone = '${contact.countryCode}${contact.phoneNo}'.toLowerCase();
      return contact.name.toLowerCase().contains(query) ||
          contact.phoneNo.contains(query) ||
          phone.contains(query);
    }).toList();
  }

  void _toggleContactSelection(int userId) {
    setState(() {
      if (_selectedUserIds.contains(userId)) {
        _selectedUserIds.remove(userId);
      } else {
        _selectedUserIds.add(userId);
      }
    });
  }

  Future<void> _handleSendNow(ReferralProvider provider) async {
    if (_selectedUserIds.isEmpty || provider.isSendingInvite) return;

    final success = await provider.sendInvite(
      recipientUserIds: _selectedUserIds.toList(),
      message: provider.shareInfo?.shareMessage,
    );

    if (!mounted) return;
    if (!success) return;

    final navigator = Navigator.of(context);
    navigator.pop();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        Future.delayed(const Duration(seconds: 3), () {
          if (Navigator.of(dialogContext).canPop()) {
            Navigator.of(dialogContext).pop();
          }
        });
        return const SocialInviteReferSuccessDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReferralProvider>(
      builder: (context, provider, _) {
        final sendTo = provider.screenData?.sendToSheet;
        final frequent = _filterContacts(provider.frequentlyContacted);
        final all = _filterContacts(provider.allContacts);

        return Container(
          height: 1.sh * 0.9,
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
          ),
          child: Column(
            children: [
              _Header(title: sendTo?.title ?? 'Send to'),
              Expanded(
                child: provider.isLoadingScreen && provider.screenData == null
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 20.h),
                            _ShareLinkButton(
                              label:
                                  sendTo?.shareLinkButtonText ?? 'SHARE LINK',
                              shareText: widget.shareText,
                              realPostId: widget.realPostId,
                              thumbnailUrl: widget.thumbnailUrl,
                              title: widget.title,
                              referralShareMessage:
                                  provider.shareInfo?.shareMessage,
                            ),
                            SizedBox(height: 10.h),
                            _SearchField(
                              controller: _searchController,
                              hint:
                                  sendTo?.searchPlaceholder ??
                                  'Search Name or Number',
                            ),
                            SizedBox(height: 20.h),
                            if (frequent.isNotEmpty) ...[
                              _SectionTitle(
                                title:
                                    sendTo?.frequentlyContactedTitle ??
                                    'Frequently Contacted',
                              ),
                              SizedBox(height: 10.h),
                              _ContactList(
                                contacts: frequent,
                                selectedUserIds: _selectedUserIds,
                                onContactTap: _toggleContactSelection,
                              ),
                              SizedBox(height: 20.h),
                            ],
                            _SectionTitle(
                              title: sendTo?.allContactsTitle ?? 'All Contacts',
                            ),
                            SizedBox(height: 10.h),
                            _ContactList(
                              contacts: all,
                              selectedUserIds: _selectedUserIds,
                              onContactTap: _toggleContactSelection,
                            ),
                            SizedBox(height: 100.h),
                          ],
                        ),
                      ),
              ),
              _SendNowButton(
                label: sendTo?.sendButtonText ?? 'SEND NOW',
                isLoading: provider.isSendingInvite,
                onTap: _selectedUserIds.isEmpty
                    ? null
                    : () => _handleSendNow(provider),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 33.h, 20.w, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.close, size: 18.w, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            height: 1.h,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShareLinkButton extends StatelessWidget {
  const _ShareLinkButton({
    required this.label,
    required this.shareText,
    this.realPostId,
    this.thumbnailUrl,
    this.title,
    this.referralShareMessage,
  });

  final String label;
  final String shareText;
  final int? realPostId;
  final String? thumbnailUrl;
  final String? title;
  final String? referralShareMessage;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (realPostId != null) {
          await ShareReelBottomSheet.show(
            context,
            shareText: shareText,
            realPostId: realPostId,
            thumbnailUrl: thumbnailUrl,
            title: title ?? 'Social Post',
          );
          return;
        }
        final message = referralShareMessage ?? shareText;
        if (message.isNotEmpty) {
          await Share.share(message);
        }
      },
      child: Container(
        height: 61.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(1.w),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(7.r),
            ),
            child: Row(
              children: [
                SizedBox(width: 20.w),
                Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Icon(
                    Icons.file_upload_outlined,
                    size: 20.w,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 13.w),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                  ).createShader(bounds),
                  child: Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(1.w),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: TextField(
            controller: controller,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6A6C6B),
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 12.w, right: 8.w),
                child: Icon(
                  Icons.search,
                  size: 22.w,
                  color: const Color(0xFFFF9557),
                ),
              ),
              prefixIconConstraints: BoxConstraints(
                minWidth: 40.w,
                minHeight: 40.h,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 12.h,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
  }
}

class _ContactList extends StatelessWidget {
  const _ContactList({
    required this.contacts,
    required this.selectedUserIds,
    required this.onContactTap,
  });

  final List<ReferralContact> contacts;
  final Set<int> selectedUserIds;
  final ValueChanged<int> onContactTap;

  @override
  Widget build(BuildContext context) {
    if (contacts.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          'No contacts found',
          style: GoogleFonts.inter(fontSize: 13.sp, color: Colors.white54),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(1.w),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(7.r),
          ),
          child: Column(
            children: contacts.map((contact) {
              final isSelected = selectedUserIds.contains(contact.userId);
              return _ContactItem(
                contact: contact,
                isSelected: isSelected,
                onTap: () => onContactTap(contact.userId),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  const _ContactItem({
    required this.contact,
    required this.isSelected,
    required this.onTap,
  });

  final ReferralContact contact;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 13.h),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: contact.image.startsWith('http')
                    ? AppCachedNetworkImage(
                        imageUrl: contact.image,
                        fit: BoxFit.cover,
                        width: 40.w,
                        height: 40.w,
                      )
                    : Container(
                        color: Colors.grey,
                        child: Icon(
                          Icons.person,
                          size: 24.w,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: isSelected
                  ? ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      ).createShader(bounds),
                      child: Text(
                        contact.name,
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : Text(
                      contact.name,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
            isSelected
                ? Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, size: 18.w, color: Colors.white),
                  )
                : Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 2.w,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _SendNowButton extends StatelessWidget {
  const _SendNowButton({
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 26.h),
      decoration: const BoxDecoration(color: Color(0xFF111111)),
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: Container(
            width: double.infinity,
            height: 50.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
