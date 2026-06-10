import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

import 'profile_detail_page.dart';

/// Profile page styled to match the latest Figma design.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const List<BottomNavBarItem> _bottomNavItems = [
    BottomNavBarItem(
      icon: Icons.home_rounded,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      navigateToMainNavigation: true,
      targetMainNavigationIndex: 0,
      iconAsset: 'assets/icons/bottom_nav_home.svg',
      activeIconAsset: 'assets/icons/bottom_nav_home.svg',
    ),
    BottomNavBarItem(
      icon: Icons.chat_bubble_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: 'Messages',
      navigateToMainNavigation: true,
      targetMainNavigationIndex: 1,
      iconAsset: 'assets/icons/bottom_nav_messages.svg',
      activeIconAsset: 'assets/icons/bottom_nav_messages.svg',
    ),
    BottomNavBarItem(
      icon: Icons.add_rounded,
      activeIcon: Icons.add_rounded,
      label: 'Pro Biz',
      navigateToMainNavigation: true,
      targetMainNavigationIndex: 2,
      iconAsset: 'assets/icons/bottom_nav_pro_biz.svg',
      activeIconAsset: 'assets/icons/bottom_nav_pro_biz.svg',
    ),
    BottomNavBarItem(
      icon: Icons.assignment_rounded,
      activeIcon: Icons.assignment_rounded,
      label: 'Order',
      navigateToMainNavigation: true,
      targetMainNavigationIndex: 3,
      iconAsset: 'assets/icons/bottom_nav_order.svg',
      activeIconAsset: 'assets/icons/bottom_nav_order.svg',
    ),
    BottomNavBarItem(
      icon: Icons.percent_rounded,
      activeIcon: Icons.percent_rounded,
      label: 'Promotion',
      navigateToMainNavigation: true,
      targetMainNavigationIndex: 4,
      iconAsset: 'assets/icons/bottom_nav_promotion.svg',
      activeIconAsset: 'assets/icons/bottom_nav_promotion.svg',
    ),
  ];

  bool _isDarkModeEnabled = false;
  bool _isSmsAlertsEnabled = true;
  late ProfileDetailViewData _profileData;

  @override
  void initState() {
    super.initState();
    _profileData = ProfileDetailViewData.fallback;
  }

  Future<void> _openProfileDetail(BuildContext context) async {
    final updatedProfile = await context.push<ProfileDetailViewData>(
      AppRoutes.profileDetail,
      extra: _profileData,
    );
    if (updatedProfile != null && mounted) {
      setState(() {
        _profileData = updatedProfile;
      });
    }
  }

  Future<void> _refreshProfile() async {
    // Simulate a refresh delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Reload profile data - in a real implementation, this would fetch from API
    // For now, we'll just trigger a rebuild which could be extended to fetch data
    if (mounted) {
      setState(() {
        // Profile data refresh logic can be added here
        // For example: fetch from ProfileProvider or API
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            height: 212.h,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, const Color(0xFFFFF2F2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF910D0D).withOpacity(0.15),
                  blurRadius: 14.8.r,
                  offset: Offset(2.w, 4.h),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const ServicesAppBar(
                  useSliver: false,
                  locationName: 'New York',
                  activeAction: ServicesAppBarAction.settings,
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshProfile,
                    color: AppColors.brandRed,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          Text(
                            'My Profile',
                            style: AppTypography.h3.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 50.h),
                          _buildProfileCard(context),
                          SizedBox(height: 120.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _bottomNavItems.length,
        items: _bottomNavItems,
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    final avatarSize = 102.w;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8.r,
                offset: Offset(0, 0),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.only(
                      top: avatarSize / 2 + 16.h,
                      bottom: 20.h,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB10F16), Color(0xFFCF2027)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _profileData.fullName,
                          style: AppTypography.h5.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          _profileData.contactNumber,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: const Color(0xFFE8E8E8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: -(avatarSize / 2),
                    child: _ProfileAvatar(
                      size: avatarSize,
                      imagePath: _profileData.avatarPath,
                      onTap: () => _openProfileDetail(context),
                    ),
                  ),
                  Positioned(
                    top: 18.h,
                    right: 100.w,
                    child: _CameraBadge(
                      onTap: () => _openProfileDetail(context),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),
              _SettingsSection(
                isDarkModeEnabled: _isDarkModeEnabled,
                isSmsAlertsEnabled: _isSmsAlertsEnabled,
                onDarkModeChanged: (value) {
                  setState(() => _isDarkModeEnabled = value);
                },
                onSmsAlertsChanged: (value) {
                  setState(() => _isSmsAlertsEnabled = value);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.isDarkModeEnabled,
    required this.isSmsAlertsEnabled,
    required this.onDarkModeChanged,
    required this.onSmsAlertsChanged,
  });

  final bool isDarkModeEnabled;
  final bool isSmsAlertsEnabled;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<bool> onSmsAlertsChanged;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      _ToggleSettingTile(
        title: 'Dark Mode',
        value: isDarkModeEnabled,
        onChanged: onDarkModeChanged,
        activeTrackColor: const Color(0xFFB0B0B0),
      ),
      _ToggleSettingTile(
        title: 'SMS Alerts',
        value: isSmsAlertsEnabled,
        onChanged: onSmsAlertsChanged,
        activeTrackColor: AppColors.brandRed,
      ),
      _NavigationSettingTile(
        title: 'Language Selection',
        onTap: () => context.push(AppRoutes.languageSelection),
      ),
      _NavigationSettingTile(
        title: 'Choose Your App Theme',
        onTap: () => context.push(AppRoutes.chooseTheme),
      ),
      _NavigationSettingTile(
        title: 'Terms & Conditions',
        onTap: () => context.push(AppRoutes.termsConditions),
      ),
      _NavigationSettingTile(
        title: 'Privacy Security',
        onTap: () => context.push(AppRoutes.servicePrivacyPolicy),
      ),
      _NavigationSettingTile(
        title: 'Notification Settings',
        onTap: () => context.push(AppRoutes.notificationSettings),
      ),
      _NavigationSettingTile(
        title: 'Feedback',
        onTap: () => context.push(AppRoutes.feedback),
      ),
      _NavigationSettingTile(
        title: 'Change Password',
        onTap: () => context.push(AppRoutes.changePassword),
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 13.h),
            child: items[i],
          ),
      ],
    );
  }
}

class _ToggleSettingTile extends StatelessWidget {
  const _ToggleSettingTile({
    required this.title,
    required this.value,
    required this.onChanged,
    required this.activeTrackColor,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeTrackColor;

  @override
  Widget build(BuildContext context) {
    return _SettingTile(
      title: title,
      trailing: Switch(
        padding: EdgeInsets.zero,
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: activeTrackColor,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFD9D9D9),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => Colors.transparent,
        ),
      ),
    );
  }
}

class _NavigationSettingTile extends StatelessWidget {
  const _NavigationSettingTile({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SettingTile(
      title: title,
      onTap: onTap,
      trailing: Icon(
        Icons.chevron_right,
        size: 18.w,
        color: AppColors.brandRed,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.title, this.onTap, required this.trailing});

  final String title;
  final VoidCallback? onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.h5.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.size, this.imagePath, this.onTap});

  final double size;
  final String? imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4.w),
        image: DecorationImage(
          image: AssetImage(
            imagePath ?? 'assets/images/profile/profile_abhishek_raj.png',
          ),
          fit: BoxFit.cover,
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: avatar,
    );
  }
}

class _CameraBadge extends StatelessWidget {
  const _CameraBadge({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(Icons.camera_alt, size: 14.w, color: Colors.red),
      ),
    );
  }
}
