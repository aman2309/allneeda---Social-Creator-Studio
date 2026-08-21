import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/utils/app_session.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/theme_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/containers/grouped_list_box.dart';
import 'package:mr_amani_customer_app/core/widgets/dialogs/logout_confirm_dialog.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/features/account_center/domain/entities/account_center_account.dart';
import 'package:mr_amani_customer_app/features/account_center/presentation/providers/account_center_provider.dart';
import 'package:mr_amani_customer_app/features/account_center/presentation/widgets/switch_profiles_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';
import '../widgets/deactivate_or_delete_dialog.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadProfileData();
    });
  }

  Future<void> _loadProfileData() async {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;
    await Provider.of<ProfileProvider>(context, listen: false).loadProfile();
  }

  void _comingSoon() => AppSnackbar.showInfo('Coming soon', context: context);

  void _logout() {
    showLogoutConfirmDialog(
      context,
      clearProviderCaches: () {
        context.read<SocialReelProvider>().clearCacheOnLogout();
        context.read<StoryProvider>().clearCacheOnLogout();
        context.read<ProfileProvider>().clearCacheOnLogout();
      },
    );
  }

  /// Account Center's own "Switch profiles" sheet — same one used on the
  /// social profile page — instead of a settings-local profile switcher.
  Future<void> _showProfileSwitcher() async {
    final accountCenterProvider = sl<AccountCenterProvider>();
    if (accountCenterProvider.data.personalAccounts.isEmpty &&
        !accountCenterProvider.isLoading) {
      unawaited(accountCenterProvider.loadAccountCenter());
    }
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => ChangeNotifierProvider.value(
        value: accountCenterProvider,
        child: SwitchProfilesBottomSheet(
          onSwitch: (account) => _switchAccount(accountCenterProvider, account),
        ),
      ),
    );
  }

  Future<void> _switchAccount(
    AccountCenterProvider provider,
    AccountCenterAccount account,
  ) async {
    final success = await provider.switchAccount(account.userId);
    if (!mounted) return;
    if (success) {
      AppSession.onLoginSuccess(context);
      context.go(AppRoutes.socialNavigation);
    } else {
      AppSnackbar.showError(
        provider.errorMessage ?? 'Failed to switch account',
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: const Color(0xFF111111).withValues(alpha: 0.1),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(title: 'Settings'),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(21.w, 24.h, 21.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProfileRow(onSwitchTap: _showProfileSwitcher),
                      SizedBox(height: 16.h),
                      GroupedListBox(
                        children: [
                          _SettingsRow(
                            icon: Icons.edit_rounded,
                            label: 'Edit profile',
                            onTap: () =>
                                context.push(AppRoutes.socialProfileEdit),
                          ),
                          _SettingsRow(
                            icon: Icons.translate,
                            label: 'Language',
                            onTap: () =>
                                context.push(AppRoutes.languageSelection),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      GroupedListBox(
                        children: [
                          _SettingsRow(
                            icon: Icons.article_outlined,
                            label: 'Terms & conditions',
                            onTap: () =>
                                context.push(AppRoutes.termsConditions),
                          ),
                          _SettingsRow(
                            icon: Icons.shield_outlined,
                            label: 'Privacy policy',
                            onTap: () => context.push(AppRoutes.privacyPolicy),
                          ),
                          _SettingsRow(
                            icon: Icons.support_agent_outlined,
                            label: 'Customer support',
                            onTap: () => context.push(AppRoutes.contactSupport),
                          ),
                          _SettingsRow(
                            icon: Icons.download_outlined,
                            label: 'Downloads',
                            onTap: () =>
                                context.push(AppRoutes.socialDownloads),
                          ),
                          _SettingsRow(
                            icon: Icons.trending_up_rounded,
                            label: 'Boosted posts',
                            onTap: _comingSoon,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      GroupedListBox(
                        children: [
                          _SettingsRow(
                            icon: Icons.login_rounded,
                            label: 'Login activity',
                            onTap: _comingSoon,
                          ),
                          _SettingsRow(
                            icon: Icons.devices_outlined,
                            label: 'Devices and sessions',
                            onTap: _comingSoon,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      const GroupedListBox(children: [_DarkModeRow()]),
                      SizedBox(height: 12.h),
                      GroupedListBox(
                        children: [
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
                            onTap: () => showDeactivateOrDeleteDialog(context),
                          ),
                          _SettingsRow(
                            icon: Icons.logout_rounded,
                            label: 'Logout',
                            color: AppColors.cameraRecordGradientStart,
                            onTap: _logout,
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
      ),
    );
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 22.w,
            ),
          ),
          Text(
            title,
            style: AppTypography.h5.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 22.w),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.onSwitchTap});

  final VoidCallback onSwitchTap;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final userProfile = profileProvider.userProfile;
        if (userProfile == null) {
          return Container(
            height: 64.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(14.r),
            ),
            alignment: Alignment.center,
            child: const ThemedLoader(useLightColor: true),
          );
        }

        final fullName = '${userProfile.firstName} ${userProfile.lastName}'
            .trim();

        return Container(
          height: 84.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: const Color(0xFF101010),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              UserInitialsAvatar(
                firstName: userProfile.firstName,
                lastName: userProfile.lastName,
                size: 40.w,
                imageUrl: userProfile.userImage,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  fullName.isNotEmpty ? fullName : '',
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
                onTap: onSwitchTap,
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: Colors.black,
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
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Icon(icon, size: 20.w, color: color ?? Colors.white),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  color: color ?? Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.w,
              color: (color ?? Colors.white).withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkModeRow extends StatelessWidget {
  const _DarkModeRow();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.dark_mode_outlined, size: 20.w, color: Colors.white),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              'Dark mode',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Switch(
            value: themeProvider.isDarkMode,
            onChanged: (_) => themeProvider.toggleTheme(),
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF34C759),
          ),
        ],
      ),
    );
  }
}
