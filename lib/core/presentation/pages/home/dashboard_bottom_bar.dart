part of 'dashboard_page.dart';

// ignore: unused_element
class _DashboardBottomBar extends StatelessWidget {
  const _DashboardBottomBar({
    required this.currentIndex,
    required this.onItemTap,
    required this.localizations,
  });

  final int currentIndex;
  final ValueChanged<int> onItemTap;
  final AppLocalizations localizations;

  static const List<_DashboardNavConfig> _items = [
    _DashboardNavConfig(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      labelKey: 'dashboardNavHome',
    ),
    _DashboardNavConfig(
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
      labelKey: 'dashboardNavMessenger',
    ),
    _DashboardNavConfig(icon: Icons.add, isPrimary: true),
    _DashboardNavConfig(
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view,
      labelKey: 'dashboardNavRoom',
    ),
    _DashboardNavConfig(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      labelKey: 'dashboardNavProfile',
    ),
  ];

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 20.h),
        child: Container(
          height: 88.h,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 16.r,
                offset: Offset(0, 6.h),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 12.h,
                left: 48.w,
                right: 48.w,
                child: Container(
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    _items.length,
                    (index) => SizedBox(
                      width: 60.w,
                      child: Center(child: _buildItem(index)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final config = _items[index];

    if (config.isPrimary) {
      return _DashboardPrimaryAction(
        icon: config.icon,
        onTap: () => onItemTap(index),
      );
    }

    final isActive = index == currentIndex;
    final label =
        localizations.translate(config.labelKey ?? '') ?? config.labelKey ?? '';

    return _DashboardNavButton(
      icon: isActive ? (config.activeIcon ?? config.icon) : config.icon,
      label: label,
      isActive: isActive,
      onTap: () => onItemTap(index),
      gradient: _gradient,
    );
  }
}

class _DashboardNavButton extends StatelessWidget {
  const _DashboardNavButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.gradient,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 24.w, color: Colors.white);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: isActive
                  ? ShaderMask(
                      shaderCallback: (bounds) => gradient.createShader(bounds),
                      blendMode: BlendMode.srcIn,
                      child: iconWidget,
                    )
                  : Icon(icon, size: 22.w, color: Colors.grey[500]),
            ),
          ),
          SizedBox(height: 4.h),
          if (label.isNotEmpty) ...[
            isActive
                ? ShaderMask(
                    shaderCallback: (bounds) => gradient.createShader(bounds),
                    blendMode: BlendMode.srcIn,
                    child: Text(
                      label,
                      style: AppTypography.caption.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  )
                : Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500],
                    ),
                  ),
          ],
        ],
      ),
    );
  }
}

class _DashboardPrimaryAction extends StatelessWidget {
  const _DashboardPrimaryAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: const BoxDecoration(
          gradient: _gradient,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            width: 48.w,
            height: 48.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26.w, color: Colors.black),
          ),
        ),
      ),
    );
  }
}

class _DashboardNavConfig {
  const _DashboardNavConfig({
    required this.icon,
    this.activeIcon,
    this.labelKey,
    this.isPrimary = false,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String? labelKey;
  final bool isPrimary;
}

/// Represents a media item (image or video) in a post
class _MediaItem {
  const _MediaItem({required this.url, required this.isVideo});

  final String url;
  final bool isVideo;
}
