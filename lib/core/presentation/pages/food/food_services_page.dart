import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/food_store_detail_page.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/favorites/domain/usecases/create_favorite.dart';
import 'package:mr_amani_customer_app/features/favorites/domain/usecases/delete_favorite.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/catering_event.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/catering_type.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/restaurant_item.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/restaurant_item_category.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/catering_event_provider.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/catering_type_provider.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/restaurant_item_category_provider.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/restaurant_item_provider.dart';
import 'package:provider/provider.dart';

import 'food_truck_flow_pages.dart'
    show FoodTruckOccasionType, FoodTruckWizardData, FoodTruckServiceType;

enum _FoodCategoryType { orderNow, catering, foodTruck }

enum _FoodTruckOption { catering, vending }

class FoodServicesPage extends StatefulWidget {
  const FoodServicesPage({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  State<FoodServicesPage> createState() => _FoodServicesPageState();
}

class _FoodServicesPageState extends State<FoodServicesPage> {
  late _FoodCategoryType _selectedCategory;
  String? _partnerMessage;
  bool _hasLoadedCategories = false;
  bool _hasLoadedCateringTypes = false;
  bool _hasLoadedCateringEvents = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _parseCategory(widget.initialCategory);
  }

  _FoodCategoryType _parseCategory(String? categoryName) {
    if (categoryName == 'catering') {
      return _FoodCategoryType.catering;
    } else if (categoryName == 'foodTruck') {
      return _FoodCategoryType.foodTruck;
    }
    return _FoodCategoryType.orderNow;
  }

  void _handleCategoryTap(_FoodCategoryType type) {
    if (type == _FoodCategoryType.foodTruck) {
      _showFoodTruckDialog();
      return;
    }
    if (_selectedCategory != type) {
      setState(() => _selectedCategory = type);
    }
  }

  void _handlePartnerTap(String? message) {
    setState(() {
      _partnerMessage = message;
    });
  }

  void _dismissPartnerMessage() {
    setState(() {
      _partnerMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => di.sl<RestaurantItemCategoryProvider>(),
        ),
        ChangeNotifierProvider(create: (_) => di.sl<CateringTypeProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<CateringEventProvider>()),
      ],
      child:
          Consumer3<
            RestaurantItemCategoryProvider,
            CateringTypeProvider,
            CateringEventProvider
          >(
            builder:
                (
                  context,
                  categoryProvider,
                  cateringTypeProvider,
                  cateringEventProvider,
                  _,
                ) {
                  // Load categories on first build
                  if (!_hasLoadedCategories) {
                    _hasLoadedCategories = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      categoryProvider.loadCategories();
                    });
                  }

                  // Load catering types on first build
                  if (!_hasLoadedCateringTypes) {
                    _hasLoadedCateringTypes = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      cateringTypeProvider.loadCateringTypes();
                    });
                  }

                  // Load catering events on first build
                  if (!_hasLoadedCateringEvents) {
                    _hasLoadedCateringEvents = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      cateringEventProvider.loadEvents();
                    });
                  }

                  final categories = [
                    _FoodServiceCategoryData(
                      label: l10n.servicesOrderNow,
                      assetPath:
                          'assets/images/food/services/category_order_now.png',
                      type: _FoodCategoryType.orderNow,
                    ),
                    _FoodServiceCategoryData(
                      label: l10n.servicesCatering,
                      assetPath:
                          'assets/images/food/services/category_catering.png',
                      type: _FoodCategoryType.catering,
                    ),
                    _FoodServiceCategoryData(
                      label: l10n.servicesFoodTruck,
                      assetPath:
                          'assets/images/food/services/category_food_truck.png',
                      type: _FoodCategoryType.foodTruck,
                    ),
                  ];

                  // Convert API categories to food items
                  final orderNowItems = _buildOrderNowItemsFromApi(
                    l10n,
                    categoryProvider.categories,
                  );
                  final cateringMenus = _buildCateringMenus(l10n);

                  return Scaffold(
                    backgroundColor: Colors.white,
                    body: SafeArea(
                      bottom: false,
                      child: Column(
                        children: [
                          const ServicesAppBar(useSliver: false),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: 24.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _OurPartnersSection(
                                    l10n: l10n,
                                    onPartnerTap: _handlePartnerTap,
                                  ),
                                  _partnerMessage != null
                                      ? GestureDetector(
                                          onTap: _dismissPartnerMessage,
                                          child: Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 24.w,
                                                vertical: 50.h,
                                              ),
                                              child: Text(
                                                _partnerMessage!,
                                                style: AppTypography.h2
                                                    .copyWith(
                                                      fontSize: 30.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.lightBlack,
                                                    ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Column(
                                          children: [
                                            SizedBox(height: 24.h),
                                            _FoodServicesIntro(l10n: l10n),
                                            SizedBox(height: 24.h),
                                            _CategoryList(
                                              categories: categories,
                                              selectedCategory:
                                                  _selectedCategory,
                                              onTap: _handleCategoryTap,
                                            ),
                                            SizedBox(height: 24.h),
                                            if (_selectedCategory ==
                                                _FoodCategoryType.orderNow)
                                              _OrderNowContent(
                                                l10n: l10n,
                                                foodItems: orderNowItems,
                                                categories:
                                                    categoryProvider.categories,
                                              )
                                            else
                                              _CateringContent(
                                                l10n: l10n,
                                                cateringTypeProvider:
                                                    cateringTypeProvider,
                                                cateringEventProvider:
                                                    cateringEventProvider,
                                                menus: cateringMenus,
                                              ),
                                          ],
                                        ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    bottomNavigationBar: _partnerMessage == null
                        ? BottomNavBar(
                            currentIndex: -1,
                            onTap: (index) {
                              context.go(
                                '${AppRoutes.mainNavigation}?index=$index',
                              );
                            },
                          )
                        : null,
                  );
                },
          ),
    );
  }

  List<_FoodItem> _buildOrderNowItemsFromApi(
    AppLocalizations l10n,
    List<RestaurantItemCategory> apiCategories,
  ) {
    // Return only API categories with status true
    return apiCategories
        .where((category) => category.status == true)
        .map(
          (category) => _FoodItem(
            label: category.categoryName,
            assetPath:
                category.image ??
                'assets/images/food/services/food_item_dessert.png',
          ),
        )
        .toList();
  }

  List<_CateringMenu> _buildCateringMenus(AppLocalizations l10n) => [
    _CateringMenu(
      title: l10n.cateringMenuSpiceVillaTitle,
      rating: l10n.cateringMenuSpiceVillaMeta,
      minOrder: l10n.cateringMenuSpiceVillaMinOrder,
      tags: l10n.cateringMenuSpiceVillaTags,
      imagePath: 'assets/images/food/services/stores/store_spice_villa.png',
    ),
    _CateringMenu(
      title: l10n.cateringMenuElRanchoTitle,
      rating: l10n.cateringMenuElRanchoMeta,
      minOrder: l10n.cateringMenuElRanchoMinOrder,
      tags: l10n.cateringMenuElRanchoTags,
      imagePath: 'assets/images/food/services/stores/store_el_rancho.png',
    ),
    _CateringMenu(
      title: l10n.cateringMenuTrattoriaTitle,
      rating: l10n.cateringMenuTrattoriaMeta,
      minOrder: l10n.cateringMenuTrattoriaMinOrder,
      tags: l10n.cateringMenuTrattoriaTags,
      imagePath: 'assets/images/food/services/stores/store_trattoria_roma.png',
    ),
    _CateringMenu(
      title: l10n.cateringMenuFreshFitTitle,
      rating: l10n.cateringMenuFreshFitMeta,
      minOrder: l10n.cateringMenuFreshFitMinOrder,
      tags: l10n.cateringMenuFreshFitTags,
      imagePath: 'assets/images/food/services/stores/store_fresh_fit.png',
    ),
    _CateringMenu(
      title: l10n.cateringMenuYinYangTitle,
      rating: l10n.cateringMenuYinYangMeta,
      minOrder: l10n.cateringMenuYinYangMinOrder,
      tags: l10n.cateringMenuYinYangTags,
      imagePath: 'assets/images/food/services/stores/store_yin_yang.png',
    ),
    _CateringMenu(
      title: l10n.cateringMenuBurgerBossTitle,
      rating: l10n.cateringMenuBurgerBossMeta,
      minOrder: l10n.cateringMenuBurgerBossMinOrder,
      tags: l10n.cateringMenuBurgerBossTags,
      imagePath: 'assets/images/food/services/stores/store_burger_boss.png',
    ),
  ];

  Future<void> _showFoodTruckDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final selection = await showDialog<_FoodTruckOption>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: _FoodTruckDialogContent(
            l10n: l10n,
            onContinue: (option) => Navigator.of(dialogContext).pop(option),
          ),
        );
      },
    );

    if (selection != null && mounted) {
      final serviceType = selection == _FoodTruckOption.vending
          ? FoodTruckServiceType.vending
          : FoodTruckServiceType.catering;
      final isRecurring = selection == _FoodTruckOption.vending;
      final wizardData = FoodTruckWizardData(
        serviceType: serviceType,
        occasion: isRecurring
            ? FoodTruckOccasionType.recurring
            : FoodTruckOccasionType.oneTime,
      );
      context.push(AppRoutes.foodTruckOccasion, extra: wizardData);
    }
  }
}

class _OurPartnersSection extends StatefulWidget {
  const _OurPartnersSection({required this.l10n, required this.onPartnerTap});

  final AppLocalizations l10n;
  final ValueChanged<String?> onPartnerTap;

  @override
  State<_OurPartnersSection> createState() => _OurPartnersSectionState();
}

class _OurPartnersSectionState extends State<_OurPartnersSection> {
  _PartnerType _selectedPartner = _PartnerType.allneeda;

  @override
  Widget build(BuildContext context) {
    final partners = [
      _PartnerData(
        assetPath: 'assets/images/food/services/partner_allneeda.png',
        partnerType: _PartnerType.allneeda,
      ),
      _PartnerData(
        assetPath: 'assets/images/food/services/partner_doordash.png',
        partnerType: _PartnerType.doordash,
      ),
      _PartnerData(
        assetPath: 'assets/images/food/services/partner_grubhub.png',
        partnerType: _PartnerType.grubhub,
      ),
      _PartnerData(
        assetPath: 'assets/images/food/services/partner_uber_eats.png',
        partnerType: _PartnerType.uberEats,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.l10n.ourPartnersTitle,
                style: AppTypography.h2.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                widget.l10n.ourPartnersSubtitle,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  color: const Color(0xFF858585),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        SizedBox(
          height: 80.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final partner = partners[index];
              final isActive = partner.partnerType == _selectedPartner;
              return _PartnerCard(
                partner: partner,
                l10n: widget.l10n,
                isActive: isActive,
                onTap: () => _handlePartnerTap(context, partner, widget.l10n),
              );
            },
            separatorBuilder: (_, __) => SizedBox(width: 10.w),
            itemCount: partners.length,
          ),
        ),
      ],
    );
  }

  void _handlePartnerTap(
    BuildContext context,
    _PartnerData partner,
    AppLocalizations l10n,
  ) {
    setState(() {
      _selectedPartner = partner.partnerType;
    });

    String? message;
    switch (partner.partnerType) {
      case _PartnerType.allneeda:
        message = null;
        break;
      case _PartnerType.doordash:
        message = l10n.partnerDialogDoordash;
        break;
      case _PartnerType.grubhub:
        message = l10n.partnerDialogGrubhub;
        break;
      case _PartnerType.uberEats:
        message = l10n.partnerDialogUberEats;
        break;
    }

    widget.onPartnerTap(message);
  }
}

class _PartnerCard extends StatelessWidget {
  const _PartnerCard({
    required this.partner,
    required this.l10n,
    required this.isActive,
    required this.onTap,
  });

  final _PartnerData partner;
  final AppLocalizations l10n;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80.w,
        height: 80.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 4.r,
                    offset: Offset(6.w, -6.h),
                  ),
                ]
              : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: Colors.black.withOpacity(0.1),
              width: 1.w,
            ),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Image.asset(partner.assetPath, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

enum _PartnerType { allneeda, doordash, grubhub, uberEats }

class _PartnerData {
  const _PartnerData({required this.assetPath, required this.partnerType});

  final String assetPath;
  final _PartnerType partnerType;
}

class _FoodServicesIntro extends StatelessWidget {
  const _FoodServicesIntro({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            l10n.foodServicesTitle,
            style: AppTypography.h2.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.foodServicesSubtitle,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: AppColors.lightBlack.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList({
    required this.categories,
    required this.selectedCategory,
    required this.onTap,
  });

  final List<_FoodServiceCategoryData> categories;
  final _FoodCategoryType selectedCategory;
  final ValueChanged<_FoodCategoryType> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 124.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isActive = selectedCategory == category.type;
          return _CategoryCard(
            label: category.label,
            assetPath: category.assetPath,
            isActive: isActive,
            onTap: () => onTap(category.type),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: 16.w),
        itemCount: categories.length,
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.assetPath,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final String assetPath;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isActive
        ? AppColors.brandRed
        : const Color(0xFF838383).withOpacity(0.25);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isActive ? 110.w : 100.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: borderColor, width: 1.w),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFF3F3F3)],
          ),
          boxShadow: [
            if (isActive)
              BoxShadow(
                color: AppColors.brandRed.withOpacity(0.18),
                blurRadius: 12.r,
                offset: Offset(0, 8.h),
              ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 62.w,
              height: 62.w,
              child: Image.asset(assetPath, fit: BoxFit.contain),
            ),
            SizedBox(height: 12.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.h4.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.lightBlack,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderNowContent extends StatefulWidget {
  const _OrderNowContent({
    required this.l10n,
    required this.foodItems,
    required this.categories,
  });

  final AppLocalizations l10n;
  final List<_FoodItem> foodItems;
  final List<RestaurantItemCategory> categories;

  @override
  State<_OrderNowContent> createState() => _OrderNowContentState();
}

class _OrderNowContentState extends State<_OrderNowContent> {
  int _selectedFoodItemIndex = 0;
  bool _hasAutoSelectedFirstItem = false;

  void _loadItemsForSelectedCategory(RestaurantItemProvider itemProvider) {
    // Get selected category - filter active categories first
    final activeCategories = widget.categories
        .where((cat) => cat.status == true)
        .toList();
    final selectedCategory = _selectedFoodItemIndex < activeCategories.length
        ? activeCategories[_selectedFoodItemIndex]
        : null;

    // Only load if category changed (check provider's current category)
    if (selectedCategory != null &&
        selectedCategory.restaurantItemCategoryId != null) {
      final categoryId = selectedCategory.restaurantItemCategoryId!;

      // Check if provider already has this category loaded
      if (itemProvider.currentCategoryId != categoryId) {
        itemProvider.loadItemsByCategory(categoryId: categoryId);
      }
    }
  }

  void _autoSelectFirstItem(RestaurantItemProvider itemProvider) {
    // Auto-select first item when food items are loaded for the first time
    if (!_hasAutoSelectedFirstItem &&
        widget.foodItems.isNotEmpty &&
        widget.categories.isNotEmpty) {
      _hasAutoSelectedFirstItem = true;
      // Ensure first item is selected
      if (_selectedFoodItemIndex != 0) {
        setState(() {
          _selectedFoodItemIndex = 0;
        });
      }
      // Load items for the first category
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadItemsForSelectedCategory(itemProvider);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => di.sl<RestaurantItemProvider>(),
      child: Consumer<RestaurantItemProvider>(
        builder: (context, itemProvider, _) {
          // Auto-select first item when food items are loaded
          // This will automatically select the first item and load its stores
          _autoSelectFirstItem(itemProvider);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Row(
                  children: [
                    Text(
                      widget.l10n.foodItemsTitle,
                      style: AppTypography.h3.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    const Spacer(),
                    // Text(
                    //   widget.l10n.commonSeeAll,
                    //   style: AppTypography.bodySmall.copyWith(
                    //     fontSize: 14.sp,
                    //     fontWeight: FontWeight.w500,
                    //     color: AppColors.brandRed,
                    //   ),
                    // ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                height: 120.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final item = widget.foodItems[index];
                    final isActive = _selectedFoodItemIndex == index;
                    return _FoodItemCard(
                      item: _FoodItem(
                        label: item.label,
                        assetPath: item.assetPath,
                        isActive: isActive,
                      ),
                      onTap: () {
                        if (_selectedFoodItemIndex != index) {
                          setState(() {
                            _selectedFoodItemIndex = index;
                          });
                          // Load items for the new category
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              final itemProvider =
                                  Provider.of<RestaurantItemProvider>(
                                    context,
                                    listen: false,
                                  );
                              _loadItemsForSelectedCategory(itemProvider);
                            }
                          });
                        }
                      },
                    );
                  },
                  separatorBuilder: (_, __) => SizedBox(width: 14.w),
                  itemCount: widget.foodItems.length,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    _FoodSearchBar(
                      onTap: () {
                        context.push(AppRoutes.searchFood);
                      },
                    ),
                    SizedBox(height: 16.h),
                    _FoodFilters(
                      filters: [
                        widget.l10n.filterRatings,
                        widget.l10n.filterUnderThirtyMin,
                        widget.l10n.filterPrice,
                        widget.l10n.filterLatest,
                      ],
                      onFilterSelected: (filterIndex) {
                        if (filterIndex == -1) {
                          // Clear filter and reload category items
                          itemProvider.clearItems();
                          _loadItemsForSelectedCategory(itemProvider);
                        } else {
                          // Apply filter based on index
                          switch (filterIndex) {
                            case 0: // Ratings
                              itemProvider.filterItems(minRating: 3);
                              break;
                            case 1: // Under 30 min
                              itemProvider.filterItems(deliveryUnder30: true);
                              break;
                            case 2: // Price
                              itemProvider.filterItems(maxPrice: 250);
                              break;
                            case 3: // Latest
                              itemProvider.filterItems(sortOrder: 'asc');
                              break;
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              if (itemProvider.isLoading)
                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: const Center(child: ThemedLoader()),
                )
              else if (itemProvider.error != null)
                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Center(
                    child: Text(
                      'Error loading items',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.brandRed,
                      ),
                    ),
                  ),
                )
              else if (itemProvider.items.isEmpty)
                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Center(
                    child: Text(
                      widget.l10n.noStoresFound,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.lightBlack.withOpacity(0.6),
                      ),
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 12.h),
                  child: Text(
                    widget.l10n.allStoresTitle,
                    style: AppTypography.h3.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                ),
                ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final item = itemProvider.items[index];
                    return _FoodStoreTile(
                      store: _FoodStore(
                        name: item.name,
                        description: item.description,
                        deliveryTime: item.deliveryTime ?? '',
                        assetPath:
                            item.itemImage ??
                            'assets/images/food/services/store_logo_burger_badge.png',
                      ),
                      item: item,
                      onTap: () => _openStoreDetail(context, item),
                    );
                  },
                  separatorBuilder: (_, __) => SizedBox(height: 16.h),
                  itemCount: itemProvider.items.length,
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _openStoreDetail(BuildContext context, RestaurantItem item) {
    final detailArgs = FoodStoreDetailArgs(
      storeName: item.name,
      categoryTitle: widget.l10n.foodStoreDetailTitle,
      menuItems: const [], // Empty list, will be loaded from API
      restaurantItemsId: item.restaurantItemsId,
      restaurantItemCategoryId: item.restaurantItemCategoryId,
    );
    context.push(AppRoutes.foodStoreDetail, extra: detailArgs);
  }
}

class _CateringContent extends StatelessWidget {
  const _CateringContent({
    required this.l10n,
    required this.cateringTypeProvider,
    required this.cateringEventProvider,
    required this.menus,
  });

  final AppLocalizations l10n;
  final CateringTypeProvider cateringTypeProvider;
  final CateringEventProvider cateringEventProvider;
  final List<_CateringMenu> menus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CateringLocationCard(l10n: l10n),
              SizedBox(height: 20.h),
              _CateringEventDetailsRow(
                l10n: l10n,
                onAddEventDetails: () {
                  context.push(AppRoutes.foodEventDetails);
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        _buildCuisineFilterSection(),
        Center(
          child: Text(
            l10n.cateringMenusSectionTitle,
            style: AppTypography.h3.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        if (cateringEventProvider.isLoading)
          Padding(
            padding: EdgeInsets.all(24.w),
            child: const Center(child: ThemedLoader()),
          )
        else if (cateringEventProvider.error != null)
          Padding(
            padding: EdgeInsets.all(24.w),
            child: Center(
              child: Text(
                'Error loading events: ${cateringEventProvider.error}',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.brandRed,
                ),
              ),
            ),
          )
        else if (cateringEventProvider.events.isEmpty)
          Padding(
            padding: EdgeInsets.all(24.w),
            child: Center(
              child: Text(
                'No catering events found',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.lightBlack,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) =>
                _CateringEventCard(event: cateringEventProvider.events[index]),
            separatorBuilder: (_, __) => SizedBox(height: 20.h),
            itemCount: cateringEventProvider.events.length,
          ),
      ],
    );
  }

  Widget _buildCuisineFilterSection() {
    if (cateringTypeProvider.isLoading) {
      return SizedBox(
        height: 122.h,
        child: const Center(child: LoadingIndicator()),
      );
    }

    if (cateringTypeProvider.error != null) {
      return const SizedBox.shrink();
    }

    final cuisineFilters = _buildCuisineFiltersFromApi(
      l10n,
      cateringTypeProvider.cateringTypes,
    );

    if (cuisineFilters.isEmpty) {
      return const SizedBox.shrink();
    }

    return _CuisineFilterList(cuisines: cuisineFilters);
  }

  List<_CuisineFilterItem> _buildCuisineFiltersFromApi(
    AppLocalizations l10n,
    List<CateringType> cateringTypes,
  ) {
    // Default placeholder image for catering types
    const defaultImagePath =
        'assets/images/food/services/cuisines/filter_indian.png';

    if (cateringTypes.isEmpty) {
      return [];
    }

    // Convert API catering types to filter items
    return cateringTypes
        .where((type) => type.status == true)
        .map(
          (type) => _CuisineFilterItem(
            label: type.name,
            assetPath: defaultImagePath,
            isActive: cateringTypes.indexOf(type) == 0,
          ),
        )
        .toList();
  }
}

class _CateringLocationCard extends StatelessWidget {
  const _CateringLocationCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: AppColors.brandRed,
              borderRadius: BorderRadius.circular(12.r),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.location_on, size: 18.w, color: Colors.white),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.cateringDeliverLabel,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: const Color(0xFFAAAAAA),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 18.w,
                      color: AppColors.lightBlack,
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  l10n.cateringAddress,
                  style: AppTypography.h6.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF323232),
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

class _CateringEventDetailsRow extends StatelessWidget {
  const _CateringEventDetailsRow({
    required this.l10n,
    required this.onAddEventDetails,
  });

  final AppLocalizations l10n;
  final VoidCallback onAddEventDetails;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          l10n.cateringEventDetailsTitle,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: GestureDetector(
            onTap: onAddEventDetails,
            child: Container(
              height: 49.h,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: Text(
                l10n.cateringAddEventDetails,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CuisineFilterList extends StatelessWidget {
  const _CuisineFilterList({required this.cuisines});

  final List<_CuisineFilterItem> cuisines;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 122.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => GestureDetector(
          onTap: () {
            context.push(
              AppRoutes.foodCuisineMenu,
              extra: cuisines[index].label,
            );
          },
          child: _CuisineFilterChip(item: cuisines[index]),
        ),
        separatorBuilder: (_, __) => SizedBox(width: 16.w),
        itemCount: cuisines.length,
      ),
    );
  }
}

class _CuisineFilterChip extends StatelessWidget {
  const _CuisineFilterChip({required this.item});

  final _CuisineFilterItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 68.w,
          height: 68.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: item.isActive
                  ? AppColors.brandRed
                  : const Color(0xFFD2D2D2),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(item.assetPath, fit: BoxFit.cover),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          width: 80.w,
          child: Text(
            item.label,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: item.isActive ? FontWeight.w600 : FontWeight.w500,
              color: const Color(0xFF464646),
            ),
          ),
        ),
      ],
    );
  }
}

class _CateringMenuCard extends StatelessWidget {
  const _CateringMenuCard({required this.menu});

  final _CateringMenu menu;

  double _parseRating(String ratingText) {
    final regex = RegExp(r'(\d+\.?\d*)');
    final match = regex.firstMatch(ratingText);
    if (match != null) {
      return double.tryParse(match.group(1) ?? '') ?? 4.6;
    }
    return 4.6;
  }

  String _parseMinOrder(String minOrderText) {
    final regex = RegExp(r'(₹\d+)');
    final match = regex.firstMatch(minOrderText);
    if (match != null) {
      return match.group(1) ?? '₹2000';
    }
    return '₹2000';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.foodRestaurant,
          extra: {
            'restaurantName': menu.title,
            'rating': _parseRating(menu.rating),
            'deliveryLocation': 'JP Nagar',
            'description':
                'Maecenas sed diam eget risus varius blandit sit amet non magna. Integer posuere erat',
            'tags': menu.tags,
            'minOrder': _parseMinOrder(menu.minOrder),
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFC6C6C6), width: 1.w),
        ),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9.r),
                child: SizedBox(
                  height: 96.h,
                  width: double.infinity,
                  child: Image.asset(menu.imagePath, fit: BoxFit.cover),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                menu.title,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                menu.rating,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                menu.minOrder,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                menu.tags,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodTruckDialogContent extends StatefulWidget {
  const _FoodTruckDialogContent({required this.l10n, required this.onContinue});

  final AppLocalizations l10n;
  final ValueChanged<_FoodTruckOption> onContinue;

  @override
  State<_FoodTruckDialogContent> createState() =>
      _FoodTruckDialogContentState();
}

class _FoodTruckDialogContentState extends State<_FoodTruckDialogContent> {
  _FoodTruckOption _selectedOption = _FoodTruckOption.catering;

  void _handleSelect(_FoodTruckOption option) {
    if (_selectedOption == option) {
      return;
    }
    setState(() {
      _selectedOption = option;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.l10n.foodTruckDialogTitle,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.lightBlack,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),
          Text(
            widget.l10n.foodTruckDialogSubtitle,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF2B2B2B),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            widget.l10n.foodTruckDialogHint,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontStyle: FontStyle.italic,
              color: const Color(0xFF717171),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 18.h),
          _FoodTruckOptionTile(
            title: widget.l10n.foodTruckDialogCateringTitle,
            subtitle: widget.l10n.foodTruckDialogCateringSubtitle,
            assetPath: 'assets/images/food/services/food_truck_catering.png',
            isActive: _selectedOption == _FoodTruckOption.catering,
            onTap: () => _handleSelect(_FoodTruckOption.catering),
          ),
          SizedBox(height: 12.h),
          _FoodTruckOptionTile(
            title: widget.l10n.foodTruckDialogVendingTitle,
            subtitle: widget.l10n.foodTruckDialogVendingSubtitle,
            assetPath: 'assets/images/food/services/food_truck_vending.png',
            isActive: _selectedOption == _FoodTruckOption.vending,
            onTap: () => _handleSelect(_FoodTruckOption.vending),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onPressed: () => widget.onContinue(_selectedOption),
              child: Text(
                widget.l10n.foodTruckDialogContinue,
                style: AppTypography.button.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodTruckOptionTile extends StatelessWidget {
  const _FoodTruckOptionTile({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.isActive,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isActive ? AppColors.brandRed : const Color(0xFFCCCCCC);
    final background = isActive
        ? const Color(0x21CACACA)
        : Colors.white.withOpacity(0.18);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 66.h,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: borderColor, width: isActive ? 2.w : 1.w),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.brandRed.withOpacity(0.05),
                    blurRadius: 8.r,
                    offset: Offset(0, 4.h),
                  ),
                ]
              : null,
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Row(
          children: [
            SizedBox(
              width: 38.w,
              height: 38.w,
              child: Image.asset(assetPath, fit: BoxFit.contain),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13.sp,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF919191),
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

class _FoodItemCard extends StatelessWidget {
  const _FoodItemCard({required this.item, this.onTap});

  final _FoodItem item;
  final VoidCallback? onTap;

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: item.isActive
                  ? Border.all(color: AppColors.brandRed, width: 1.2.w)
                  : Border.all(color: const Color(0xFFD2D2D2), width: 1.w),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            padding: EdgeInsets.all(8.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: _isNetworkImage(item.assetPath)
                  ? Image.network(
                      item.assetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'assets/images/food/services/food_item_dessert.png',
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.asset(item.assetPath, fit: BoxFit.cover),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            item.label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: item.isActive ? FontWeight.w600 : FontWeight.w500,
              color: AppColors.lightBlack,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodSearchBar extends StatelessWidget {
  const _FoodSearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F3),
          borderRadius: BorderRadius.circular(25.r),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1.w),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          children: [
            Icon(Icons.search, color: const Color(0xFFAEAEAE), size: 20.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                l10n.searchFoodPlaceholder,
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
}

class _FoodFilters extends StatefulWidget {
  const _FoodFilters({required this.filters, required this.onFilterSelected});

  final List<String> filters;
  final ValueChanged<int> onFilterSelected;

  @override
  State<_FoodFilters> createState() => _FoodFiltersState();
}

class _FoodFiltersState extends State<_FoodFilters> {
  int? _selectedFilterIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(widget.filters.length, (index) {
          final filter = widget.filters[index];
          final isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (_selectedFilterIndex == index) {
                    _selectedFilterIndex = null;
                    widget.onFilterSelected(-1); // Clear filter
                  } else {
                    _selectedFilterIndex = index;
                    widget.onFilterSelected(index);
                  }
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brandRed
                        : const Color(0xFFB0B0B0),
                  ),
                  color: isSelected ? AppColors.brandRed : Colors.white,
                ),
                child: Text(
                  filter,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.lightBlack,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _FoodStoreTile extends StatefulWidget {
  const _FoodStoreTile({
    required this.store,
    required this.item,
    required this.onTap,
  });

  final _FoodStore store;
  final RestaurantItem item;
  final VoidCallback onTap;

  @override
  State<_FoodStoreTile> createState() => _FoodStoreTileState();
}

class _FoodStoreTileState extends State<_FoodStoreTile> {
  late bool _isFavorite;
  bool _isLoading = false;
  String? _favoriteId;

  @override
  void initState() {
    super.initState();
    // Initialize favorite state from item
    _isFavorite = widget.item.isFavourite ?? false;
    _favoriteId = widget.item.favoriteId;
  }

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Future<void> _toggleFavorite() async {
    if (_isLoading) return;

    // Debug: Check if itemId is valid
    if (widget.item.id.isEmpty) {
      debugPrint('Favorite: itemId is empty');
      return;
    }

    debugPrint('Favorite: Toggling favorite for itemId: ${widget.item.id}');

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isFavorite) {
        // Remove favorite using DELETE
        if (_favoriteId != null && _favoriteId!.isNotEmpty) {
          final deleteFavorite = di.sl<DeleteFavorite>();
          debugPrint(
            'Favorite: Deleting favorite with favoriteId: $_favoriteId',
          );

          final result = await deleteFavorite(_favoriteId!);

          result.fold(
            (failure) {
              debugPrint('Favorite: Delete failed - ${failure.message}');
              // Error is automatically handled by error interceptor and shown via snackbar
              setState(() {
                _isLoading = false;
              });
            },
            (_) {
              debugPrint('Favorite: Delete success');
              setState(() {
                _isFavorite = false;
                _favoriteId = null;
                _isLoading = false;
              });
            },
          );
        } else {
          // If we don't have favoriteId, use CreateFavorite with status: false
          debugPrint(
            'Favorite: No favoriteId, using CreateFavorite with status: false',
          );
          final createFavorite = di.sl<CreateFavorite>();
          final result = await createFavorite(
            itemId: widget.item.id,
            status: false,
          );

          result.fold(
            (failure) {
              debugPrint('Favorite: API failed - ${failure.message}');
              setState(() {
                _isLoading = false;
              });
            },
            (favorite) {
              debugPrint('Favorite: API success - status: ${favorite.status}');
              setState(() {
                _isFavorite = favorite.status;
                _favoriteId = favorite.favoriteId?.toString();
                _isLoading = false;
              });
            },
          );
        }
      } else {
        // Add favorite using CreateFavorite
        final createFavorite = di.sl<CreateFavorite>();
        debugPrint(
          'Favorite: Creating favorite with itemId: ${widget.item.id}',
        );

        final result = await createFavorite(
          itemId: widget.item.id,
          status: true,
        );

        result.fold(
          (failure) {
            debugPrint('Favorite: API failed - ${failure.message}');
            // Error is automatically handled by error interceptor and shown via snackbar
            setState(() {
              _isLoading = false;
            });
          },
          (favorite) {
            debugPrint('Favorite: API success - status: ${favorite.status}');
            setState(() {
              _isFavorite = favorite.status;
              // Store favoriteId for future deletion (convert int to String)
              _favoriteId = favorite.favoriteId?.toString();
              _isLoading = false;
            });
          },
        );
      }
    } catch (e) {
      debugPrint('Favorite: Exception - $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40.r),
                ),
                clipBehavior: Clip.antiAlias,
                child: _isNetworkImage(widget.store.assetPath)
                    ? Image.network(
                        widget.store.assetPath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/food/services/store_logo_burger_badge.png',
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : Image.asset(widget.store.assetPath, fit: BoxFit.cover),
              ),
              SizedBox(width: 18.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.store.name,
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF303030),
                        letterSpacing: -0.28,
                        height: 1.5,
                      ),
                    ),
                    Text(
                      widget.store.description,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF5D5D5D),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 22.w),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    _toggleFavorite();
                  },
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    child: _isLoading
                        ? SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: ThemedLoader(
                              color: AppColors.lightBlack,
                              size: 16.w,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            _isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 16.w,
                            color: _isFavorite
                                ? AppColors.brandRed
                                : AppColors.lightBlack,
                          ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: Color(0xFFE4E4E4)),
        ],
      ),
    );
  }
}

class _FoodServiceCategoryData {
  const _FoodServiceCategoryData({
    required this.label,
    required this.assetPath,
    required this.type,
  });

  final String label;
  final String assetPath;
  final _FoodCategoryType type;
}

class _FoodItem {
  const _FoodItem({
    required this.label,
    required this.assetPath,
    this.isActive = false,
  });

  final String label;
  final String assetPath;
  final bool isActive;
}

class _FoodStore {
  const _FoodStore({
    required this.name,
    required this.description,
    required this.deliveryTime,
    required this.assetPath,
  });

  final String name;
  final String description;
  final String deliveryTime;
  final String assetPath;
}

class _AlcoholAgeVerification extends StatelessWidget {
  const _AlcoholAgeVerification({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 68.h),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120.w,
                  height: 86.w,
                  child: Image.asset(
                    'assets/images/food/services/alcohol_ellipse.png',
                    fit: BoxFit.cover,
                  ),
                ),

                // Positioned(
                //   left: 34.5.w,
                //   top: 16.h,
                //   child: Container(
                //     width: 95.71.w,
                //     height: 54.h,
                //     decoration: BoxDecoration(
                //       color: Colors.white,
                //       borderRadius: BorderRadius.only(
                //         topRight: Radius.circular(6.r),
                //         bottomRight: Radius.circular(6.r),
                //       ),
                //     ),
                //     child: Stack(
                //       children: [
                //         // Positioned(
                //         //   left: 7.w,
                //         //   top: 4.79.h,
                //         //   child: SizedBox(
                //         //     width: 44.42.w,
                //         //     height: 44.42.w,
                //         //     child: Image.asset(
                //         //       'assets/images/food/services/alcohol_boy.png',
                //         //       fit: BoxFit.cover,
                //         //     ),
                //         //   ),
                //         // ),
                //         // Positioned(
                //         //   left: 53.5.w,
                //         //   top: 20.h,
                //         //   child: Text(
                //         //     '**\nage',
                //         //     textAlign: TextAlign.center,
                //         //     style: TextStyle(
                //         //       fontFamily: 'Rage Italic',
                //         //       fontSize: 32.sp,
                //         //       color: AppColors.brandRed,
                //         //       height: 0.25,
                //         //     ),
                //         //   ),
                //         // ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            l10n.alcoholAgeVerificationTitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 18.58.w,
                height: 18.58.w,
                child: Image.asset(
                  'assets/images/food/services/alcohol_check.png',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 22.w),
              Expanded(
                child: Text(
                  l10n.alcoholAgeVerificationCheck1,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF303030),
                    letterSpacing: -0.28,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 18.58.w,
                height: 18.58.w,
                child: Image.asset(
                  'assets/images/food/services/alcohol_check.png',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 22.w),
              Expanded(
                child: Text(
                  l10n.alcoholAgeVerificationCheck2,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF303030),
                    letterSpacing: -0.28,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 40.h),
          Center(
            child: SizedBox(
              width: 350.w,
              height: 55.h,
              child: ElevatedButton(
                onPressed: () {
                  context.push(AppRoutes.governmentIdSelection);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.alcoholAgeVerificationButton.toUpperCase(),
                  style: AppTypography.button.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            l10n.alcoholAgeVerificationDisclaimer,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF303030),
              letterSpacing: -0.28,
            ),
          ),
        ],
      ),
    );
  }
}

class _CuisineFilterItem {
  const _CuisineFilterItem({
    required this.label,
    required this.assetPath,
    this.isActive = false,
  });

  final String label;
  final String assetPath;
  final bool isActive;
}

class _CateringMenu {
  const _CateringMenu({
    required this.title,
    required this.rating,
    required this.minOrder,
    required this.tags,
    required this.imagePath,
  });

  final String title;
  final String rating;
  final String minOrder;
  final String tags;
  final String imagePath;
}

class _CateringEventCard extends StatelessWidget {
  const _CateringEventCard({required this.event});

  final CateringEvent event;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Optional: Navigate to event details page
        // context.push(AppRoutes.cateringEventDetail, extra: event);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFC6C6C6), width: 1.w),
        ),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.eventName,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(
                    Icons.person,
                    size: 14.w,
                    color: const Color(0xFF858585),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    event.userName,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: const Color(0xFF858585),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14.w,
                    color: const Color(0xFF858585),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      event.address,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: const Color(0xFF858585),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guests',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          color: const Color(0xFF858585),
                        ),
                      ),
                      Text(
                        '${event.numberOfGuests}',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cuisine',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          color: const Color(0xFF858585),
                        ),
                      ),
                      Text(
                        event.cuisinePreference,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Budget/Person',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          color: const Color(0xFF858585),
                        ),
                      ),
                      Text(
                        '\$${event.budgetPerPerson.toStringAsFixed(0)}',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandRed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (event.specialInstructions != null &&
                  event.specialInstructions!.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(
                  event.specialInstructions!,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11.sp,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFF858585),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
