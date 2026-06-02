import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/add_to_cart_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/shopping/domain/entities/item_category.dart';
import 'package:mr_amani_customer_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:mr_amani_customer_app/features/shopping/presentation/providers/item_category_provider.dart';
import 'package:mr_amani_customer_app/features/shopping/presentation/providers/shopping_provider.dart';
import 'package:provider/provider.dart';

class ShoppingDealsPage extends StatefulWidget {
  const ShoppingDealsPage({super.key});

  @override
  State<ShoppingDealsPage> createState() => _ShoppingDealsPageState();
}

class _ShoppingDealsPageState extends State<ShoppingDealsPage> {
  int _selectedCategoryIndex = 0;
  bool _hasLoadedCategories = false;
  bool _hasLoadedItems = false;
  bool _hasLoadedTodayDeals = false;
  bool _hasLoadedHotDeals = false;

  static final List<_FilterOption> _filters = [
    const _FilterOption(
      label: 'Ratings',
      leadingIcon: Icons.star_rounded,
      showDropdown: true,
      isActive: true,
    ),
    const _FilterOption(label: 'Under 30 min'),
    const _FilterOption(label: 'Price', showDropdown: true),
  ];

  static final List<_PrimaryDealProduct> _mobilesDeals = [
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/iphone_15_128gb.png',
      title: 'iPhone 15 – 128GB',
      subtitle: 'New Launch',
      currentPrice: '₹ 120,000',
      originalPrice: '₹ 120024',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/blackberry_450.png',
      title: 'Blackberry 450',
      subtitle: 'New Launch',
      currentPrice: '₹ 120,000',
      originalPrice: '₹ 120024',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/iphone_14_pro_max.png',
      title: 'iPhone 14 Pro Max',
      subtitle: 'New Launch',
      currentPrice: '₹ 120,000',
      originalPrice: '₹ 120024',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/galaxy_s24_ultra.png',
      title: 'Galaxy S24 Ultra',
      subtitle: 'New Launch',
      currentPrice: '₹ 120,000',
      originalPrice: '₹ 120024',
    ),
  ];

  static final List<_PrimaryDealProduct> _homeKitchenDeals = [
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/home_kitchen_mixer.png',
      title: 'Stand Mixer Pro',
      subtitle: 'New Launch',
      currentPrice: '₹ 3,499',
      originalPrice: '₹ 3,999',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/prestige_sandwich_maker.png',
      title: 'Sandwich Maker',
      subtitle: 'New Launch',
      currentPrice: '₹ 899',
      originalPrice: '₹ 1,199',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/home_kitchen_cookware.png',
      title: 'Cookware Set',
      subtitle: 'New Launch',
      currentPrice: '₹ 2,299',
      originalPrice: '₹ 2,799',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/home_kitchen_dinnerware.png',
      title: 'Dinnerware Set',
      subtitle: 'New Launch',
      currentPrice: '₹ 1,499',
      originalPrice: '₹ 1,999',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/home_kitchen_appliance.png',
      title: 'Kitchen Appliance',
      subtitle: 'New Launch',
      currentPrice: '₹ 1,799',
      originalPrice: '₹ 2,299',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/home_kitchen_storage.png',
      title: 'Storage Containers',
      subtitle: 'New Launch',
      currentPrice: '₹ 599',
      originalPrice: '₹ 899',
    ),
  ];

  static final List<_PrimaryDealProduct> _fashionDeals = [
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/fashion_blue_denim_jacket.png',
      title: 'Blue Denim Jacket',
      subtitle: 'New Launch',
      currentPrice: '₹ 999',
      originalPrice: '₹ 1,224',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/fashion_symbol_men_sleeve.png',
      title: 'Symbol Men Sleeve',
      subtitle: 'New Launch',
      currentPrice: '₹ 299',
      originalPrice: '₹ 350',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/fashion_tshirt_crew_neck.png',
      title: 'T-shirt Crew Neck',
      subtitle: 'New Launch',
      currentPrice: '₹ 125',
      originalPrice: '₹ 150',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/fashion_khaki_cargo_pants.png',
      title: 'Khaki Cargo pants',
      subtitle: 'New Launch',
      currentPrice: '₹ 300',
      originalPrice: '₹ 252',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/fashion_bermuda_shorts.png',
      title: 'Bermuda shorts',
      subtitle: 'New Launch',
      currentPrice: '₹ 275',
      originalPrice: '₹ 275',
    ),
  ];

  static final List<_PrimaryDealProduct> _footwearDeals = [
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/footwear_air_jordan_nike.png',
      title: 'Air Jordan Nike',
      subtitle: 'New Launch',
      currentPrice: '₹ 999',
      originalPrice: '₹ 1,224',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/footwear_adidas_sneakers.png',
      title: 'Adidas Sneakers',
      subtitle: 'New Launch',
      currentPrice: '₹ 299',
      originalPrice: '₹ 350',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/footwear_all_star_sneakers.png',
      title: 'All Star Sneakers',
      subtitle: 'New Launch',
      currentPrice: '₹ 125',
      originalPrice: '₹ 150',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/footwear_new_balance_shoe.png',
      title: 'New Balance Shoe',
      subtitle: 'New Launch',
      currentPrice: '₹ 300',
      originalPrice: '₹ 252',
    ),
    const _PrimaryDealProduct(
      imageAsset: 'assets/images/shopping/footwear_men_shoes_brown.png',
      title: 'Men shoes, brown',
      subtitle: 'New Launch',
      currentPrice: '₹ 275',
      originalPrice: '₹ 275',
    ),
  ];

  static final List<_CarouselDealItem> _hotSales = [
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/iphone_15_blue.png',
      title: 'iPhone 15 128GB (Blue)',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/macbook_air_m1.png',
      title: 'Macbook Air M1',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/sony_wh_1000xm5.png',
      title: 'Sony WH/1000XM5',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/huawei_freebuds_4i.png',
      title: 'FreeBuds Huawei',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/veirdo_hoodie.png',
      title: 'Veirdo Men\'s Solid Hooded Neck Hoodie',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/adidas_sports_shoe.png',
      title: 'Adidas Sports Shoe',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/apple_watch_series_3.png',
      title: 'Apple Watch Series 3',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/hm_hoodie.png',
      title: 'H&M Men Black Relaxed Fit Hoodie (M)',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/nintendo_switch_oled.png',
      title: 'Nintendo Switch OLED Model White Joy-Con',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
  ];

  static final List<_CarouselDealItem> _todayDeals = [
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/prestige_sandwich_maker.png',
      title: 'Prestige Sandwich Maker – 2 Slice (Black)',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/huawei_freebuds_4i.png',
      title: 'FreeBuds Huawei',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/adidas_sports_shoe.png',
      title: 'Adidas Sports Shoe',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/apple_watch_series_3.png',
      title: 'Apple Watch Series 3',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/hm_hoodie.png',
      title: 'H&M Men Black Relaxed Fit Hoodie (M)',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/nintendo_switch_oled.png',
      title: 'Nintendo Switch OLED Model White Joy-Con',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/veirdo_hoodie.png',
      title: 'Veirdo Men\'s Solid Hooded Neck Hoodie',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/sony_wh_1000xm5.png',
      title: 'Sony WH/1000XM5',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
    const _CarouselDealItem(
      imageAsset: 'assets/images/shopping/macbook_air_m1.png',
      title: 'Macbook Air M1',
      subtitle: 'Price: \$900 (MRP \$1,100)',
      badge: '🔥 Best Seller',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<ItemCategoryProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<ShoppingProvider>()),
      ],
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer2<ItemCategoryProvider, ShoppingProvider>(
            builder: (context, categoryProvider, shoppingProvider, _) {
              // Load categories on first build
              if (!_hasLoadedCategories) {
                _hasLoadedCategories = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  categoryProvider.loadCategories(
                    page: 1,
                    limit: 10,
                    status: true,
                    sortBy: 'created_at',
                    sortOrder: 'desc',
                  );
                });
              }

              // Load items when category is selected
              if (_hasLoadedCategories &&
                  categoryProvider.categories.isNotEmpty &&
                  !_hasLoadedItems) {
                _hasLoadedItems = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final selectedCategory =
                      categoryProvider.categories[_selectedCategoryIndex];
                  shoppingProvider.loadItemsByCategoryId(
                    categoryId: selectedCategory.itemCategoryId,
                    page: 1,
                    limit: 10,
                  );
                });
              }

              // Load today deals on first build
              if (!_hasLoadedTodayDeals) {
                _hasLoadedTodayDeals = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  shoppingProvider.loadTodayDealsItems(page: 1, limit: 10);
                });
              }

              // Load hot deals on first build
              if (!_hasLoadedHotDeals) {
                _hasLoadedHotDeals = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  shoppingProvider.loadHotDealsItems(page: 1, limit: 10);
                });
              }

              if (categoryProvider.isLoading) {
                return const Center(child: LoadingIndicator());
              }

              if (categoryProvider.error != null) {
                return AppErrorWidget(
                  failure: categoryProvider.error!,
                  onRetry: () {
                    categoryProvider.loadCategories(
                      page: 1,
                      limit: 10,
                      status: true,
                      sortBy: 'created_at',
                      sortOrder: 'desc',
                    );
                  },
                );
              }

              return Column(
                children: [
                  const ServicesAppBar(
                    useSliver: false,
                    locationName: 'New York',
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 18.h),
                          _buildHeader(context),
                          SizedBox(height: 16.h),
                          _buildSearchBar(context),
                          SizedBox(height: 16.h),
                          _buildFilterRow(),
                          SizedBox(height: 10.h),
                          _buildCategoryScroller(
                            categoryProvider.categories,
                            categoryProvider,
                            shoppingProvider,
                          ),
                          SizedBox(height: 26.h),
                          _buildPrimaryDealsSection(
                            categoryProvider,
                            shoppingProvider,
                          ),
                          SizedBox(height: 28.h),
                          _buildHotDealsCarousel(
                            title: 'Hot sales',
                            shoppingProvider: shoppingProvider,
                          ),
                          SizedBox(height: 28.h),
                          _buildTodayDealsCarousel(
                            title: 'Today\'s Deals',
                            shoppingProvider: shoppingProvider,
                          ),
                          SizedBox(height: 100.h),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: 0,
          onTap: (index) {
            context.go('${AppRoutes.mainNavigation}?index=$index');
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
        Text(
          'Shopping Deals',
          style: AppTypography.h3.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(AppRoutes.shoppingSearch);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF9F9F9), Color(0xFFEDEDED)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.grey, width: 01.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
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
              child: Text(
                'Search food, grocery or etc',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: const Color(0xFF8F8F8F),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return SizedBox(
      height: 44.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isActive = filter.isActive;
          final borderColor = const Color(0xFFD9D9D9);
          final textColor = AppColors.lightBlack;
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 0.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(color: borderColor, width: 1.w),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.promotionGreen.withOpacity(0.12),
                        blurRadius: 12.r,
                        offset: Offset(0, 6.h),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (filter.leadingIcon != null) ...[
                  Icon(filter.leadingIcon, size: 16.w, color: textColor),
                  SizedBox(width: 6.w),
                ],
                Text(
                  filter.label,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    height: 1.3,
                  ),
                ),
                if (filter.showDropdown) ...[
                  SizedBox(width: 6.w),
                  Icon(Icons.expand_more, size: 16.w, color: textColor),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryScroller(
    List<ItemCategory> categories,
    ItemCategoryProvider categoryProvider,
    ShoppingProvider shoppingProvider,
  ) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 104.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: 18.w),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isActive = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryIndex = index;
                _hasLoadedItems = false;
              });
              // Load items for selected category
              shoppingProvider.loadItemsByCategoryId(
                categoryId: category.itemCategoryId,
                page: 1,
                limit: 10,
              );
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 66.w,
                  height: 66.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32.r),
                    border: Border.all(
                      color: isActive
                          ? AppColors.promotionGreen
                          : const Color(0xFFE2E2E2),
                      width: 2.w,
                    ),
                    color: Colors.white,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.promotionGreen.withOpacity(0.2),
                              blurRadius: 12.r,
                              offset: Offset(0, 6.h),
                            ),
                          ]
                        : [],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30.r),
                    child: category.image != null && category.image!.isNotEmpty
                        ? Image.network(
                            category.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.category_outlined,
                                  size: 30.w,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.category_outlined,
                              size: 30.w,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  width: 88.w,
                  child: Text(
                    category.categoryName.contains('&')
                        ? category.categoryName.replaceAll(' & ', '\n')
                        : category.categoryName,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDealsCarousel({
    required String title,
    required List<_CarouselDealItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.h3.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
            ),
            Container(
              width: 46.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        SizedBox(
          height: 250.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: items.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildCarouselCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHotDealsCarousel({
    required String title,
    required ShoppingProvider shoppingProvider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.h3.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
            ),
            Container(
              width: 46.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        if (shoppingProvider.isLoadingHotDeals)
          SizedBox(
            height: 250.h,
            child: const Center(child: LoadingIndicator()),
          )
        else if (shoppingProvider.hotDealsError != null)
          SizedBox(
            height: 250.h,
            child: Center(
              child: AppErrorWidget(
                failure: shoppingProvider.hotDealsError!,
                onRetry: () {
                  shoppingProvider.loadHotDealsItems(page: 1, limit: 10);
                },
              ),
            ),
          )
        else if (shoppingProvider.hotDealsItems.isEmpty)
          SizedBox(
            height: 250.h,
            child: Center(
              child: Text(
                'No hot deals available',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.lightBlack,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 250.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: shoppingProvider.hotDealsItems.length,
              separatorBuilder: (_, __) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                final item = shoppingProvider.hotDealsItems[index];
                return _buildHotDealCard(item);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildTodayDealsCarousel({
    required String title,
    required ShoppingProvider shoppingProvider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.h3.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
            ),
            Container(
              width: 46.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        if (shoppingProvider.isLoadingTodayDeals)
          SizedBox(
            height: 250.h,
            child: const Center(child: LoadingIndicator()),
          )
        else if (shoppingProvider.todayDealsError != null)
          SizedBox(
            height: 250.h,
            child: Center(
              child: AppErrorWidget(
                failure: shoppingProvider.todayDealsError!,
                onRetry: () {
                  shoppingProvider.loadTodayDealsItems(page: 1, limit: 10);
                },
              ),
            ),
          )
        else if (shoppingProvider.todayDealsItems.isEmpty)
          SizedBox(
            height: 250.h,
            child: Center(
              child: Text(
                'No today deals available',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.lightBlack,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 250.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: shoppingProvider.todayDealsItems.length,
              separatorBuilder: (_, __) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                final item = shoppingProvider.todayDealsItems[index];
                return _buildTodayDealCard(item);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildProductCardFromApi(ShoppingItem item) {
    String formatPrice(double price) {
      return '₹ ${price.toStringAsFixed(2)}';
    }

    String getProductUnit() {
      return 'piece';
    }

    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': item.name,
            'price': formatPrice(item.price),
            'originalPrice': formatPrice(item.price),
            'imageAsset': item.imageUrl ?? '',
            'badge': item.description ?? '',
            'images': [item.imageUrl ?? ''],
            'isProduct': true,
          },
        );
      },
      child: SizedBox(
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 41.69.h,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.promotionGreen,
                  borderRadius: BorderRadius.circular(16.215.r),
                ),
              ),
            ),
            Positioned(
              left: 25.w,
              top: 0,
              child: SizedBox(
                width: 84.w,
                height: 84.h,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? Image.network(
                          item.imageUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.image_outlined,
                                size: 40.w,
                                color: Colors.grey,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_outlined,
                            size: 40.w,
                            color: Colors.grey,
                          ),
                        ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 89.78.h,
              bottom: 40.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Text(
                      item.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  if (item.description != null && item.description!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Text(
                        item.description!,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  SizedBox(height: 4.h),
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              formatPrice(item.price),
                              style: AppTypography.h3.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20.h,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    showProductAddToCartSheet(
                      context: context,
                      price: formatPrice(item.price),
                      unit: getProductUnit(),
                      isProduct: true,
                      shoppingItemId: item.id,
                      serviceId:
                          item.serviceId ??
                          '695b78fbc9320bb1021db020', // Default Shopping Deals service ID
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.491.w,
                      vertical: 8.491.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.793.r),
                    ),
                    child: Text(
                      'Add to Cart',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.promotionGreen,
                      ),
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

  String _getCategoryTitle(int categoryIndex, List<ItemCategory> categories) {
    if (categoryIndex >= 0 && categoryIndex < categories.length) {
      return categories[categoryIndex].categoryName;
    }
    return 'Categories';
  }

  Widget _buildPrimaryDealsSection(
    ItemCategoryProvider categoryProvider,
    ShoppingProvider shoppingProvider,
  ) {
    final categoryTitle = _getCategoryTitle(
      _selectedCategoryIndex,
      categoryProvider.categories,
    );

    if (shoppingProvider.isLoading) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 18.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: categoryTitle,
              actionLabel: 'See all',
              onActionPressed: () {
                context.push(AppRoutes.mobilesAccessories);
              },
            ),
            SizedBox(height: 20.h),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: LoadingIndicator(),
              ),
            ),
          ],
        ),
      );
    }

    final items = shoppingProvider.shoppingItems;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 18.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: categoryTitle,
            actionLabel: 'See all',
            onActionPressed: () {
              context.push(AppRoutes.mobilesAccessories);
            },
          ),
          SizedBox(height: 20.h),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(20.h),
                child: Text(
                  'No items available',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 30.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: 134.w / 220.h,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildProductCardFromApi(item);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCarouselCard(_CarouselDealItem item) {
    return Container(
      width: 176.w,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFEDEDED), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 84.h,
            child: Center(
              child: Image.asset(
                item.imageAsset,
                fit: BoxFit.contain,
                width: 112.w,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                Flexible(
                  child: Text(
                    item.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 3.h),
                Flexible(
                  child: Text(
                    item.subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.sp,
                      color: const Color(0xFF6F6F6F),
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 3.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF9F0),
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Text(
                    item.badge,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.promotionGreen,
                    ),
                  ),
                ),
                Spacer(),
                SizedBox(
                  height: 32.h,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.promotionGreen,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Text(
                        'Add',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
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
        ],
      ),
    );
  }

  Widget _buildTodayDealCard(ShoppingItem item) {
    String formatPrice(double price) {
      return '₹ ${price.toStringAsFixed(2)}';
    }

    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': item.name,
            'price': formatPrice(item.price),
            'originalPrice': formatPrice(item.price),
            'imageAsset': item.imageUrl ?? '',
            'badge': item.description ?? 'Today Deal',
            'images': [item.imageUrl ?? ''],
            'isProduct': true,
          },
        );
      },
      child: Container(
        width: 176.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFFEDEDED), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 84.h,
              child: Center(
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.network(
                          item.imageUrl!,
                          fit: BoxFit.contain,
                          width: 112.w,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 112.w,
                              height: 84.h,
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.image_outlined,
                                size: 40.w,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        width: 112.w,
                        height: 84.h,
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.image_outlined,
                          size: 40.w,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Flexible(
                    child: Text(
                      item.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Flexible(
                    child: Text(
                      'Price: ${formatPrice(item.price)}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        color: const Color(0xFF6F6F6F),
                        height: 1.25,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF9F0),
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Text(
                      '🔥 Today Deal',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.promotionGreen,
                      ),
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      showProductAddToCartSheet(
                        context: context,
                        price: formatPrice(item.price),
                        unit: 'piece',
                        isProduct: true,
                        shoppingItemId: item.id,
                        serviceId: item.serviceId ?? '695b78fbc9320bb1021db020',
                      );
                    },
                    child: SizedBox(
                      height: 32.h,
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.promotionGreen,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Center(
                          child: Text(
                            'Add',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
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
      ),
    );
  }

  Widget _buildHotDealCard(ShoppingItem item) {
    String formatPrice(double price) {
      return '₹ ${price.toStringAsFixed(2)}';
    }

    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': item.name,
            'price': formatPrice(item.price),
            'originalPrice': formatPrice(item.price),
            'imageAsset': item.imageUrl ?? '',
            'badge': item.description ?? '🔥 Best Seller',
            'images': [item.imageUrl ?? ''],
            'isProduct': true,
          },
        );
      },
      child: Container(
        width: 176.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFFEDEDED), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 84.h,
              child: Center(
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.network(
                          item.imageUrl!,
                          fit: BoxFit.contain,
                          width: 112.w,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 112.w,
                              height: 84.h,
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.image_outlined,
                                size: 40.w,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        width: 112.w,
                        height: 84.h,
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.image_outlined,
                          size: 40.w,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Flexible(
                    child: Text(
                      item.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Flexible(
                    child: Text(
                      'Price: ${formatPrice(item.price)}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        color: const Color(0xFF6F6F6F),
                        height: 1.25,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF9F0),
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Text(
                      '🔥 Best Seller',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.promotionGreen,
                      ),
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      showProductAddToCartSheet(
                        context: context,
                        price: formatPrice(item.price),
                        unit: 'piece',
                        isProduct: true,
                        shoppingItemId: item.id,
                        serviceId: item.serviceId ?? '695b78fbc9320bb1021db020',
                      );
                    },
                    child: SizedBox(
                      height: 32.h,
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.promotionGreen,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Center(
                          child: Text(
                            'Add',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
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
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onActionPressed,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.h3.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionPressed,
            behavior: HitTestBehavior.opaque,
            child: Text(
              actionLabel!,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11.sp,
                color: Colors.black,
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterOption {
  const _FilterOption({
    required this.label,
    this.leadingIcon,
    this.showDropdown = false,
    this.isActive = false,
  });

  final String label;
  final IconData? leadingIcon;
  final bool showDropdown;
  final bool isActive;
}

class _PrimaryDealProduct {
  const _PrimaryDealProduct({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.currentPrice,
    required this.originalPrice,
  });

  final String imageAsset;
  final String title;
  final String subtitle;
  final String currentPrice;
  final String originalPrice;
}

class _CarouselDealItem {
  const _CarouselDealItem({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.badge,
  });

  final String imageAsset;
  final String title;
  final String subtitle;
  final String badge;
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({required this.product});

  final _PrimaryDealProduct product;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  String _getProductUnit() {
    final price = widget.product.currentPrice;
    if (price.contains('/')) {
      return price.split('/').last;
    }
    return 'piece';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.productDetail,
          extra: {
            'name': widget.product.title,
            'price': widget.product.currentPrice,
            'originalPrice': widget.product.originalPrice,
            'imageAsset': widget.product.imageAsset,
            'badge': widget.product.subtitle,
            'images': [widget.product.imageAsset],
            'isProduct': true,
          },
        );
      },
      child: SizedBox(
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 41.69.h,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.promotionGreen,
                  borderRadius: BorderRadius.circular(16.215.r),
                ),
              ),
            ),
            Positioned(
              left: 25.w,
              top: 0,
              child: SizedBox(
                width: 84.w,
                height: 84.h,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: Image.asset(
                    widget.product.imageAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.image_outlined,
                          size: 40.w,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 89.78.h,
              bottom: 40.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Text(
                      widget.product.title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Text(
                      widget.product.subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              '₹ ${widget.product.originalPrice}',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFC9C9C9),
                                decoration: TextDecoration.lineThrough,
                                decorationColor: const Color(0xFFC9C9C9),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              '₹ ${widget.product.currentPrice}',
                              style: AppTypography.h3.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20.h,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    showProductAddToCartSheet(
                      context: context,
                      price: widget.product.currentPrice,
                      unit: _getProductUnit(),
                      isProduct: true,
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.491.w,
                      vertical: 8.491.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.793.r),
                    ),
                    child: Text(
                      'Add to Cart',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.promotionGreen,
                      ),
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
