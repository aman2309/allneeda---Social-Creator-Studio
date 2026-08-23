import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';

import '../themes/app_colors.dart';
import '../themes/app_typography.dart';
import 'services_drawer.dart';

enum ServicesAppBarAction { favorites, help, cart, notifications, settings }

/// Custom app bar for services dashboard with location and action icons
class ServicesAppBar extends StatefulWidget {
  final String locationName;
  final bool useSliver;
  final ServicesAppBarAction? activeAction;
  final String helpRoute;
  final bool showShadow;
  final double? borderRadius;

  const ServicesAppBar({
    super.key,
    this.locationName = 'New York',
    this.useSliver = true,
    this.activeAction,
    this.helpRoute = AppRoutes.helpSupport,
    this.showShadow = true,
    this.borderRadius = 16,
  });

  @override
  State<ServicesAppBar> createState() => _ServicesAppBarState();
}

class _ServicesAppBarState extends State<ServicesAppBar> {
  @override
  Widget build(BuildContext context) {
    if (widget.useSliver) {
      return _buildSliverAppBar(context);
    }
    return _buildStandardAppBar(context);
  }

  SliverAppBar _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      pinned: true,
      toolbarHeight: 57.h,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.only(
          bottomLeft: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
      ),
      leading: Padding(
        padding: EdgeInsets.only(left: 10.w),
        child: _buildMenuButton(context),
      ),
      leadingWidth: 46.w,
      title: _buildLocationSelector(context),
      centerTitle: false,
      actions: _buildActionButtons(context),
    );
  }

  Widget _buildStandardAppBar(BuildContext context) {
    final content = SizedBox(
      height: 57.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Row(
          children: [
            SizedBox(
              width: 46.w,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _buildMenuButton(context),
              ),
            ),
            Expanded(child: _buildLocationSelector(context)),
            ..._buildActionButtons(context),
          ],
        ),
      ),
    );

    if (widget.showShadow) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(widget.borderRadius ?? 16.r),
            bottomRight: Radius.circular(widget.borderRadius ?? 16.r),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandRed.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: Offset(0, 4),

              spreadRadius: 0, // prevents shadow from spreading upward
            ),
          ],
        ),
        child: content,
      );
    }

    return content;
  }

  Widget _buildMenuButton(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.menu, color: Colors.black, size: 24.w),
      padding: EdgeInsets.zero,
      onPressed: () => _handleMenuTap(context),
    );
  }

  Widget _buildLocationSelector(BuildContext context) {
    return InkWell(
      onTap: () => _handleLocationTap(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on, size: 14.w, color: AppColors.brandRed),
          SizedBox(width: 6.w),
          Text(
            widget.locationName,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF303030),
              letterSpacing: -0.28,
            ),
          ),
          SizedBox(width: 8.w),
          Icon(Icons.keyboard_arrow_down, size: 14.w, color: Colors.black),
        ],
      ),
    );
  }

  List<Widget> _buildActionButtons(BuildContext context) {
    return [
      _buildActionIcon(
        icon: Icons.favorite_border,
        action: ServicesAppBarAction.favorites,
        onTap: () => _handleFavoriteTap(context),
      ),
      _buildActionIcon(
        icon: Icons.help_outline,
        action: ServicesAppBarAction.help,
        onTap: () => _handleHelpTap(context),
      ),
      _buildActionIcon(
        icon: Icons.shopping_cart_outlined,
        action: ServicesAppBarAction.cart,
        onTap: () => _handleCartTap(context),
      ),
      _buildActionIcon(
        icon: Icons.notifications_outlined,
        action: ServicesAppBarAction.notifications,
        onTap: () => _handleNotificationTap(context),
      ),
      _buildActionIcon(
        icon: Icons.settings_outlined,
        action: ServicesAppBarAction.settings,
        onTap: () => _handleSettingsTap(context),
      ),
      SizedBox(width: 8.w),
    ];
  }

  Widget _buildActionIcon({
    required IconData icon,
    required ServicesAppBarAction action,
    VoidCallback? onTap,
  }) {
    final bool isActive = widget.activeAction == action;
    final Color iconColor = isActive ? AppColors.brandRed : Colors.black;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(right: 10.w),
        child: Icon(icon, color: iconColor, size: 20.w),
      ),
    );
  }

  void _handleMenuTap(BuildContext context) {
    final scaffoldState = Scaffold.maybeOf(context);
    if (scaffoldState != null && scaffoldState.hasDrawer) {
      scaffoldState.openDrawer();
      return;
    }
    ServicesDrawer.openAsDialog(context);
  }

  void _handleLocationTap(BuildContext context) {
    _showComingSoonMessage(context);
  }

  void _handleFavoriteTap(BuildContext context) {
    context.push(AppRoutes.favorites);
  }

  void _handleHelpTap(BuildContext context) {
    context.push(AppRoutes.helpSupport);
  }

  void _handleCartTap(BuildContext context) {
    context.push(AppRoutes.openCart);
  }

  void _handleNotificationTap(BuildContext context) {
    context.push(AppRoutes.notifications);
  }

  void _handleSettingsTap(BuildContext context) {
    context.push(AppRoutes.profile);
  }

  void _showComingSoonMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)?.proBizComingSoon ?? 'Coming soon',
        ),
      ),
    );
  }
}
