import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../localization/app_localizations.dart';
import '../navigation/app_routes.dart';
import '../services/logout_service.dart';
import '../presentation/providers/services_drawer_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import '../../features/social_reels/presentation/providers/social_reel_provider.dart';
import '../../features/social_reels/presentation/providers/story_provider.dart';
import '../themes/app_colors.dart';
import '../themes/app_typography.dart';

/// Drawer menu for the services dashboard.
class ServicesDrawer extends StatelessWidget {
  const ServicesDrawer({super.key});

  /// Opens the services drawer as an overlay dialog for screens
  /// that don't have a Scaffold drawer configured.
  static Future<void> openAsDialog(BuildContext context) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      barrierLabel: 'servicesDrawer',
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return SafeArea(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.75,
              child: Material(
                color: Colors.transparent,
                child: Builder(
                  builder: (innerContext) {
                    return _ServicesDrawerSurface(
                      closeDrawer: () => Navigator.of(innerContext).pop(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final slideAnimation =
            Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );

        return SlideTransition(position: slideAnimation, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 0.75.sw,
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: _ServicesDrawerSurface(
        closeDrawer: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _ServicesDrawerSurface extends StatefulWidget {
  const _ServicesDrawerSurface({required this.closeDrawer});

  final VoidCallback closeDrawer;

  @override
  State<_ServicesDrawerSurface> createState() => _ServicesDrawerSurfaceState();
}

class _ServicesDrawerSurfaceState extends State<_ServicesDrawerSurface> {
  void navigate(String route, ServicesDrawerProvider provider) {
    provider.setSelectedRoute(route);
    final router = GoRouter.of(context);
    widget.closeDrawer();
    router.push(route);
  }

  void navigateToMainNavigation(int index, ServicesDrawerProvider provider) {
    // Set selection before closing drawer and navigating
    if (index == 3) {
      provider.setSelectedRoute(AppRoutes.orders);
    }
    widget.closeDrawer();
    context.go('${AppRoutes.mainNavigation}?index=$index');
  }

  void _handleLogout() {
    LogoutService.logoutAndNavigate(
      context,
      clearProviderCaches: () {
        try {
          context.read<SocialReelProvider>().clearCacheOnLogout();
          context.read<StoryProvider>().clearCacheOnLogout();
          context.read<ProfileProvider>().clearCacheOnLogout();
        } catch (_) {}
      },
      beforeNavigate: widget.closeDrawer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Consumer<ServicesDrawerProvider>(
      builder: (context, provider, _) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(35.r),
              bottomRight: Radius.circular(35.r),
            ),
            border: Border(
              right: BorderSide(color: AppColors.brandRed, width: 2.5.w),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _DrawerAvatar(),
                  SizedBox(height: 24.h),
                  Divider(color: const Color(0xFFE5E5E5), height: 1.h),
                  SizedBox(height: 24.h),
                  Expanded(
                    child: ListView(
                      children: [
                        _DrawerMenuItem(
                          label: localizations.drawerOrderHistory,
                          iconAsset: 'assets/icons/drawer/order_history.svg',
                          isActive:
                              provider.isRouteActive(AppRoutes.orders) ||
                              provider.isMainNavigationWithIndex(3),
                          onTap: () => navigateToMainNavigation(3, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerPaymentMethods,
                          iconAsset: 'assets/icons/drawer/payment_methods.svg',
                          isActive: provider.isRouteActive(
                            AppRoutes.paymentMethods,
                          ),
                          onTap: () =>
                              navigate(AppRoutes.paymentMethods, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerFoodTruckBookings,
                          iconAsset:
                              'assets/icons/drawer/food_truck_bookings.svg',
                          isActive: provider.isRouteActive(
                            AppRoutes.foodTruckBookings,
                          ),
                          onTap: () =>
                              navigate(AppRoutes.foodTruckBookings, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerSavedAddresses,
                          iconAsset: 'assets/icons/drawer/saved_addresses.svg',
                          isActive: provider.isRouteActive(
                            AppRoutes.savedAddresses,
                          ),
                          onTap: () =>
                              navigate(AppRoutes.savedAddresses, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerOffersCoupons,
                          iconAsset: 'assets/icons/drawer/offers_coupons.svg',
                          isActive: provider.isRouteActive(
                            AppRoutes.offersCoupons,
                          ),
                          onTap: () =>
                              navigate(AppRoutes.offersCoupons, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerFavorites,
                          iconAsset: 'assets/icons/drawer/favorites.svg',
                          isActive: provider.isRouteActive(AppRoutes.favorites),
                          onTap: () => navigate(AppRoutes.favorites, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerInviteRefer,
                          iconAsset: 'assets/icons/drawer/invite_refer.svg',
                          isActive: provider.isRouteActive(
                            AppRoutes.inviteRefer,
                          ),
                          onTap: () =>
                              navigate(AppRoutes.inviteRefer, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerHelpSupport,
                          iconAsset: 'assets/icons/drawer/help_support.svg',
                          isActive: provider.isRouteActive(
                            AppRoutes.helpSupport,
                          ),
                          onTap: () =>
                              navigate(AppRoutes.helpSupport, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerFaqs,
                          iconAsset: 'assets/icons/drawer/faqs.svg',
                          isActive: provider.isRouteActive(AppRoutes.faq),
                          onTap: () => navigate(AppRoutes.faq, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerFeedback,
                          iconAsset: 'assets/icons/drawer/feedback.svg',
                          isActive: provider.isRouteActive(AppRoutes.feedback),
                          onTap: () => navigate(AppRoutes.feedback, provider),
                        ),
                        _DrawerMenuItem(
                          label: localizations.drawerDownloadShowTok,
                        ),
                      ],
                    ),
                  ),
                  _DrawerMenuItem(
                    label: localizations.drawerLogout,
                    iconAsset: 'assets/icons/drawer/logout.svg',
                    iconColor: AppColors.brandRed,
                    textColor: AppColors.brandRed,
                    onTap: () => _handleLogout(),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    '${localizations.drawerVersionLabel}: v1.2.4',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13.sp,
                      color: const Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DrawerAvatar extends StatelessWidget {
  const _DrawerAvatar();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        width: 82.w,
        height: 82.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.brandRed.withValues(alpha: 0.18),
              blurRadius: 12.r,
              offset: Offset(0, 6.h),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/logo_ellipse.webp',
            width: 82.w,
            height: 82.w,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  const _DrawerMenuItem({
    required this.label,
    this.iconAsset,
    this.onTap,
    this.isActive = false,
    this.iconColor,
    this.textColor,
  });

  final String label;
  final String? iconAsset;
  final VoidCallback? onTap;
  final bool isActive;
  final Color? iconColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final defaultTextColor = textColor ?? AppColors.lightBlack;
    final iconSize = iconAsset != null ? 20.w : 18.w;
    final content = Container(
      height: 40.h,
      padding: EdgeInsets.only(left: 8.w, right: 0),
      decoration: BoxDecoration(
        color: isActive ? AppColors.brandRed : Colors.transparent,
        borderRadius: BorderRadius.horizontal(right: Radius.circular(40.r)),
      ),
      child: Row(
        children: [
          if (iconAsset != null)
            SvgPicture.asset(
              iconAsset!,
              width: iconSize,
              height: iconSize,
              colorFilter: ColorFilter.mode(
                isActive ? Colors.white : (iconColor ?? AppColors.brandRed),
                BlendMode.srcIn,
              ),
            ),
          if (iconAsset != null) SizedBox(width: 9.w),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: isActive ? Colors.white : defaultTextColor,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: content,
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: InkWell(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(40.r)),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
