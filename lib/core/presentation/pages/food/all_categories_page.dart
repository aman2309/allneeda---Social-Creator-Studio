import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/food_store_detail_page.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class AllCategoriesPage extends StatelessWidget {
  const AllCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    final categories = [
      _FoodCategory(
        name: localizations?.foodCategoryPizzas ?? 'Pizzas',
        imageAsset: 'assets/images/food/categories/pizzas.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryBurgers ?? 'Burgers',
        imageAsset: 'assets/images/food/categories/burgers.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryTacos ?? 'Tacos',
        imageAsset: 'assets/images/food/categories/tacos.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryTandoori ?? 'Tandoori',
        imageAsset: 'assets/images/food/categories/tandoori.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryChinese ?? 'Chinese',
        imageAsset: 'assets/images/food/categories/chinese.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategorySalads ?? 'Salads',
        imageAsset: 'assets/images/food/categories/salads.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategorySouthIndian ?? 'South Indian',
        imageAsset: 'assets/images/food/categories/south_indian.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryNorthIndian ?? 'North Indian',
        imageAsset: 'assets/images/food/categories/north_indian.png',
      ),
      _FoodCategory(
        name:
            localizations?.foodCategorySandwichesWraps ?? 'Sandwiches & Wraps',
        imageAsset: 'assets/images/food/categories/sandwiches_wraps.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryMomos ?? 'Momos',
        imageAsset: 'assets/images/food/categories/momos.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryBiryani ?? 'Biryani',
        imageAsset: 'assets/images/food/categories/biryani.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryDessert ?? 'Dessert',
        imageAsset: 'assets/images/food/categories/dessert.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryJuices ?? 'Juices',
        imageAsset: 'assets/images/food/categories/juices.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryCakes ?? 'Cakes',
        imageAsset: 'assets/images/food/categories/cakes.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryIceCream ?? 'Ice Cream',
        imageAsset: 'assets/images/food/categories/ice_cream.png',
      ),
      _FoodCategory(
        name: localizations?.foodCategoryTeaCoffee ?? 'Tea , Coffee',
        imageAsset: 'assets/images/food/categories/tea_coffee.png',
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ServicesAppBar(useSliver: false),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 24.w,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(width: 20.w),
                  Expanded(
                    child: Text(
                      localizations?.allCategories ?? 'All Categories',
                      textAlign: TextAlign.center,
                      style: AppTypography.h3.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF303030),
                      ),
                    ),
                  ),
                  SizedBox(width: 44.w),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.13),
                      blurRadius: 12.r,
                      offset: Offset(0, 0),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(26.w),
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 33.w,
                      mainAxisSpacing: 20.h,
                      childAspectRatio: 0.7,
                      mainAxisExtent: 100.h,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _CategoryCard(category: category);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          context.go('${AppRoutes.mainNavigation}?index=$index');
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final _FoodCategory category;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () {
        if (localizations != null) {
          final args = FoodStoreDetailArgs(
            storeName: localizations.orderNowStoreName,
            categoryTitle: category.name,
            menuItems: const [], // Empty list, will be loaded from API
            // Note: Hardcoded categories don't have IDs, so API won't be called
            // This page should be updated to use real category data from API
            restaurantItemCategoryId: null,
          );
          context.push(AppRoutes.foodStoreDetail, extra: args);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.h,
            height: 100.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFF8A50), Color(0xFF910D0D)],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 5.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.asset(
                    category.imageAsset,
                    width: 64.w,
                    height: 64.w,
                    fit: BoxFit.cover,
                    frameBuilder:
                        (context, child, frame, wasSynchronouslyLoaded) {
                          if (wasSynchronouslyLoaded) {
                            return child;
                          }
                          return frame != null
                              ? child
                              : Container(
                                  width: 64.w,
                                  height: 64.w,
                                  color: Colors.transparent,
                                  child: Center(
                                    child: SizedBox(
                                      width: 24.w,
                                      height: 24.w,
                                      child: ThemedLoader(
                                        color: Colors.white.withOpacity(0.5),
                                        strokeWidth: 2.w,
                                      ),
                                    ),
                                  ),
                                );
                        },
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('Error loading image: ${category.imageAsset}');
                      debugPrint('Error: $error');
                      return Container(
                        width: 64.w,
                        height: 64.w,
                        color: Colors.transparent,
                        child: Icon(
                          Icons.fastfood,
                          color: Colors.white,
                          size: 32.w,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 3.h),
                SizedBox(
                  width: 80.w,
                  child: Text(
                    category.name,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

class _FoodCategory {
  const _FoodCategory({required this.name, required this.imageAsset});

  final String name;
  final String imageAsset;
}
