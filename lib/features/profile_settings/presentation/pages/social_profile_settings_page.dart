import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/theme_provider.dart';
import 'package:mr_amani_customer_app/core/services/logout_service.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';

class SocialProfileSettingsPage extends StatefulWidget {
  const SocialProfileSettingsPage({super.key});

  @override
  State<SocialProfileSettingsPage> createState() =>
      _SocialProfileSettingsPageState();
}

class _SocialProfileSettingsPageState extends State<SocialProfileSettingsPage> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    // Load profile data when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadProfileData();
    });
  }

  /// Load profile data from API
  Future<void> _loadProfileData() async {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;

    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    // Load user profile + profile pages (personal / professional)
    await profileProvider.loadProfile();
  }

  void _showComingSoon(BuildContext context) {
    AppSnackbar.showInfo('Coming soon', context: context);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final title =
        localizations.translate('socialProfileSettingsTitle') ?? 'Settings';
    final privacyPolicyLabel =
        localizations.translate('socialProfileSettingsPrivacyPolicy') ??
        'Privacy policy';
    final languageLabel =
        localizations.translate('socialProfileSettingsLanguage') ?? 'Language';
    final helpFeedbackLabel =
        localizations.translate('socialProfileSettingsHelpFeedback') ??
        'Customer support';
    final logoutLabel =
        localizations.translate('socialProfileSettingsLogout') ?? 'Logout';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(title: title),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(21.w, 24.h, 21.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ProfileSummaryRow(),
                    SizedBox(height: 20.h),
                    _SettingsGroup(
                      rows: [
                        _SettingsRow(
                          icon: Icons.edit_rounded,
                          label: 'Edit profile',
                          onTap: () =>
                              context.push(AppRoutes.socialProfileEdit),
                        ),
                        _SettingsRow(
                          icon: Icons.translate,
                          label: languageLabel,
                          onTap: () => _showLanguageSelectionDialog(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _SettingsGroup(
                      rows: [
                        _SettingsRow(
                          icon: Icons.article_outlined,
                          label: 'Terms & conditions',
                          onTap: () => context.push(AppRoutes.termsConditions),
                        ),
                        _SettingsRow(
                          icon: Icons.shield_outlined,
                          label: privacyPolicyLabel,
                          onTap: () => context.push(AppRoutes.privacyPolicy),
                        ),
                        _SettingsRow(
                          icon: Icons.support_agent_outlined,
                          label: helpFeedbackLabel,
                          onTap: () => context.push(AppRoutes.helpSupport),
                        ),
                        _SettingsRow(
                          icon: Icons.download_outlined,
                          label: 'Downloads',
                          onTap: () => context.push(AppRoutes.socialDownloads),
                        ),
                        _SettingsRow(
                          icon: Icons.trending_up_rounded,
                          label: 'Boosted posts',
                          onTap: () => _showComingSoon(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _SettingsGroup(
                      rows: [
                        _SettingsRow(
                          icon: Icons.login_rounded,
                          label: 'Login activity',
                          onTap: () => _showComingSoon(context),
                        ),
                        _SettingsRow(
                          icon: Icons.devices_outlined,
                          label: 'Devices and sessions',
                          onTap: () => _showComingSoon(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _SettingsGroup(rows: [_DarkModeRow()]),
                    SizedBox(height: 16.h),
                    _SettingsGroup(
                      rows: [
                        _SettingsRow(
                          icon: Icons.block_rounded,
                          label: 'Deactivate my account',
                          color: AppColors.cameraRecordGradientStart,
                          onTap: () =>
                              context.push(AppRoutes.socialDeactivateAccount),
                        ),
                        _SettingsRow(
                          icon: Icons.delete_outline_rounded,
                          label: 'Delete my account',
                          color: AppColors.cameraRecordGradientStart,
                          onTap: () =>
                              context.push(AppRoutes.socialDeleteAccount),
                        ),
                        _SettingsRow(
                          icon: Icons.logout_rounded,
                          label: logoutLabel,
                          color: AppColors.cameraRecordGradientStart,
                          onTap: () {
                            LogoutService.logoutAndNavigate(
                              context,
                              clearProviderCaches: () {
                                context
                                    .read<SocialReelProvider>()
                                    .clearCacheOnLogout();
                                context
                                    .read<StoryProvider>()
                                    .clearCacheOnLogout();
                                context
                                    .read<ProfileProvider>()
                                    .clearCacheOnLogout();
                              },
                            );
                          },
                        ),
                      ],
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

  void showDeleteReasonBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Why do you want to delete?",
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              ),
              SizedBox(height: 16.h),

              /// OPTIONS
              ...[
                "Privacy concerns",
                "Too many notifications",
                "Found a better app",
                "Other",
              ].map((reason) {
                return ListTile(
                  title: Text(reason, style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    _showDeactivateSuggestion(context);
                  },
                );
              }),

              SizedBox(height: 10.h),

              /// SKIP BUTTON
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showDeactivateSuggestion(context);
                },
                child: Text("Skip", style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        );
      },
    );
  }

  // void _showDeactivateSuggestion(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (_) {
  //       return AlertDialog(
  //         backgroundColor: const Color(0xFF1C1C1C),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(16),
  //         ),
  //         title: const Text(
  //           "Instead of deleting?",
  //           style: TextStyle(color: Colors.white),
  //         ),
  //         content: const Text(
  //           "You can temporarily deactivate your account instead of permanently deleting it.",
  //           style: TextStyle(color: Colors.white70),
  //         ),
  //         actions: [
  //           TextButton(
  //             // onPressed: () {
  //             //   Navigator.pop(context);
  //             //   context.push(AppRoutes.socialDeactivateAccount);
  //             // },
  //             onPressed: () {
  //               final rootContext = this.context; // 👈 parent state context
  //
  //               Navigator.of(context, rootNavigator: true).pop(); // close dialog safely
  //
  //               Future.microtask(() {
  //                 if (!mounted) return;
  //                 rootContext.push(AppRoutes.socialDeactivateAccount);
  //               });
  //             },
  //             child: const Text("Deactivate"),
  //           ),
  //           ElevatedButton(
  //             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  //             onPressed: () {
  //               Navigator.pop(context);
  //               _showFinalDeleteDialog(context);
  //             },
  //             child: const Text("Delete Anyway"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  void _showDeactivateSuggestion(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Instead of deleting?",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "You can temporarily deactivate your account instead of permanently deleting it.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            /// ✅ DEACTIVATE
            TextButton(
              onPressed: () {
                /// STEP 1: close dialog safely
                Navigator.of(dialogContext, rootNavigator: true).pop();
                context.push(AppRoutes.socialDeactivateAccount);
              },
              child: const Text("Deactivate"),
            ),

            /// ❌ DELETE ANYWAY
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.of(dialogContext, rootNavigator: true).pop();

                Future.delayed(const Duration(milliseconds: 100), () {
                  if (!parentContext.mounted) return;

                  _showFinalDeleteDialog(parentContext);
                });
              },
              child: const Text("Delete Anyway"),
            ),
          ],
        );
      },
    );
  }

  void _showFinalDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Delete Account?",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "This action is permanent and cannot be undone.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);
                await _deleteAccount(); // ✅ same function
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  void showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Delete Account?",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "This action is permanent and cannot be undone. "
            "All your data, posts, and activity will be permanently deleted.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);
                await _deleteAccount();
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  // Future<void> _deleteAccount() async {
  //   try {
  //     final profileProvider = context.read<ProfileProvider>();
  //
  //     /// ---------------- MONGO ID FROM STORAGE ----------------
  //     final mongoId = await TokenStorage.getMongoUserId();
  //
  //     debugPrint("📦 MONGO ID FROM STORAGE: $mongoId");
  //     debugPrint("📦 MONGO ID TYPE: ${mongoId.runtimeType}");
  //
  //     if (mongoId == null || mongoId.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("User ID not found")),
  //       );
  //       return;
  //     }
  //
  //     /// ---------------- LOADER ----------------
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (_) => const Center(child: CircularProgressIndicator()),
  //     );
  //
  //     /// ---------------- API CALL ----------------
  //     await profileProvider.deleteUser(mongoId); // ✅ STRING PASS
  //
  //     debugPrint("✅ ACCOUNT DELETED SUCCESSFULLY");
  //
  //     /// ---------------- CLEAR DATA ----------------
  //     context.read<SocialReelProvider>().clearCacheOnLogout();
  //     context.read<StoryProvider>().clearCacheOnLogout();
  //     context.read<ProfileProvider>().clearCacheOnLogout();
  //
  //     await LogoutService.clearAllOnLogout();
  //
  //     /// ---------------- NAVIGATION ----------------
  //     if (mounted) {
  //       Navigator.pop(context); // close loader
  //       context.go(AppRoutes.login);
  //     }
  //
  //   } catch (e) {
  //     Navigator.pop(context); // close loader
  //
  //     debugPrint("❌ DELETE ERROR: $e");
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Delete failed: ${e.toString()}")),
  //     );
  //   }
  // }

  Future<void> _deleteAccount() async {
    try {
      final profileProvider = context.read<ProfileProvider>();

      /// ---------------- MONGO ID ----------------
      final mongoId = await TokenStorage.getMongoUserId();

      if (mongoId == null || mongoId.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User ID not found")));
        return;
      }

      /// ---------------- LOADER ----------------
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      /// ---------------- API CALL ----------------
      await profileProvider.deleteUser(mongoId);

      debugPrint("✅ ACCOUNT DELETED SUCCESSFULLY");

      if (!mounted) return;

      /// ❗ CLOSE LOADER FIRST
      Navigator.pop(context);

      /// ---------------- SUCCESS TOAST ----------------
      AppSnackbar.showSuccess(
        "Account deleted successfully", // ✅ custom text
        context: context,
      );

      /// ---------------- CLEAR DATA ----------------
      context.read<SocialReelProvider>().clearCacheOnLogout();
      context.read<StoryProvider>().clearCacheOnLogout();
      context.read<ProfileProvider>().clearCacheOnLogout();

      await LogoutService.clearAllOnLogout();

      /// ---------------- DELAY THEN NAVIGATE ----------------
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        context.go(AppRoutes.login);
      }
    } catch (e) {
      Navigator.pop(context); // close loader

      debugPrint("❌ DELETE ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Delete failed: ${e.toString()}")));
    }
  }
}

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
            onTap: () {
              try {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.dashboard);
                }
              } catch (_) {
                context.go(AppRoutes.dashboard);
              }
            },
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
            style: AppTypography.h5.copyWith(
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

/// Compact profile row: avatar + name + a chevron-down button that opens the
/// account switcher bottom sheet (which also offers "create new profile").
class _ProfileSummaryRow extends StatelessWidget {
  const _ProfileSummaryRow();

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final userProfile = profileProvider.userProfile;
        final profileImagePath = profileProvider.profileImagePath;
        final first = userProfile?.firstName.trim() ?? '';
        final last = userProfile?.lastName.trim() ?? '';
        final profileName = '$first $last'.trim();

        final bool isNetworkImage =
            profileImagePath.isNotEmpty &&
            (profileImagePath.startsWith('http://') ||
                profileImagePath.startsWith('https://'));

        return Container(
          height: 64.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: profileImagePath.isNotEmpty
                      ? (isNetworkImage
                            ? Image.network(profileImagePath, fit: BoxFit.cover)
                            : Image.asset(profileImagePath, fit: BoxFit.cover))
                      : _ProfileIconPlaceholder(),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  profileName.isNotEmpty ? profileName : '',
                  style: AppTypography.h4.copyWith(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => _showProfileSelectionBottomSheet(context),
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                    size: 22.w,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Rounded container grouping a list of settings rows with thin dividers
/// between them.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              Divider(
                height: 1.h,
                thickness: 1.h,
                indent: 16.w,
                endIndent: 16.w,
                color: Colors.white.withValues(alpha: 0.08),
              ),
          ],
        ],
      ),
    );
  }
}

/// A single tappable settings row: leading icon, label, trailing chevron.
/// Pass [color] to tint the icon and label (used for the destructive group).
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Icon(icon, size: 20.w, color: tint),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 15.sp,
                  color: tint,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: tint.withValues(alpha: 0.6),
              size: 22.w,
            ),
          ],
        ),
      ),
    );
  }
}

/// Standalone Dark mode row with a switch wired to the app-wide [ThemeProvider].
class _DarkModeRow extends StatelessWidget {
  const _DarkModeRow();

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Container(
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Icon(Icons.dark_mode_outlined, size: 20.w, color: Colors.white),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Dark mode',
                  style: AppTypography.bodyLarge.copyWith(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: themeProvider.isDarkMode,
                activeColor: AppColors.dashboardPink,
                onChanged: (_) => themeProvider.toggleTheme(),
              ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> _showLanguageSelectionDialog(BuildContext context) async {
  await showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (ctx) => const _LanguageSelectionDialog(),
  );
}

Future<void> _showProfileSelectionBottomSheet(BuildContext context) async {
  final localizations = AppLocalizations.of(context)!;
  final createNewProfileLabel =
      localizations.translate('socialProfileSettingsCreateNewProfile') ??
      'Create new Profile or Page';
  final createNewProfileSubtitle =
      localizations.translate(
        'socialProfileSettingsCreateNewProfileSubtitle',
      ) ??
      'Switch between profiles with one login';

  await showModalBottomSheet<_ProfileData>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => _ProfileSelectionBottomSheet(
      createNewProfileLabel: createNewProfileLabel,
      createNewProfileSubtitle: createNewProfileSubtitle,
    ),
  );
  // Profile selection is saved in storage, parent page will reload on return
}

class _ProfileSelectionBottomSheet extends StatefulWidget {
  const _ProfileSelectionBottomSheet({
    required this.createNewProfileLabel,
    required this.createNewProfileSubtitle,
  });

  final String createNewProfileLabel;
  final String createNewProfileSubtitle;

  @override
  State<_ProfileSelectionBottomSheet> createState() =>
      _ProfileSelectionBottomSheetState();
}

class _ProfileSelectionBottomSheetState
    extends State<_ProfileSelectionBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final userProfile = profileProvider.userProfile;
    final availableProfiles = profileProvider.getAvailableProfiles();

    // Build profile list - if no profiles from API, show current profile
    List<_ProfileData> profiles;
    if (availableProfiles.isEmpty && userProfile != null) {
      // Show current profile if no other profiles available
      final firstName = userProfile.firstName.trim();
      final lastName = userProfile.lastName.trim();
      final fullName = '$firstName $lastName'.trim();
      profiles = [
        _ProfileData(
          name: fullName.isNotEmpty ? fullName : 'User',
          avatarPath: profileProvider.profileImagePath,
          profilePageId: null,
          pageType: null,
          isSelected: true,
        ),
      ];
    } else {
      // Profile data with selection state
      profiles = availableProfiles.map((profile) {
        return _ProfileData(
          name: profile.name,
          avatarPath: profile.avatarPath,
          profilePageId: profile.profilePageId,
          pageType: profile.pageType,
          isSelected: profileProvider.isProfileSelected(
            profile.name,
            profilePageId: profile.profilePageId,
          ),
        );
      }).toList();
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Padding(
              padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
            // Profile list
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Column(
                children: [
                  ...profiles.asMap().entries.map((entry) {
                    final index = entry.key;
                    final profile = entry.value;
                    return Column(
                      children: [
                        Container(
                          height: 60.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF353536),
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: _ProfileListItem(
                            profile: profile,
                            onTap: () async {
                              final profileProvider =
                                  Provider.of<ProfileProvider>(
                                    context,
                                    listen: false,
                                  );
                              // Save selected profile via provider
                              await profileProvider.setSelectedProfile(
                                name: profile.name,
                                imagePath: profile.avatarPath,
                                profilePageId: profile.profilePageId,
                              );
                              // Close bottom sheet
                              if (mounted) {
                                Navigator.of(context).pop(profile);
                              }
                            },
                          ),
                        ),
                        if (index < profiles.length - 1) SizedBox(height: 10.h),
                      ],
                    );
                  }),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            // Create new profile section
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 24.h),
              child: GestureDetector(
                onTap: () {
                  context.push(AppRoutes.socialCreateProfile);
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Container(
                  height: 62.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF353536),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.add, color: Colors.white, size: 18.w),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.createNewProfileLabel,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                color: const Color(0xFFA4A4A4),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              widget.createNewProfileSubtitle,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 8.sp,
                                color: const Color(0xFFA4A4A4),
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _ProfileData {
  const _ProfileData({
    required this.name,
    required this.avatarPath,
    required this.isSelected,
    this.profilePageId,
    this.pageType,
  });

  final String name;
  final String avatarPath;
  final bool isSelected;
  final int? profilePageId;
  final String? pageType;
}

class _ProfileListItem extends StatelessWidget {
  const _ProfileListItem({required this.profile, required this.onTap});

  final _ProfileData profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 13.h),
        child: Row(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: profile.avatarPath.isNotEmpty
                    ? (profile.avatarPath.startsWith('http://') ||
                              profile.avatarPath.startsWith('https://')
                          ? Image.network(
                              profile.avatarPath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _ProfileListItemPlaceholder();
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: ThemedLoader(
                                        value:
                                            loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                            : null,
                                        useLightColor: true,
                                        strokeWidth: 2,
                                      ),
                                    );
                                  },
                            )
                          : Image.asset(
                              profile.avatarPath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _ProfileListItemPlaceholder();
                              },
                            ))
                    : _ProfileListItemPlaceholder(),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                profile.name,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ),
            if (profile.isSelected)
              Container(
                width: 16.w,
                height: 16.w,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFF69B4), // Pink color
                    width: 1.5.w,
                  ),
                ),
                child: Icon(Icons.check, color: Colors.white, size: 10.w),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileIconPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withValues(alpha: 0.1),
      child: Icon(
        Icons.person,
        color: Colors.white.withValues(alpha: 0.7),
        size: 30.w,
      ),
    );
  }
}

class _ProfileListItemPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey,
      child: Icon(Icons.person, color: Colors.white, size: 20.w),
    );
  }
}

class _LanguageSelectionDialog extends StatefulWidget {
  const _LanguageSelectionDialog();

  @override
  State<_LanguageSelectionDialog> createState() =>
      _LanguageSelectionDialogState();
}

class _LanguageSelectionDialogState extends State<_LanguageSelectionDialog> {
  static const List<String> _languages = [
    'English',
    'French',
    'Hindi',
    'Marathi',
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 27.w),
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 20.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Select Language',
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 18.sp,
                      color: const Color(0xFFA4A4A4),
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Transform.rotate(
                    angle: -1.5708, // -90 degrees in radians
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: const Color(0xFFA4A4A4),
                      size: 24.w,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 25.h),
            // Language options
            ..._languages.map((language) {
              return GestureDetector(
                onTap: () {
                  // TODO: Save language preference based on selected language
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(
                    language,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 18.sp,
                      color: const Color(0xFFA4A4A4),
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
