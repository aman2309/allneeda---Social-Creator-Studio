import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/utils/professional_profile_wizard_state.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Page for inviting friends to professional profile
class SocialProfessionalProfileInviteFriendsPage extends StatefulWidget {
  const SocialProfessionalProfileInviteFriendsPage({super.key});

  @override
  State<SocialProfessionalProfileInviteFriendsPage> createState() =>
      _SocialProfessionalProfileInviteFriendsPageState();
}

class _SocialProfessionalProfileInviteFriendsPageState
    extends State<SocialProfessionalProfileInviteFriendsPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedFriends = {};

  List<FriendData> _friends = [];
  bool _loadingContacts = true;
  bool _permissionDenied = false;
  String? _contactsError;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadDeviceContacts();
  }

  void _onSearchChanged() => setState(() {});

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  String _contactDisplayName(Contact c) {
    final d = (c.displayName ?? '').trim();
    if (d.isNotEmpty) return d;
    if (c.phones.isNotEmpty) return c.phones.first.number;
    if (c.emails.isNotEmpty) return c.emails.first.address;
    return '';
  }

  Uint8List? _photoBytes(Contact c) {
    final p = c.photo;
    if (p == null) return null;
    return p.fullSize ?? p.thumbnail;
  }

  Future<void> _loadDeviceContacts() async {
    setState(() {
      _loadingContacts = true;
      _contactsError = null;
      _permissionDenied = false;
    });
    try {
      await FlutterContacts.permissions.request(PermissionType.read);
      final allowed = await FlutterContacts.permissions.has(
        PermissionType.read,
      );
      if (!mounted) return;
      if (!allowed) {
        setState(() {
          _loadingContacts = false;
          _permissionDenied = true;
          _friends = [];
        });
        return;
      }

      final contacts = await FlutterContacts.getAll(
        properties: {
          ContactProperty.phone,
          ContactProperty.email,
          ContactProperty.photoThumbnail,
        },
      );

      if (!mounted) return;
      final loc = AppLocalizations.of(context)!;
      final noPhoneLabel =
          loc.translate('socialProfessionalProfileInviteNoPhone') ??
          'No phone or email';

      contacts.sort(
        (a, b) => _contactDisplayName(
          a,
        ).toLowerCase().compareTo(_contactDisplayName(b).toLowerCase()),
      );

      final out = <FriendData>[];
      for (final c in contacts) {
        final id = c.id;
        if (id == null || id.isEmpty) continue;
        final name = _contactDisplayName(c);
        if (name.isEmpty) continue;

        String subtitle;
        if (c.phones.isNotEmpty) {
          subtitle = c.phones.first.number;
        } else if (c.emails.isNotEmpty) {
          subtitle = c.emails.first.address;
        } else {
          subtitle = noPhoneLabel;
        }

        out.add(
          FriendData(
            id: id,
            name: name,
            subtitle: subtitle,
            photoBytes: _photoBytes(c),
            time: '',
          ),
        );
      }

      setState(() {
        _friends = out;
        _loadingContacts = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingContacts = false;
        _contactsError = e.toString();
        _friends = [];
      });
    }
  }

  List<FriendData> get _visibleFriends {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _friends;
    return _friends
        .where(
          (f) =>
              f.name.toLowerCase().contains(q) ||
              f.subtitle.toLowerCase().contains(q),
        )
        .toList();
  }

  void _toggleFriendSelection(String friendId) {
    setState(() {
      if (_selectedFriends.contains(friendId)) {
        _selectedFriends.remove(friendId);
      } else {
        _selectedFriends.add(friendId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfessionalProfileInviteTitle') ??
        'Professional';
    final pageTitle =
        localizations.translate('socialProfessionalProfileInvitePageTitle') ??
        'Invite friends';
    final description =
        localizations.translate('socialProfessionalProfileInviteDescription') ??
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s';
    final searchHint =
        localizations.translate('socialProfessionalProfileInviteSearch') ??
        'Search';
    final nextButtonLabel =
        localizations.translate('socialProfessionalProfileInviteNext') ??
        'Next';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _Header(title: title),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 15.h),
                    // Page title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        pageTitle,
                        style: AppTypography.h5.copyWith(
                          fontSize: 20.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    // Description
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        description,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          color: const Color(0xFFA4A4A4),
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    // Search bar
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: _SearchField(
                        controller: _searchController,
                        hintText: searchHint,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    // Friends list
                    if (_loadingContacts)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.h),
                        child: Center(
                          child: Column(
                            children: [
                              const CircularProgressIndicator(
                                color: AppColors.dashboardPink,
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                localizations.translate(
                                      'socialProfessionalProfileInviteContactsLoading',
                                    ) ??
                                    'Loading contacts…',
                                style: AppTypography.bodySmall.copyWith(
                                  color: const Color(0xFF6A6C6B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_contactsError != null)
                      _ContactsMessageBlock(
                        message: _contactsError!,
                        actionLabel:
                            localizations.translate(
                              'socialProfessionalProfileInviteRetry',
                            ) ??
                            'Try again',
                        onAction: _loadDeviceContacts,
                      )
                    else if (_permissionDenied)
                      _ContactsMessageBlock(
                        message:
                            localizations.translate(
                              'socialProfessionalProfileInviteContactsDenied',
                            ) ??
                            'Contacts access is needed to show people from your address book.',
                        actionLabel:
                            localizations.translate(
                              'socialProfessionalProfileInviteOpenSettings',
                            ) ??
                            'Open settings',
                        onAction: () =>
                            FlutterContacts.permissions.openSettings(),
                        secondaryLabel:
                            localizations.translate(
                              'socialProfessionalProfileInviteRetry',
                            ) ??
                            'Try again',
                        onSecondary: _loadDeviceContacts,
                      )
                    else if (_visibleFriends.isEmpty)
                      _ContactsMessageBlock(
                        message:
                            localizations.translate(
                              'socialProfessionalProfileInviteContactsEmpty',
                            ) ??
                            'No contacts found.',
                      )
                    else
                      _FriendsList(
                        friends: _visibleFriends,
                        selectedFriends: _selectedFriends,
                        onFriendTap: _toggleFriendSelection,
                      ),
                  ],
                ),
              ),
            ),
            // Next button - fixed at bottom
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 40.h),
              child: GestureDetector(
                onTap: () {
                  final wizard = ProfessionalProfileWizardState.instance;
                  // Server expects platform user IDs; address book IDs are stored separately.
                  wizard.inviteFriendsIds = [];
                  wizard.inviteDeviceContactIds = _selectedFriends.toList();
                  context.push(
                    AppRoutes.socialProfessionalProfileNotifications,
                  );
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
                  alignment: Alignment.center,
                  child: Text(
                    nextButtonLabel,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

class _ContactsMessageBlock extends StatelessWidget {
  const _ContactsMessageBlock({
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: const Color(0xFFA4A4A4),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 16.h),
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.dashboardPink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (secondaryLabel != null && onSecondary != null) ...[
            TextButton(
              onPressed: onSecondary,
              child: Text(
                secondaryLabel!,
                style: AppTypography.bodySmall.copyWith(
                  color: const Color(0xFF6A6C6B),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Friend row model (device contact or legacy mock shape)
class FriendData {
  FriendData({
    required this.id,
    required this.name,
    required this.subtitle,
    this.photoBytes,
    this.time = '',
  });

  final String id;
  final String name;
  final String subtitle;
  final Uint8List? photoBytes;
  final String time;
}

/// Header widget with back button and title
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Search field widget
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.hintText});

  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Stack(
        children: [
          TextField(
            controller: controller,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              color: const Color(0xFF696969),
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                color: const Color(0xFF696969),
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.only(
                left: 23.w,
                right: 50.w,
                top: 13.h,
                bottom: 13.h,
              ),
            ),
          ),
          // Search icon on the right
          Positioned(
            right: 14.w,
            top: 14.h,
            child: Icon(Icons.search, size: 24.w, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Friends list widget
class _FriendsList extends StatelessWidget {
  const _FriendsList({
    required this.friends,
    required this.selectedFriends,
    required this.onFriendTap,
  });

  final List<FriendData> friends;
  final Set<String> selectedFriends;
  final ValueChanged<String> onFriendTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: friends.length,
        separatorBuilder: (_, __) => Column(
          children: [
            SizedBox(height: 14.h),
            _Divider(),
            SizedBox(height: 14.h),
          ],
        ),
        itemBuilder: (context, i) {
          final friend = friends[i];
          return _FriendItem(
            friend: friend,
            isSelected: selectedFriends.contains(friend.id),
            onTap: () => onFriendTap(friend.id),
          );
        },
      ),
    );
  }
}

/// Friend item widget
class _FriendItem extends StatelessWidget {
  const _FriendItem({
    required this.friend,
    required this.isSelected,
    required this.onTap,
  });

  final FriendData friend;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = friend.photoBytes != null && friend.photoBytes!.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile image
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2A2A2A),
            image: hasPhoto
                ? DecorationImage(
                    image: MemoryImage(friend.photoBytes!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: !hasPhoto
              ? Icon(
                  Icons.person,
                  size: 30.w,
                  color: Colors.white.withValues(alpha: 0.3),
                )
              : null,
        ),
        SizedBox(width: 12.w),
        // Name and subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                friend.name,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                friend.subtitle,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 9.sp,
                  color: const Color(0xFF6A6C6B),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        // Time and checkbox
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (friend.time.isNotEmpty) ...[
              Text(
                friend.time,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: const Color(0xFF6A6C6B),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10.h),
            ],
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: 18.w,
                height: 18.w,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.dashboardPink
                      : Colors.transparent,
                  border: Border.all(
                    color: AppColors.dashboardPink,
                    width: 1.w,
                  ),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: isSelected
                    ? Icon(Icons.check, size: 12.w, color: Colors.white)
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Divider widget
class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ),
      ),
    );
  }
}
