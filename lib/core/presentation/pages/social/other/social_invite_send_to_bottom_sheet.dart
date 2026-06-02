import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../navigation/app_routes.dart';
import '../chat/social_chat_detail_page.dart';
import 'social_invite_refer_success_dialog.dart';


import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/share_reel_bottom_sheet.dart';

class SocialInviteSendToBottomSheet extends StatefulWidget {
  // const SocialInviteSendToBottomSheet({super.key});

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
  final Set<String> _selectedContacts = {};

  // Mock data - in a real app, this would come from a provider/state
  final List<ContactData> _frequentlyContacted = [
    ContactData(
      id: '1',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    ContactData(
      id: '2',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    ContactData(
      id: '3',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
    ),
    ContactData(
      id: '4',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
    ),
  ];

  final List<ContactData> _allContacts = [
    ContactData(
      id: '5',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
      isSelected: true,
    ),
    ContactData(
      id: '6',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
      isSelected: true,
    ),
    ContactData(
      id: '7',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
      isSelected: true,
    ),
    ContactData(
      id: '8',
      name: 'John Smith',
      avatar: 'assets/images/profile/profile_abhishek_raj.png',
      isSelected: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize selected contacts
    for (var contact in _allContacts) {
      if (contact.isSelected) {
        _selectedContacts.add(contact.id);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleContactSelection(String contactId) {
    setState(() {
      if (_selectedContacts.contains(contactId)) {
        _selectedContacts.remove(contactId);
      } else {
        _selectedContacts.add(contactId);
      }
    });
  }

  void _handleSendNow() {
    // Close bottom sheet first
    Navigator.of(context).pop();

    // Show success dialog for 3 seconds
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        // Close dialog after 3 seconds and navigate to SocialChatDetailPage
        Future.delayed(const Duration(seconds: 3), () {
          if (Navigator.of(dialogContext).canPop()) {
            Navigator.of(dialogContext).pop(); // Close dialog
          }
          // Navigate to SocialChatDetailPage
          context.push(
            AppRoutes.socialMessageDetail,
            extra: SocialChatDetailArgs(
              contactName: 'John Smith',
              isOnline: true,
            ),
          );
        });
        return const SocialInviteReferSuccessDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.sh * 0.9,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      child: Column(
        children: [
          _Header(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  // _ShareLinkButton(),
                  _ShareLinkButton(
                    shareText: widget.shareText,
                    realPostId: widget.realPostId,
                    thumbnailUrl: widget.thumbnailUrl,
                    title: widget.title,
                  ),
                  SizedBox(height: 10.h),
                  _SearchField(controller: _searchController),
                  SizedBox(height: 20.h),
                  _SectionTitle(title: 'Frequently Contacted'),
                  SizedBox(height: 10.h),
                  _ContactList(
                    contacts: _frequentlyContacted,
                    selectedContacts: _selectedContacts,
                    onContactTap: _toggleContactSelection,
                  ),
                  SizedBox(height: 20.h),
                  _SectionTitle(title: 'All Contacts'),
                  SizedBox(height: 10.h),
                  _ContactList(
                    contacts: _allContacts,
                    selectedContacts: _selectedContacts,
                    onContactTap: _toggleContactSelection,
                  ),
                  SizedBox(height: 100.h), // Space for bottom button
                ],
              ),
            ),
          ),
          _SendNowButton(onTap: _handleSendNow),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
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
                'Send to',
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
        // Gradient separator line
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            height: 1.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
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
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await ShareReelBottomSheet.show(
          context,
          shareText: shareText,
          realPostId: realPostId,
          thumbnailUrl: thumbnailUrl,
          title: title ?? 'Social Post',
        );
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
                  child: Icon(Icons.file_upload_outlined, size: 20.w, color: Colors.white),
                ),
                // Icon(Icons.file_upload_outlined, size: 20.w,color: Color(0xFFFF467E), ),

                SizedBox(width: 13.w),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                  ).createShader(bounds),
                  child: Text(
                    'SHARE LINK',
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
  const _SearchField({required this.controller});

  final TextEditingController controller;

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
              color: const Color(0xFF6A6C6B),
            ),
            decoration: InputDecoration(
              hintText: 'Search Name or Number',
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
    required this.selectedContacts,
    required this.onContactTap,
  });

  final List<ContactData> contacts;
  final Set<String> selectedContacts;
  final ValueChanged<String> onContactTap;

  @override
  Widget build(BuildContext context) {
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
            children: [
              ...contacts.map((contact) {
                final isSelected = selectedContacts.contains(contact.id);
                return _ContactItem(
                  contact: contact,
                  isSelected: isSelected,
                  onTap: () => onContactTap(contact.id),
                );
              }),
            ],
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

  final ContactData contact;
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
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: Image.asset(
                  contact.avatar,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey,
                      child: Icon(
                        Icons.person,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    );
                  },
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
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(2.w),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.transparent,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 18.w,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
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
  const _SendNowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 26.h),
      decoration: BoxDecoration(color: const Color(0xFF111111)),
      child: GestureDetector(
        onTap: onTap,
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
            child: Text(
              'SEND NOW',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ContactData {
  const ContactData({
    required this.id,
    required this.name,
    required this.avatar,
    this.isSelected = false,
  });

  final String id;
  final String name;
  final String avatar;
  final bool isSelected;
}
