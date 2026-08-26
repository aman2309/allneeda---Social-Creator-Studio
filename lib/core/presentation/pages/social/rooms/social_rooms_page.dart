import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_rooms_first_time_dialog.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/features/social_rooms/domain/entities/room_category.dart';
import 'package:mr_amani_customer_app/features/social_rooms/presentation/providers/room_category_provider.dart';
import 'package:provider/provider.dart';

class SocialRoomsPage extends StatefulWidget {
  const SocialRoomsPage({super.key});

  @override
  State<SocialRoomsPage> createState() => _SocialRoomsPageState();
}

class _SocialRoomsPageState extends State<SocialRoomsPage>
    with AutomaticKeepAliveClientMixin {
  int _selectedFilterIndex = 0;
  int? _selectedCategoryId; // null means "All"
  bool _hasShownDialog = false;
  bool _hasLoadedCategories = false;
  bool _hasInitialized = false;

  static final List<Color> _categoryGradientColors = [
    AppColors.dashboardOrange.withValues(alpha: 0.36),
    const Color(0xFF880084).withValues(alpha: 0.36),
  ];

  // Categories are now loaded from API via RoomCategoryProvider

  static final List<_TrendingActivityData> _trendingActivities = [
    _TrendingActivityData(
      titleKey: 'socialRoomsTrendingFitness',
      imagePath: 'assets/images/social/trending_fitness.webp',
    ),
    _TrendingActivityData(
      titleKey: 'socialRoomsTrendingGuitar',
      imagePath: 'assets/images/social/trending_guitar.webp',
    ),
    _TrendingActivityData(
      titleKey: 'socialRoomsTrendingArt',
      imagePath: 'assets/images/social/trending_art.webp',
    ),
    _TrendingActivityData(
      titleKey: 'socialRoomsTrendingCooking',
      imagePath: 'assets/images/social/trending_cooking.webp',
    ),
  ];

  @override
  bool get wantKeepAlive => true;

  /// Called when page becomes visible to load data
  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<RoomCategoryProvider>(
        context,
        listen: false,
      );
      if (!_hasLoadedCategories) {
        _hasLoadedCategories = true;
        provider.loadRoomCategories();
      }
    });
  }

  /// Called to refresh data when navigating to this page
  void refreshData() {
    if (!mounted) return;
    // Reset initialization flags to allow reload
    _hasInitialized = false;
    _hasLoadedCategories = false;
    // Reload data
    loadPageData();
  }

  /// Public method to show dialog when page becomes visible
  void showDialogIfNeeded() {
    if (!_hasShownDialog && mounted) {
      _hasShownDialog = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          SocialRoomsFirstTimeDialog.show(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final localizations = AppLocalizations.of(context)!;

    return Consumer<RoomCategoryProvider>(
      builder: (context, provider, _) {
        // Note: Categories are loaded via loadPageData() when page becomes visible

        return Container(
          color: Color(0xff111111),
          child: SafeArea(
            bottom: false,
            child: _buildContent(context, localizations, provider),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations localizations,
    RoomCategoryProvider provider,
  ) {
    if (provider.isLoading && provider.roomCategories.isEmpty) {
      return const Center(child: LoadingIndicator());
    }

    if (provider.error != null && provider.roomCategories.isEmpty) {
      return AppErrorWidget(
        failure: provider.error!,
        onRetry: () => provider.loadRoomCategories(),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await provider.loadRoomCategories();
      },
      color: AppColors.dashboardPink,
      backgroundColor: const Color(0xFF313131),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SearchRow(
                    localizations: localizations,
                    onAddRoomTap: () => context.push(AppRoutes.socialNewRoom),
                    isArtSelected: false,
                  ),
                  SizedBox(height: 25.h),
                  _CategoryFilterBar(
                    localizations: localizations,
                    publicCategories: provider.publicCategories,
                    selectedIndex: _selectedFilterIndex,
                    onFilterSelected: (index, categoryId) {
                      setState(() {
                        _selectedFilterIndex = index;
                        _selectedCategoryId = categoryId;
                      });
                      // Load sub-categories if a category is selected
                      if (categoryId != null) {
                        provider.loadRoomSubCategories(
                          roomCategoriesId: categoryId,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          // Categories Section (Public)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 25.h, 20.w, 16.h),
            sliver: SliverToBoxAdapter(
              child: _RoomsSectionTitle(
                title:
                    localizations.translate(
                      'socialRoomsCategoriesSectionTitle',
                    ) ??
                    'Categories',
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            sliver: SliverToBoxAdapter(
              child: _selectedCategoryId != null
                  ? _buildApiSubCategories(localizations, context, provider)
                  : _buildApiCategories(
                      localizations,
                      context,
                      provider.publicCategories,
                      selectedCategoryId: null,
                    ),
            ),
          ),

          // Trending Activity Section
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 32.h, 20.w, 0),
            sliver: SliverToBoxAdapter(
              child: _RoomsSectionTitle(
                title:
                    localizations.translate(
                      'socialRoomsTrendingSectionTitle',
                    ) ??
                    'Trending Activity',
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 169 / 292,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _TrendingActivityCard(
                  data: _trendingActivities[index],
                  localizations: localizations,
                ),
                childCount: _trendingActivities.length,
              ),
            ),
          ),

          // Private Rooms Section
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 32.h, 20.w, 16.h),
            sliver: SliverToBoxAdapter(
              child: _RoomsSectionTitle(
                title:
                    localizations.translate('socialRoomsPrivateRooms') ??
                    'Private Rooms',
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            sliver: SliverToBoxAdapter(
              child: provider.privateCategories.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: Center(
                        child: Text(
                          localizations.translate(
                                'socialRoomsNoPrivateCategories',
                              ) ??
                              'No private rooms available',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    )
                  : _buildApiCategories(
                      localizations,
                      context,
                      provider.privateCategories,
                      selectedCategoryId: null,
                    ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 40.h)),
        ],
      ),
    );
  }

  Widget _buildApiCategories(
    AppLocalizations localizations,
    BuildContext context,
    List<RoomCategory> categories, {
    int? selectedCategoryId,
  }) {
    // Filter by selected category if one is selected
    if (selectedCategoryId != null) {
      categories = categories
          .where((cat) => cat.roomCategoriesId == selectedCategoryId)
          .toList();
    }

    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (int i = 0; i < categories.length; i++) ...[
          _CategoryCard(
            data: _CategoryCardData(
              titleKey: categories[i].name,
              roomsCount: categories[i].numberOfRooms ?? 0,
              gradientColors: _categoryGradientColors,
              emoji: categories[i].emoji,
              image: categories[i].image,
            ),
            localizations: localizations,
            onTap: () {
              final categoryTitle = categories[i].name;
              final categoryId = categories[i].roomCategoriesId ?? 0;
              final roomsCount = categories[i].numberOfRooms ?? 0;
              final encodedTitle = Uri.encodeComponent(categoryTitle);
              context.push(
                '${AppRoutes.socialMusicRoom}?categoryTitle=$encodedTitle&categoryId=$categoryId&roomsCount=$roomsCount',
              );
            },
          ),
          if (i != categories.length - 1) SizedBox(height: 16.h),
        ],
      ],
    );
  }

  Widget _buildApiSubCategories(
    AppLocalizations localizations,
    BuildContext context,
    RoomCategoryProvider provider,
  ) {
    if (provider.isLoadingSubCategories && provider.roomSubCategories.isEmpty) {
      return const Center(child: LoadingIndicator());
    }

    final subCategories = provider.roomSubCategories;

    if (subCategories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (int i = 0; i < subCategories.length; i++) ...[
          _CategoryCard(
            data: _CategoryCardData(
              titleKey: subCategories[i].name,
              roomsCount: 0, // Sub-categories may not have room count
              gradientColors: _categoryGradientColors,
              emoji: subCategories[i].emoji,
              image: subCategories[i].image,
            ),
            localizations: localizations,
            onTap: () {
              final categoryTitle = subCategories[i].name;
              final categoryId = subCategories[i].roomCategoriesId ?? 0;
              final subCategoryId = subCategories[i].roomSubCategoriesId ?? 0;
              final encodedTitle = Uri.encodeComponent(categoryTitle);
              context.push(
                '${AppRoutes.socialMusicRoom}?categoryTitle=$encodedTitle&categoryId=$categoryId&subCategoryId=$subCategoryId&roomsCount=0',
              );
            },
          ),
          if (i != subCategories.length - 1) SizedBox(height: 16.h),
        ],
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.localizations,
    required this.onAddRoomTap,
    this.isArtSelected = false,
  });

  final AppLocalizations localizations;
  final VoidCallback onAddRoomTap;
  final bool isArtSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            hintText: isArtSelected
                ? (localizations.translate(
                        'socialRoomsSearchLocationsPlaceholder',
                      ) ??
                      'Search Locations')
                : (localizations.translate('socialRoomsCategoryBollywood') ??
                      'Bollywood'),
            readOnly: true,
            onTap: () {
              context.push(AppRoutes.socialLiveRoomsSearch);
            },
            borderColor: const Color(0xFF313131),
            focusedBorderColor: AppColors.dashboardPink,
            fillColor: const Color(0xFF313131),
            textColor: Colors.white,
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Icon(Icons.search, size: 20.w, color: Colors.white),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        _AddRoomButton(onTap: onAddRoomTap),
      ],
    );
  }
}

class _AddRoomButton extends StatelessWidget {
  const _AddRoomButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 55.w,
        height: 54.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(2.w),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF313131),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.add, color: Colors.white, size: 24.w),
          ),
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.localizations,
    required this.publicCategories,
    required this.selectedIndex,
    this.onFilterSelected,
  });

  final AppLocalizations localizations;
  final List<RoomCategory> publicCategories;
  final int selectedIndex;
  final void Function(int index, int? categoryId)? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    // Show first 4 public categories
    final categoriesToShow = publicCategories.take(4).toList();

    // Create filter list: "All" first, then first 4 categories
    final totalFilters = categoriesToShow.length + 1; // +1 for "All"

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(totalFilters, (index) {
          final isSelected = index == selectedIndex;
          String label;
          int? categoryId;

          if (index == 0) {
            // "All" option (first)
            label = localizations.translate('socialRoomsFilterAll') ?? 'All';
            categoryId = null;
          } else {
            // Category option (first 4, after "All")
            final category = categoriesToShow[index - 1];
            label = category.name;
            categoryId = category.roomCategoriesId;
          }

          return Padding(
            padding: EdgeInsets.only(
              right: index == totalFilters - 1 ? 0 : 39.w,
            ),
            child: GestureDetector(
              onTap: () => onFilterSelected?.call(index, categoryId),
              child: _FilterTab(label: label, isSelected: isSelected),
            ),
          );
        }),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({required this.label, required this.isSelected});

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final textStyle = AppTypography.bodyMedium.copyWith(
      fontSize: 14.sp,
      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      color: isSelected ? Colors.white : const Color(0xFF696969),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textStyle),
        SizedBox(height: 6.h),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          height: 2.h,
          width: isSelected ? 33.w : 0,
          decoration: isSelected
              ? BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.dashboardPink,
                      AppColors.dashboardOrange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(100.r),
                )
              : null,
        ),
      ],
    );
  }
}

class _RoomsSectionTitle extends StatelessWidget {
  const _RoomsSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.h3.copyWith(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.data,
    required this.localizations,
    this.onTap,
  });

  final _CategoryCardData data;
  final AppLocalizations localizations;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = localizations.translate(data.titleKey) ?? data.titleKey;
    final roomsLabel =
        (localizations.translate('socialRoomsCategoryRoomsCount') ??
                '{count} Rooms')
            .replaceAll('{count}', data.roomsCount.toString());

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 75.h,
        padding: EdgeInsets.only(left: 22.w, right: 20.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: LinearGradient(
            colors: data.gradientColors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFF111111).withValues(alpha: 0.52),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                roomsLabel,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingActivityCard extends StatelessWidget {
  const _TrendingActivityCard({
    required this.data,
    required this.localizations,
  });

  final _TrendingActivityData data;
  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final title = localizations.translate(data.titleKey) ?? data.titleKey;
    final joinLabel =
        localizations.translate('socialRoomsJoinNow') ?? 'Join now';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6.r),
                topRight: Radius.circular(6.r),
              ),
              child: Image.asset(
                data.imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: 9.w,
              top: 12.h,
              right: 9.w,
              bottom: 12.h,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1D1D),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(6.r),
                bottomRight: Radius.circular(6.r),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 8.h),
                Center(
                  child: Container(
                    height: 29.h,
                    width: 108.w,
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDADADA).withValues(alpha: 0.36),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Center(
                      child: Text(
                        joinLabel,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCardData {
  _CategoryCardData({
    required this.titleKey,
    required this.roomsCount,
    required this.gradientColors,
    this.emoji,
    this.image,
  });

  final String titleKey;
  final int roomsCount;
  final List<Color> gradientColors;
  final String? emoji;
  final String? image;
}

class _TrendingActivityData {
  const _TrendingActivityData({
    required this.titleKey,
    required this.imagePath,
  });

  final String titleKey;
  final String imagePath;
}
