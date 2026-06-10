import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/search_keywords_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_drawer.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/restaurant_item.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/restaurant_item_provider.dart';

import 'food_store_detail_page.dart';
import 'widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class SearchFoodPage extends StatefulWidget {
  const SearchFoodPage({super.key});

  @override
  State<SearchFoodPage> createState() => _SearchFoodPageState();
}

class _SearchFoodPageState extends State<SearchFoodPage> {
  late RestaurantItemProvider _restaurantItemProvider;
  final TextEditingController _searchController = TextEditingController();
  List<String> _recentKeywords = [];
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _restaurantItemProvider = sl<RestaurantItemProvider>();
    _loadRecentKeywords();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecentKeywords() async {
    final keywords = await SearchKeywordsStorage.getRecentKeywords();
    setState(() {
      _recentKeywords = keywords;
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    // Save to recent keywords
    await SearchKeywordsStorage.addKeyword(query);
    await _loadRecentKeywords();

    // Perform search
    setState(() {
      _hasSearched = true;
    });

    await _restaurantItemProvider.searchItems(searchQuery: query, limit: 100);
  }

  void _onKeywordTap(String keyword) {
    _searchController.text = keyword;
    _performSearch(keyword);
  }

  _FoodCardViewData _convertToFoodCardViewData(RestaurantItem item) {
    // Parse delivery time to extract minutes
    int deliveryMinutes = 30; // default
    if (item.deliveryTime != null) {
      final match = RegExp(r'(\d+)').firstMatch(item.deliveryTime!);
      if (match != null) {
        deliveryMinutes = int.tryParse(match.group(1)!) ?? 30;
      }
    }

    return _FoodCardViewData(
      name: item.name,
      rating: item.rating?.toStringAsFixed(1) ?? '0.0',
      cookTime: '$deliveryMinutes Mins',
      price: item.unitPrice.toInt(),
      imageAsset:
          'assets/images/food/food_chicken_burger.png', // Fallback image
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const ServicesDrawer(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false, locationName: 'New York'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchHeader(
                      title: localizations?.searchTitle ?? 'Search',
                    ),
                    SizedBox(height: 20.h),
                    _SearchInput(
                      controller: _searchController,
                      placeholder:
                          localizations?.searchInputPlaceholder ?? 'Burger',
                      onSearch: _performSearch,
                    ),
                    SizedBox(height: 24.h),
                    if (_recentKeywords.isNotEmpty) ...[
                      Text(
                        localizations?.searchRecentKeywordsTitle ??
                            'Recent Keywords',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 12.w,
                        runSpacing: 12.h,
                        children: _recentKeywords
                            .map(
                              (keyword) => _KeywordChip(
                                label: keyword,
                                onTap: () => _onKeywordTap(keyword),
                              ),
                            )
                            .toList(),
                      ),
                      SizedBox(height: 28.h),
                    ],
                    if (_hasSearched) ...[
                      Text(
                        localizations?.searchResultsTitle ?? 'Search Results',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      SizedBox(height: 18.h),
                      ListenableBuilder(
                        listenable: _restaurantItemProvider,
                        builder: (context, _) {
                          if (_restaurantItemProvider.isLoading) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: ThemedLoader(),
                              ),
                            );
                          }

                          final items = _restaurantItemProvider.items;

                          if (items.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.h),
                                child: Text(
                                  'No results found',
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontSize: 14.sp,
                                    color: AppColors.lightBlack,
                                  ),
                                ),
                              ),
                            );
                          }

                          return _FoodsCard(
                            title: localizations?.searchFoodsTitle ?? 'Foods',
                            foods: items
                                .map((item) => _convertToFoodCardViewData(item))
                                .toList(),
                          );
                        },
                      ),
                    ],
                    if (!_hasSearched)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.h),
                          child: Text(
                            'Search for food items',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.lightBlack.withOpacity(0.5),
                            ),
                          ),
                        ),
                      ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: -1,
        onTap: (index) {
          context.go('${AppRoutes.mainNavigation}?index=$index');
        },
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.arrow_back,
              size: 18.w,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Text(
            title,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchInput extends StatelessWidget {
  const _SearchInput({
    required this.controller,
    required this.placeholder,
    required this.onSearch,
  });

  final TextEditingController controller;
  final String placeholder;
  final Function(String) onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54.h,
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFE3E3E3), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 18.w),
          Icon(
            Icons.search_rounded,
            size: 20.w,
            color: const Color(0xFF8F8F8F),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: AppTypography.bodySmall.copyWith(
                  fontSize: 14.sp,
                  color: const Color(0xFF8F8F8F),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: AppTypography.bodySmall.copyWith(
                fontSize: 14.sp,
                color: AppColors.lightBlack,
              ),
              onSubmitted: onSearch,
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              controller.clear();
            },
            icon: Icon(
              Icons.close_rounded,
              size: 18.w,
              color: const Color(0xFF8F8F8F),
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }
}

class _KeywordChip extends StatelessWidget {
  const _KeywordChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(color: const Color(0xFFE3E3E3), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
      ),
    );
  }
}

class _FoodsCard extends StatelessWidget {
  const _FoodsCard({required this.title, required this.foods});

  final String title;
  final List<_FoodCardViewData> foods;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 18.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 16.w) / 2;
              return Wrap(
                spacing: 16.w,
                runSpacing: 15.h,
                children: foods
                    .map(
                      (food) => SizedBox(
                        width: cardWidth,
                        child: _FoodMenuCard(
                          item: food.toFoodStoreMenuItem(),
                          l10n: AppLocalizations.of(context)!,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FoodMenuCard extends StatelessWidget {
  const _FoodMenuCard({required this.item, required this.l10n});

  final FoodStoreMenuItem item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        return Container(
          height: 168.995.h,
          width: cardWidth,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r)),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 41.06.h,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 127.931.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDA1414), Color(0xFFB30B0B)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(12.r),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: (cardWidth - 71.073.w) / 2,
                top: 0,
                child: Container(
                  width: 71.073.w,
                  height: 70.283.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF6CD19),
                    border: Border.all(
                      color: const Color(0xFFFCC606),
                      width: 1.579.w,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    item.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFF6CD19),
                        child: Icon(
                          Icons.image_outlined,
                          size: 30.w,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                left: 7.06.w,
                right: 7.06.w,
                top: 72.94.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 10.h, bottom: 5.h),
                      width: 100.w,
                      child: Text(
                        item.title,
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.0,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: 3.137.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '⭐ ${item.rating.toStringAsFixed(1)}',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 10.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          '🕒 ${item.deliveryMinutes} mins',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 10.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 10.98.w,
                right: 10.98.w,
                bottom: 12.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹ ${item.price}',
                      style: AppTypography.h3.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFCC606),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        showAddToCartSheet(
                          context: context,
                          basePrice: item.price,
                          onCheckout: () => context.push(AppRoutes.openCart),
                        );
                      },
                      child: Container(
                        width: 23.529.w,
                        height: 23.529.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCC606),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.add, size: 15.w, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FoodCardViewData {
  const _FoodCardViewData({
    required this.name,
    required this.rating,
    required this.cookTime,
    required this.price,
    required this.imageAsset,
  });

  final String name;
  final String rating;
  final String cookTime;
  final int price;
  final String imageAsset;

  String get displayPrice => '₹ $price';

  FoodStoreMenuItem toFoodStoreMenuItem() {
    final ratingValue = double.tryParse(rating) ?? 4.5;
    final cookTimeMinutes =
        int.tryParse(cookTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 30;
    return FoodStoreMenuItem(
      title: name,
      price: price,
      rating: ratingValue,
      deliveryMinutes: cookTimeMinutes,
      imageAsset: imageAsset,
      offers: {FoodOfferOption.delivery},
    );
  }
}
