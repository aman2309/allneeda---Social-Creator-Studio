import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/widgets/home/food_section.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/services_drawer.dart';
import 'package:provider/provider.dart';

import '../../../../features/services/presentation/providers/services_provider.dart';

/// Service dashboard page with all service categories and offerings
class ServicesDashboardPage extends StatefulWidget {
  const ServicesDashboardPage({super.key});

  @override
  State<ServicesDashboardPage> createState() => _ServicesDashboardPageState();
}

class _ServicesDashboardPageState extends State<ServicesDashboardPage> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    // Load services after the first frame to ensure context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasInitialized) {
        _hasInitialized = true;
        context.read<ServicesProvider>().loadServices();
      }
    });
  }

  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;
    context.read<ServicesProvider>().loadServices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      drawer: const ServicesDrawer(),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar with location and icons
            const ServicesAppBar(locationName: 'New York'),

            // Allneeda Viral Banner
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: _buildViralBanner(),
              ),
            ),

            // Category Grid
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: _buildCategoryGrid(),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _buildSearchBar(),
              ),
            ),

            // Food Section
            SliverToBoxAdapter(
              child: FoodSection(
                title: 'Food you may like',
                items: _getFoodItems(),
              ),
            ),

            // Deals Section
            SliverToBoxAdapter(
              child: FoodSection(
                title: 'Grab your deal',
                subtitle: 'Shop by Type / Collection:',
                items: _getDealsItems(context),
              ),
            ),

            // Featured Products Section
            SliverToBoxAdapter(
              child: FoodSection(
                title: 'Featured products for you',
                subtitle: 'Shop by Type / Collection:',
                items: _getFeaturedItems(),
              ),
            ),

            // IT Services Section
            SliverToBoxAdapter(
              child: FoodSection(
                title: '💻 IT Services',
                subtitle: 'Browse by Skill / Role:',
                items: _getITServicesItems(),
              ),
            ),

            // Home Services Section
            SliverToBoxAdapter(
              child: FoodSection(
                title: '🧑 Home Services',
                subtitle: 'Browse by Skill / Role:',
                items: _getHomeServicesItems(),
              ),
            ),

            // Bottom spacing
            SliverToBoxAdapter(child: SizedBox(height: 80.h)),
          ],
        ),
      ),
    );
  }

  Widget _buildViralBanner() {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.socialNavigation),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Image.asset(
          'assets/images/home_banner.png',
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.searchFood),
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: Color(0xffE7E7E7),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 2.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: 20.w),
            Icon(Icons.search, color: const Color(0xFFAEAEAE), size: 20.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Search food, grocery or etc',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: const Color(0xFFAEAEAE),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return Consumer<ServicesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.services.isEmpty) {
          return Center(
            child: SizedBox(
              width: 24.w,
              height: 24.w,
              child: const ThemedLoader(strokeWidth: 2),
            ),
          );
        }

        if (provider.services.isEmpty) {
          return const SizedBox.shrink();
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 109.w / 113.h,
          ),
          itemCount: provider.services.length,
          itemBuilder: (context, index) {
            final service = provider.services[index];
            final onTap = _getOnTapForService(service.serviceId);
            return _buildCategoryCard(
              imageUrl: service.emozji ?? '',
              label: service.name,
              onTap: onTap,
            );
          },
        );
      },
    );
  }

  VoidCallback? _getOnTapForService(int? serviceId) {
    switch (serviceId) {
      case 1:
        return () => context.push(AppRoutes.foodServices);
      case 2:
        return () => context.push(AppRoutes.groceryEssentials);
      case 3:
        return () => context.push(AppRoutes.shoppingDeals);
      case 6:
        return () => context.push(AppRoutes.jobsComingSoon);
      default:
        return null;
    }
  }

  Widget _buildCategoryCard({
    required String imageUrl,
    required String label,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 62.w,
              height: 62.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  imageUrl,
                  width: 62.w,
                  height: 62.w,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported);
                  },
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<FoodSectionItem> _getFoodItems() {
    return [
      FoodSectionItem(
        imageUrl: 'assets/images/food/food_chicken_over_rice.png',
        dishName: 'Chicken over rice',
        restaurantName: 'Wok & Roll Chinese',
        deliveryTime: 'Delivery Time: 18 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        cuisine: 'Cuisines: Chinese, Asian, Thai',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.restaurantProfile,
            extra: {
              'restaurantName': 'Wok & Roll Chinese',
              'rating': 4.8,
              'distance': '1.8km',
              'deliveryTime': '18 min',
              'cuisines': 'Chinese, Asian, Thai',
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/food/food_fish_over_rice.png',
        dishName: 'Fish over rice',
        restaurantName: 'Namma Kudla Tiffins',
        deliveryTime: 'Delivery Time: 18 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        cuisine: ' Cuisines: Chinese, Asian, Thai',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.restaurantProfile,
            extra: {
              'restaurantName': 'Namma Kudla Tiffins',
              'rating': 4.8,
              'distance': '1.8km',
              'deliveryTime': '18 min',
              'cuisines': 'Chinese, Asian, Thai',
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/food/food_chicken_biryani.png',
        dishName: 'Chicken biryani',
        restaurantName: 'Biryani Nation',
        deliveryTime: 'Delivery Time: 18 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        cuisine: 'Cuisines: Chinese, Asian, Thai',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.restaurantProfile,
            extra: {
              'restaurantName': 'Biryani Nation',
              'rating': 4.8,
              'distance': '1.8km',
              'deliveryTime': '18 min',
              'cuisines': 'Chinese, Asian, Thai',
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/food/food_chicken_burger.png',
        dishName: 'Chicken burger',
        restaurantName: 'GrillZilla BBQ & Burgers',
        deliveryTime: 'Delivery Time: 18 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        cuisine: 'Cuisines: Chinese, Asian, Thai',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.restaurantProfile,
            extra: {
              'restaurantName': 'GrillZilla BBQ & Burgers',
              'rating': 4.8,
              'distance': '1.8km',
              'deliveryTime': '18 min',
              'cuisines': 'Chinese, Asian, Thai',
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
    ];
  }

  List<FoodSectionItem> _getDealsItems(BuildContext context) {
    return [
      FoodSectionItem(
        imageUrl: 'assets/images/deals/deals_fresh_fruits.png',
        dishName: 'Fresh Fruits',
        restaurantName: '7-Eleven',
        deliveryTime: 'Delivery Time: 18 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () => context.push(AppRoutes.groceryStoreDetail),
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/deals/deals_household_products.png',
        dishName: 'Household products',
        restaurantName: 'Walmart',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.5 Reviews',
        discountText: '50% off',
        onTap: () => context.push(AppRoutes.groceryStoreDetail),
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/deals/deals_fresh_vegetables.png',
        dishName: 'Fresh vegetables',
        restaurantName: 'ALDI',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.5 Reviews',
        discountText: '45% off',
        onTap: () => context.push(AppRoutes.groceryStoreDetail),
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/deals/deals_fresh_fruits2.png',
        dishName: 'Fresh Fruits',
        restaurantName: 'Circle K',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.8 Reviews',
        discountText: '10% off',
        onTap: () => context.push(AppRoutes.groceryStoreDetail),
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/deals/deals_fresh_fruits_wawa.png',
        dishName: 'Fresh Fruits',
        restaurantName: 'Wawa',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.8 Reviews',
        discountText: '10% off',
        onTap: () => context.push(AppRoutes.groceryStoreDetail),
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
    ];
  }

  List<FoodSectionItem> _getFeaturedItems() {
    return [
      FoodSectionItem(
        imageUrl: 'assets/images/featured/product_iphone15.png',
        dishName: 'iPhone 15 – 128GB (Blue)',
        restaurantName: 'Apple Store',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.productDetail,
            extra: {
              'name': 'iPhone 15 – 128GB (Blue)',
              'price': '₹74,999',
              'originalPrice': '99,999',
              'badge': '25% off',
              'images': ['assets/images/featured/product_iphone15.png'],
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/featured/product_airpods_pro.png',
        dishName: 'AirPods Pro',
        restaurantName: 'Apple Store',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.productDetail,
            extra: {
              'name': 'AirPods Pro',
              'price': '₹22,499',
              'originalPrice': '29,999',
              'badge': '25% off',
              'images': ['assets/images/featured/product_airpods_pro.png'],
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/featured/product_sony_dslr.png',
        dishName: 'Sony DSLR',
        restaurantName: 'Electronics Hub',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.productDetail,
            extra: {
              'name': 'Sony DSLR',
              'price': '₹59,999',
              'originalPrice': '79,999',
              'badge': '25% off',
              'images': ['assets/images/featured/product_sony_dslr.png'],
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/featured/product_tshirt.png',
        dishName: 'Free size t-shirt',
        restaurantName: 'Fashion Store',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          context.push(
            AppRoutes.productDetail,
            extra: {
              'name': 'Free size t-shirt',
              'price': '₹599',
              'originalPrice': '799',
              'badge': '25% off',
              'images': ['assets/images/featured/product_tshirt.png'],
            },
          );
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
    ];
  }

  List<FoodSectionItem> _getITServicesItems() {
    return [
      FoodSectionItem(
        imageUrl: 'assets/images/it_services/it_web_developers.png',
        dishName: 'Web Developers',
        restaurantName: 'Tech Solutions',
        deliveryTime: 'Delivery Time: 18 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/it_services/it_bug_fixers.png',
        dishName: 'Software Bug Fixers',
        restaurantName: 'Code Repair Inc',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.5 Reviews',
        discountText: '50% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/it_services/it_wordpress_experts.png',
        dishName: 'WordPress Experts',
        restaurantName: 'WP Masters',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.5 Reviews',
        discountText: '45% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/it_services/it_tech_consultants.png',
        dishName: 'Tech Consultants',
        restaurantName: 'IT Consulting',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.8 Reviews',
        discountText: '10% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/it_services/it_app_developers.png',
        dishName: 'App Developers',
        restaurantName: 'Mobile Dev Co',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.8 Reviews',
        discountText: '10% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/it_services/it_uiux_designers.png',
        dishName: 'UI/UX Designers',
        restaurantName: 'Design Studio',
        deliveryTime: 'Delivery Time: 35 mins',
        distance: '1.2 km',
        rating: '4.8 Reviews',
        discountText: '10% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
    ];
  }

  List<FoodSectionItem> _getHomeServicesItems() {
    return [
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_electricians.png',
        dishName: 'Electricians',
        restaurantName: 'Expert Electric',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_plumbers.png',
        dishName: 'Plumbers',
        restaurantName: 'Pro Plumbing',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_deep_cleaning.png',
        dishName: 'Deep Cleaning',
        restaurantName: 'Clean Masters',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_pest_control.png',
        dishName: 'Pest Control',
        restaurantName: 'Pest Solutions',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_appliance_repairs.png',
        dishName: 'Appliance Repairs',
        restaurantName: 'Fix It Fast',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_painting.png',
        dishName: 'Painting',
        restaurantName: 'Color Experts',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
      FoodSectionItem(
        imageUrl: 'assets/images/home_services/home_carpentry.png',
        dishName: 'Carpentry',
        restaurantName: 'Wood Works',
        deliveryTime: 'Arrived In: 35 mins',
        distance: '1.8 km',
        rating: '4.8 Reviews',
        discountText: '25% off',
        onTap: () {
          // TODO: Navigate to service detail page
        },
        onFavorite: () {
          // TODO: Handle favorite toggle
        },
      ),
    ];
  }
}
