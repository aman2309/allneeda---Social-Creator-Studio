import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/services_drawer.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/grocery_category.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/grocery_item.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/grocery_category_provider.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/grocery_item_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

class GroceryEssentialsPage extends StatefulWidget {
  const GroceryEssentialsPage({super.key});

  @override
  State<GroceryEssentialsPage> createState() => _GroceryEssentialsPageState();
}

class _GroceryEssentialsPageState extends State<GroceryEssentialsPage> {
  int? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final provider = di.sl<GroceryCategoryProvider>();
            provider.loadGroceryCategories();
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => di.sl<GroceryItemProvider>()),
      ],
      child: Consumer2<GroceryCategoryProvider, GroceryItemProvider>(
        builder: (context, categoryProvider, itemProvider, _) {
          return Scaffold(
            backgroundColor: Colors.white,
            drawer: const ServicesDrawer(),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const ServicesAppBar(
                    useSliver: false,
                    locationName: 'New York',
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 16.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PageHeader(
                            title:
                                localizations?.groceryTitle ??
                                'Grocery Essentials',
                          ),
                          SizedBox(height: 24.h),
                          Text(
                            localizations?.groceryCategoriesTitle ??
                                'Grocery Categories',
                            style: AppTypography.h3.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          if (categoryProvider.isLoading)
                            SizedBox(
                              height: 118.h,
                              child: const Center(
                                child: ThemedLoader(),
                              ),
                            )
                          else if (categoryProvider.error != null)
                            SizedBox(
                              height: 118.h,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Failed to load categories',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    TextButton(
                                      onPressed: () => categoryProvider
                                          .loadGroceryCategories(),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              height: 118.h,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (context, index) {
                                  final category =
                                      categoryProvider.categories[index];
                                  final isSelected =
                                      _selectedCategoryId ==
                                      category.groceryCategoryId;
                                  return _CategoryCard(
                                    category: category,
                                    isSelected: isSelected,
                                    onTap: () {
                                      if (category.groceryCategoryId != null) {
                                        setState(() {
                                          _selectedCategoryId =
                                              category.groceryCategoryId;
                                        });
                                        itemProvider.loadGroceryItemsByCategory(
                                          categoryId:
                                              category.groceryCategoryId!,
                                        );
                                      }
                                    },
                                  );
                                },
                                separatorBuilder: (_, __) =>
                                    SizedBox(width: 16.w),
                                itemCount: categoryProvider.categories.length,
                              ),
                            ),
                          SizedBox(height: 24.h),
                          _SearchBar(
                            placeholder:
                                localizations?.grocerySearchPlaceholder ??
                                'Search food, grocery or etc',
                            onTap: () => context.push(AppRoutes.searchFood),
                          ),
                          SizedBox(height: 18.h),
                          _FiltersRow(
                            filters: [
                              localizations?.groceryFilterRatings ?? 'Ratings',
                              localizations?.groceryFilterUnder30 ??
                                  'Under 30 min',
                              localizations?.groceryFilterPrice ?? 'Price',
                              localizations?.groceryFilterLocal ?? 'Local',
                            ],
                          ),
                          SizedBox(height: 28.h),
                          if (_selectedCategoryId != null) ...[
                            Text(
                              localizations?.groceryAllStoresTitle ??
                                  'Grocery Items',
                              style: AppTypography.h3.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                            SizedBox(height: 18.h),
                            if (itemProvider.isLoading)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: ThemedLoader(),
                                ),
                              )
                            else if (itemProvider.error != null)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Failed to load items',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.error,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      TextButton(
                                        onPressed: () {
                                          if (_selectedCategoryId != null) {
                                            itemProvider
                                                .loadGroceryItemsByCategory(
                                                  categoryId:
                                                      _selectedCategoryId!,
                                                );
                                          }
                                        },
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else if (itemProvider.items.isEmpty)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: Text(
                                    'No items available in this category',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.lightBlack,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...itemProvider.items.asMap().entries.map((
                                entry,
                              ) {
                                final index = entry.key;
                                final item = entry.value;
                                final subtitle = item.deliveryTime != null
                                    ? item.deliveryTime!
                                    : localizations?.groceryStoreDeliveryInfo ??
                                          '\$0 delivery fee over \$40, by 11:11 AM or faster delivery in 32 min.';
                                return Column(
                                  children: [
                                    _GroceryItemTile(
                                      item: item,
                                      subtitle: subtitle,
                                    ),
                                    if (index != itemProvider.items.length - 1)
                                      Padding(
                                        padding: EdgeInsets.only(top: 12.h),
                                        child: Divider(
                                          height: 1.h,
                                          color: const Color(0xFFE8E8E8),
                                        ),
                                      ),
                                  ],
                                );
                              }),
                          ] else ...[
                            Text(
                              localizations?.groceryAllStoresTitle ??
                                  'Select a category to view items',
                              style: AppTypography.h3.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                            SizedBox(height: 18.h),
                            Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Text(
                                  'Please select a category above to view grocery items',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: const Color(0xFF6D6D6D),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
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
        },
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title});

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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    this.isSelected = false,
    this.onTap,
  });

  final GroceryCategory category;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = SizedBox(
      width: 96.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 78.w,
            width: 78.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              color: isSelected
                  ? AppColors.brandRed.withOpacity(0.1)
                  : const Color(0xFFF5F5F5),
              border: isSelected
                  ? Border.all(color: AppColors.brandRed, width: 2.w)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12.r,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.r),
              child:
                  category.coverImage != null && category.coverImage!.isNotEmpty
                  ? Image.network(
                      category.coverImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Text('🛍️', style: TextStyle(fontSize: 32.sp)),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: ThemedLoader(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    )
                  : Center(
                      child: Text('🛍️', style: TextStyle(fontSize: 32.sp)),
                    ),
            ),
          ),
          SizedBox(height: 6.h),
          Flexible(
            child: Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return child;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}

class _GroceryItemTile extends StatelessWidget {
  const _GroceryItemTile({required this.item, required this.subtitle});

  final GroceryItem item;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
        '${AppRoutes.groceryStoreDetail}?storeName=${Uri.encodeComponent(item.name)}',
      ),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: item.itemImage != null && item.itemImage!.isNotEmpty
                  ? Image.network(
                      item.itemImage!,
                      width: 44.w,
                      height: 44.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 44.w,
                          height: 44.w,
                          color: const Color(0xFFF5F5F5),
                          child: Icon(
                            Icons.image_outlined,
                            size: 24.w,
                            color: const Color(0xFF8F8F8F),
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: 44.w,
                          height: 44.w,
                          color: const Color(0xFFF5F5F5),
                          child: Center(
                            child: ThemedLoader(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 44.w,
                      height: 44.w,
                      color: const Color(0xFFF5F5F5),
                      child: Icon(
                        Icons.image_outlined,
                        size: 24.w,
                        color: const Color(0xFF8F8F8F),
                      ),
                    ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: const Color(0xFF6D6D6D),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.favorite_border,
                size: 22.w,
                color: AppColors.lightBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.placeholder, this.onTap});

  final String placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Container(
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
            child: Text(
              placeholder,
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
    );

    if (onTap == null) {
      return child;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow({required this.filters});

  final List<String> filters;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters
            .map(
              (label) => Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28.r),
                    border: Border.all(
                      color: const Color(0xFFE8E8E8),
                      width: 1.w,
                    ),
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
              ),
            )
            .toList(),
      ),
    );
  }
}
