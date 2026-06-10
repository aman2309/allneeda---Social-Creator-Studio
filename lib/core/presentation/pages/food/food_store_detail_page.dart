import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/food/domain/entities/restaurant_item.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/restaurant_item_provider.dart';
import 'package:provider/provider.dart';

import 'widgets/add_to_cart_sheet.dart';

/// Arguments used to render [FoodStoreDetailPage].
class FoodStoreDetailArgs {
  const FoodStoreDetailArgs({
    required this.storeName,
    required this.categoryTitle,
    required this.menuItems,
    this.restaurantItemsId,
    this.restaurantItemCategoryId,
  });

  final String storeName;
  final String categoryTitle;
  final List<FoodStoreMenuItem> menuItems;
  final int? restaurantItemsId;
  final int? restaurantItemCategoryId;
}

/// Data model representing a menu item within the store detail page.
class FoodStoreMenuItem {
  const FoodStoreMenuItem({
    required this.title,
    required this.price,
    required this.rating,
    required this.deliveryMinutes,
    required this.imageAsset,
    this.offers = const {FoodOfferOption.delivery},
    this.restaurantItem,
  });

  final String title;
  final int price;
  final double rating;
  final int deliveryMinutes;
  final String imageAsset;
  final Set<FoodOfferOption> offers;
  final RestaurantItem? restaurantItem;
}

/// Store detail page showcasing menu items for a selected store.
class FoodStoreDetailPage extends StatefulWidget {
  const FoodStoreDetailPage({super.key, this.args});

  final FoodStoreDetailArgs? args;

  @override
  State<FoodStoreDetailPage> createState() => _FoodStoreDetailPageState();
}

class _FoodStoreDetailPageState extends State<FoodStoreDetailPage> {
  FoodStoreDetailArgs? _detail;
  List<FoodStoreMenuItem> _menuItems = [];
  List<FoodStoreMenuItem> _filteredItems = [];
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchActive = false;
  Set<FoodOfferOption> _selectedOffers = {};
  FoodDeliveryTimeOption? _selectedDeliveryTime;
  FoodPricingOption? _selectedPricing;
  int? _selectedRating;
  String _searchQuery = '';
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _detail = widget.args;
    // Require args with restaurantItemCategoryId
    if (_detail == null || _detail!.restaurantItemCategoryId == null) {
      // Can't proceed without category ID
      return;
    }
  }

  List<FoodStoreMenuItem> _convertRestaurantItemsToMenuItems(
    List<RestaurantItem> items,
  ) {
    return items
        .where((item) => item.status == true) // Only show active items
        .map((item) {
          // Parse delivery time (e.g., "30" or "30m" -> 30)
          int deliveryMinutes = 30;
          if (item.deliveryTime != null && item.deliveryTime!.isNotEmpty) {
            final timeStr = item.deliveryTime!.replaceAll(
              RegExp(r'[^0-9]'),
              '',
            );
            deliveryMinutes = int.tryParse(timeStr) ?? 30;
          }

          return FoodStoreMenuItem(
            title: item.name,
            price: item.unitPrice.toInt(),
            rating:
                item.rating ??
                0.0, // Use rating from API, default to 0.0 if not available
            deliveryMinutes: deliveryMinutes,
            imageAsset: (item.itemImage != null && item.itemImage!.isNotEmpty)
                ? item.itemImage!
                : 'assets/images/food/pizza_cheesy_margherita.png', // Fallback image
            offers: const {FoodOfferOption.delivery},
            restaurantItem: item, // Store reference to original API data
          );
        })
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final shouldActivate = !_isSearchActive;
    setState(() {
      _isSearchActive = shouldActivate;
      _searchController.clear();
      _searchQuery = '';
      if (!shouldActivate) {
        _searchFocusNode.unfocus();
      }
      _filteredItems = _computeFilteredItems();
    });
    if (shouldActivate) {
      Future.microtask(() {
        if (mounted) {
          _searchFocusNode.requestFocus();
        }
      });
    }
  }

  void _onSearchChanged(String value) {
    final query = value.trim().toLowerCase();
    setState(() {
      _searchQuery = query;
      _filteredItems = _computeFilteredItems();
    });
  }

  Future<void> _showFilterDialog(RestaurantItemProvider? itemProvider) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<FoodStoreFilterSelection>(
      context: context,
      builder: (dialogContext) {
        return _FoodFilterDialog(
          l10n: l10n,
          initialSelection: FoodStoreFilterSelection(
            offers: _selectedOffers,
            deliveryTime: _selectedDeliveryTime,
            pricing: _selectedPricing,
            minRating: _selectedRating,
          ),
        );
      },
    );

    if (result != null &&
        _detail?.restaurantItemCategoryId != null &&
        itemProvider != null) {
      setState(() {
        _selectedOffers = Set<FoodOfferOption>.from(result.offers);
        _selectedDeliveryTime = result.deliveryTime;
        _selectedPricing = result.pricing;
        _selectedRating = result.minRating;
      });

      // Reload data with filters from API
      _loadItemsWithFilters(itemProvider);
    }
  }

  /// Load items from API with current filter selections
  void _loadItemsWithFilters(RestaurantItemProvider itemProvider) {
    if (_detail?.restaurantItemCategoryId == null) return;

    // Map filter selections to API parameters
    int? rating;
    String? deliveryTime;
    double? unitPrice;

    // Map rating filter
    if (_selectedRating != null) {
      rating = _selectedRating;
    }

    // Map delivery time filter (skip for now as API expects exact string format)
    // TODO: Handle delivery time filter if API supports range filtering

    // Map pricing filter (skip for now as API expects exact price)
    // TODO: Handle pricing filter if API supports range filtering

    itemProvider.loadItemsByCategory(
      categoryId: _detail!.restaurantItemCategoryId!,
      rating: rating,
      deliveryTime: deliveryTime,
      unitPrice: unitPrice,
    );
  }

  /// Compute filtered items - now only filters by search query and offers
  /// (Rating, delivery time, and pricing are handled by API)
  List<FoodStoreMenuItem> _computeFilteredItems() {
    return _menuItems.where(_matchesFilters).toList();
  }

  bool _matchesFilters(FoodStoreMenuItem item) {
    // Search query filtering (client-side)
    if (_searchQuery.isNotEmpty &&
        !item.title.toLowerCase().contains(_searchQuery)) {
      return false;
    }

    // Offers filtering (client-side, not supported by API)
    if (_selectedOffers.isNotEmpty &&
        !_selectedOffers.every(item.offers.contains)) {
      return false;
    }

    // Rating, delivery time, and pricing are now handled by API
    // So we don't filter by them here anymore

    return true;
  }

  /// Called when page becomes visible to load data
  void loadPageData(RestaurantItemProvider itemProvider) {
    if (_hasInitialized ||
        !mounted ||
        _detail == null ||
        _detail!.restaurantItemCategoryId == null) {
      return;
    }
    _hasInitialized = true;

    // Load items from API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _detail != null &&
          _detail!.restaurantItemCategoryId != null) {
        _loadItemsWithFilters(itemProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cardWidth = (1.sw - 48.w - 16.w) / 2;

    // Require args with restaurantItemCategoryId
    if (_detail == null || _detail!.restaurantItemCategoryId == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Text(
                'Invalid store details. Category ID is required.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.brandRed,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => di.sl<RestaurantItemProvider>(),
      child: Consumer<RestaurantItemProvider>(
        builder: (context, itemProvider, _) {
          // Load data when page becomes visible
          loadPageData(itemProvider);

          // Update menu items from API data whenever provider items change
          // Convert provider items to menu items
          final apiMenuItems = _convertRestaurantItemsToMenuItems(
            itemProvider.items,
          );

          // Update local state when not loading to ensure filtered results are shown
          if (!itemProvider.isLoading) {
            // Update items if they've changed (compare by length and first item ID)
            final shouldUpdate =
                _menuItems.length != apiMenuItems.length ||
                (apiMenuItems.isNotEmpty &&
                    _menuItems.isNotEmpty &&
                    apiMenuItems.first.restaurantItem?.id !=
                        _menuItems.first.restaurantItem?.id) ||
                (apiMenuItems.isEmpty != _menuItems.isEmpty);

            if (shouldUpdate) {
              _menuItems = apiMenuItems;
              _filteredItems = _computeFilteredItems();
            }
          }

          // Use current items for display (from provider if not loading, otherwise cached)
          final currentMenuItems = !itemProvider.isLoading
              ? apiMenuItems
              : _menuItems;
          final currentFilteredItems = !itemProvider.isLoading
              ? currentMenuItems.where(_matchesFilters).toList()
              : _filteredItems;

          return _buildScaffold(
            context,
            l10n,
            cardWidth,
            itemProvider,
            currentFilteredItems,
          );
        },
      ),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    AppLocalizations l10n,
    double cardWidth,
    RestaurantItemProvider? itemProvider,
    List<FoodStoreMenuItem> filteredItems,
  ) {
    final isLoading = itemProvider?.isLoading ?? false;
    final hasError = itemProvider?.error != null;
    final isEmpty =
        itemProvider != null &&
        !isLoading &&
        !hasError &&
        itemProvider.items.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ServicesAppBar(useSliver: false),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 20.h),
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
                      _detail!.storeName,
                      style: AppTypography.h3.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  SizedBox(width: 20.w),
                  if (!_isSearchActive) ...[
                    _CircleIconButton(
                      icon: Icons.search,
                      backgroundColor: AppColors.brandRed,
                      iconColor: Colors.white,
                      onTap: _toggleSearch,
                      size: 31.118.w,
                    ),
                    SizedBox(width: 12.w),
                    _CircleIconButton(
                      icon: Icons.filter_alt_outlined,
                      backgroundColor: const Color(0xFFFCC606),
                      iconColor: Colors.black,
                      onTap: () => _showFilterDialog(itemProvider),
                      size: 31.118.w,
                    ),
                  ] else
                    SizedBox(width: 43.118.w),
                ],
              ),
            ),
            if (_isSearchActive) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(21.w, 0, 18.w, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F1F1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              size: 18.w,
                              color: const Color(0xFF6B6868),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF6B6868),
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText: l10n.foodStoreDetailSearchHint,
                                  hintStyle: AppTypography.bodyMedium.copyWith(
                                    fontSize: 14.sp,
                                    color: const Color(0xFF6B6868),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                                onChanged: _onSearchChanged,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: _toggleSearch,
                      child: Container(
                        width: 24.w,
                        height: 24.w,
                        margin: EdgeInsets.only(top: 11.h),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.clear,
                          size: 24.w,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Padding(
                      padding: EdgeInsets.only(top: 6.h),
                      child: _CircleIconButton(
                        icon: Icons.filter_alt_outlined,
                        backgroundColor: const Color(0xFFFCC606),
                        iconColor: Colors.black,
                        onTap: () => _showFilterDialog(itemProvider),
                        size: 31.118.w,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: 350.w,
                    margin: EdgeInsets.only(bottom: 24.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.13),
                          blurRadius: 12.r,
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          (350.w - 284.w) / 2,
                          25.h,
                          (350.w - 284.w) / 2,
                          15.h,
                        ),
                        child: Wrap(
                          spacing: 42.w,
                          runSpacing: 15.h,
                          children: filteredItems
                              .map(
                                (item) => SizedBox(
                                  width: 120.823.w,
                                  child: _FoodMenuCard(
                                    item: item,
                                    l10n: l10n,
                                    restaurantItemCategoryId:
                                        _detail?.restaurantItemCategoryId,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ] else
              Expanded(
                child: isLoading
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: const ThemedLoader(),
                        ),
                      )
                    : hasError
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Text(
                            'Error loading menu items',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.brandRed,
                            ),
                          ),
                        ),
                      )
                    : isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Text(
                            'No menu items available',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.lightBlack,
                            ),
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 24.h),
                        child: Wrap(
                          spacing: 16.w,
                          runSpacing: 15.h,
                          children: filteredItems
                              .map(
                                (item) => SizedBox(
                                  width: cardWidth,
                                  child: _FoodMenuCard(
                                    item: item,
                                    l10n: l10n,
                                    restaurantItemCategoryId:
                                        _detail?.restaurantItemCategoryId,
                                  ),
                                ),
                              )
                              .toList(),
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

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.onTap,
    this.size,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback? onTap;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final buttonSize = size ?? 44.w;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: buttonSize,
        height: buttonSize,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: iconColor, size: (buttonSize * 0.5).w),
      ),
    );
  }
}

class _FoodMenuCard extends StatelessWidget {
  const _FoodMenuCard({
    required this.item,
    required this.l10n,
    this.restaurantItemCategoryId,
  });

  final FoodStoreMenuItem item;
  final AppLocalizations l10n;
  final int? restaurantItemCategoryId;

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
                        // Use real unitPrice from API data if available, otherwise fallback to price
                        final basePrice =
                            item.restaurantItem?.unitPrice.toInt() ??
                            item.price;
                        final restaurantItem = item.restaurantItem;
                        if (restaurantItem != null &&
                            restaurantItem.serviceId != null) {
                          // Use service_id._id from the restaurant item response
                          showAddToCartSheet(
                            context: context,
                            basePrice: basePrice,
                            itemId: restaurantItem.id,
                            serviceId: restaurantItem.serviceId,
                            // After successful add, open the cart (same behavior as search results)
                            onCheckout: () {
                              context.push(AppRoutes.yourCart);
                            },
                          );
                        } else {
                          // Fallback: show error if restaurant item data is not available
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Item data not available. Please try again.',
                              ),
                            ),
                          );
                        }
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

class _FoodFilterDialog extends StatefulWidget {
  const _FoodFilterDialog({required this.l10n, required this.initialSelection});

  final AppLocalizations l10n;
  final FoodStoreFilterSelection initialSelection;

  @override
  State<_FoodFilterDialog> createState() => _FoodFilterDialogState();
}

class _FoodFilterDialogState extends State<_FoodFilterDialog> {
  late Set<FoodOfferOption> _offers;
  FoodDeliveryTimeOption? _deliveryTime;
  FoodPricingOption? _pricing;
  int? _minRating;

  @override
  void initState() {
    super.initState();
    _offers = Set<FoodOfferOption>.from(widget.initialSelection.offers);
    _deliveryTime = widget.initialSelection.deliveryTime;
    _pricing = widget.initialSelection.pricing;
    _minRating = widget.initialSelection.minRating;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final hasSelection =
        _offers.isNotEmpty ||
        _deliveryTime != null ||
        _pricing != null ||
        _minRating != null;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      backgroundColor: Colors.transparent,
      child: Center(
        child: Container(
          width: 290.w,
          constraints: BoxConstraints(maxHeight: 542.h),
          padding: EdgeInsets.symmetric(horizontal: 16.7.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.022.r),
            border: Border.all(color: AppColors.brandRed, width: 0.835.w),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.7.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        l10n.foodStoreFilterTitle,
                        textAlign: TextAlign.start,
                        style: AppTypography.h3.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF181C2E),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 37.58.w,
                        height: 37.58.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFEDEDED),
                        ),
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/icons/food/filter_close.png',
                          width: 20.w,
                          height: 20.w,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.close,
                              size: 20.w,
                              color: AppColors.lightBlack,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 23.39.h),
                _FilterSectionTitle(text: l10n.foodStoreFilterOffers),
                SizedBox(height: 10.02.h),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _ChoiceChip(
                          label: _offerLabel(l10n, FoodOfferOption.delivery),
                          isSelected: _offers.contains(
                            FoodOfferOption.delivery,
                          ),
                          onTap: () => _toggleOffer(FoodOfferOption.delivery),
                          width: 78.5.w,
                        ),
                        SizedBox(width: 12.w),
                        _ChoiceChip(
                          label: _offerLabel(l10n, FoodOfferOption.pickUp),
                          isSelected: _offers.contains(FoodOfferOption.pickUp),
                          onTap: () => _toggleOffer(FoodOfferOption.pickUp),
                          width: 72.66.w,
                        ),
                        SizedBox(width: 12.w),
                        _ChoiceChip(
                          label: _offerLabel(l10n, FoodOfferOption.offer),
                          isSelected: _offers.contains(FoodOfferOption.offer),
                          onTap: () => _toggleOffer(FoodOfferOption.offer),
                          width: 65.14.w,
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    _ChoiceChip(
                      label: _offerLabel(l10n, FoodOfferOption.onlinePayment),
                      isSelected: _offers.contains(
                        FoodOfferOption.onlinePayment,
                      ),
                      onTap: () => _toggleOffer(FoodOfferOption.onlinePayment),
                      width: 197.09.w,
                    ),
                  ],
                ),
                SizedBox(height: 16.7.h),
                _FilterSectionTitle(text: l10n.foodStoreFilterDeliverTime),
                SizedBox(height: 10.02.h),
                Row(
                  children: [
                    _ChoiceChip(
                      label: _deliveryLabel(l10n, FoodDeliveryTimeOption.fast),
                      isSelected: _deliveryTime == FoodDeliveryTimeOption.fast,
                      onTap: () => _selectDelivery(FoodDeliveryTimeOption.fast),
                      width: 88.w,
                    ),
                    SizedBox(width: 12.w),
                    _ChoiceChip(
                      label: _deliveryLabel(
                        l10n,
                        FoodDeliveryTimeOption.medium,
                      ),
                      isSelected:
                          _deliveryTime == FoodDeliveryTimeOption.medium,
                      onTap: () =>
                          _selectDelivery(FoodDeliveryTimeOption.medium),
                      width: 72.w,
                    ),
                    SizedBox(width: 12.w),
                    _ChoiceChip(
                      label: _deliveryLabel(l10n, FoodDeliveryTimeOption.slow),
                      isSelected: _deliveryTime == FoodDeliveryTimeOption.slow,
                      onTap: () => _selectDelivery(FoodDeliveryTimeOption.slow),
                      width: 70.w,
                    ),
                  ],
                ),
                SizedBox(height: 16.7.h),
                _FilterSectionTitle(text: l10n.foodStoreFilterPricing),
                SizedBox(height: 10.02.h),
                Wrap(
                  spacing: 12.w,
                  children: FoodPricingOption.values
                      .map(
                        (option) => _PriceChip(
                          label: _pricingLabel(l10n, option),
                          isSelected: _pricing == option,
                          onTap: () => _selectPricing(option),
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 16.7.h),
                _FilterSectionTitle(text: l10n.foodStoreFilterRating),
                SizedBox(height: 10.02.h),
                Row(
                  children: List.generate(5, (index) {
                    final starValue = index + 1;
                    final isActive =
                        _minRating != null && starValue <= (_minRating ?? 0);
                    return Padding(
                      padding: EdgeInsets.only(right: index == 4 ? 0 : 12.w),
                      child: _RatingStar(
                        starIndex: starValue,
                        isActive: isActive,
                        onTap: () => _selectRating(starValue),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 28.h),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: hasSelection ? _clearFilters : null,
                        child: Container(
                          height: 45.93.h,
                          decoration: BoxDecoration(
                            color: hasSelection
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10.022.r),
                            border: Border.all(
                              color: hasSelection
                                  ? AppColors.brandBlue
                                  : AppColors.brandBlue.withOpacity(0.2),
                              width: 1.w,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.foodStoreFilterClear.toUpperCase(),
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: hasSelection
                                  ? AppColors.brandBlue
                                  : AppColors.brandBlue.withOpacity(0.2),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: hasSelection ? _applySelection : null,
                        child: Container(
                          height: 45.93.h,
                          decoration: BoxDecoration(
                            color: hasSelection
                                ? AppColors.brandBlue
                                : AppColors.brandBlue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10.022.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.foodStoreFilterApply.toUpperCase(),
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.7.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toggleOffer(FoodOfferOption option) {
    setState(() {
      if (_offers.contains(option)) {
        _offers.remove(option);
      } else {
        _offers.add(option);
      }
    });
  }

  void _selectDelivery(FoodDeliveryTimeOption option) {
    setState(() {
      _deliveryTime = option;
    });
  }

  void _selectPricing(FoodPricingOption option) {
    setState(() {
      _pricing = option;
    });
  }

  void _selectRating(int rating) {
    setState(() {
      if (_minRating == rating) {
        _minRating = null;
      } else {
        _minRating = rating;
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _offers = {};
      _deliveryTime = null;
      _pricing = null;
      _minRating = null;
    });
    _applySelection();
  }

  void _applySelection() {
    Navigator.of(context).pop(
      FoodStoreFilterSelection(
        offers: _offers,
        deliveryTime: _deliveryTime,
        pricing: _pricing,
        minRating: _minRating,
      ),
    );
  }

  String _offerLabel(AppLocalizations l10n, FoodOfferOption option) {
    switch (option) {
      case FoodOfferOption.delivery:
        return l10n.foodStoreFilterDelivery;
      case FoodOfferOption.pickUp:
        return l10n.foodStoreFilterPickUp;
      case FoodOfferOption.offer:
        return l10n.foodStoreFilterOffer;
      case FoodOfferOption.onlinePayment:
        return l10n.foodStoreFilterOnlinePayment;
    }
  }

  String _deliveryLabel(AppLocalizations l10n, FoodDeliveryTimeOption option) {
    switch (option) {
      case FoodDeliveryTimeOption.fast:
        return l10n.foodStoreFilterDeliveryFast;
      case FoodDeliveryTimeOption.medium:
        return l10n.foodStoreFilterDeliveryMedium;
      case FoodDeliveryTimeOption.slow:
        return l10n.foodStoreFilterDeliverySlow;
    }
  }

  String _pricingLabel(AppLocalizations l10n, FoodPricingOption option) {
    switch (option) {
      case FoodPricingOption.low:
        return l10n.foodStoreFilterPriceLow;
      case FoodPricingOption.medium:
        return l10n.foodStoreFilterPriceMid;
      case FoodPricingOption.high:
        return l10n.foodStoreFilterPriceHigh;
    }
  }
}

class _FilterSectionTitle extends StatelessWidget {
  const _FilterSectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTypography.bodySmall.copyWith(
        fontSize: 10.857.sp,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF32343E),
        letterSpacing: 0,
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.width,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
        height: 38.42.h,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandBlue : Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? AppColors.brandBlue : const Color(0xFFEDEDED),
            width: 1.w,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
            color: isSelected ? Colors.white : const Color(0xFF464E57),
            letterSpacing: -0.2784,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  const _PriceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.09.w,
        height: 40.09.w,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandBlue : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.brandBlue : const Color(0xFFE0E0E0),
            width: 1.w,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 15.sp,
            fontWeight: FontWeight.w400,
            color: isSelected ? Colors.white : const Color(0xFF464E57),
            height: 1.22,
          ),
        ),
      ),
    );
  }
}

class _RatingStar extends StatelessWidget {
  const _RatingStar({
    required this.starIndex,
    required this.isActive,
    required this.onTap,
  });

  final int starIndex;
  final bool isActive;
  final VoidCallback onTap;

  String _getStarAsset() {
    switch (starIndex) {
      case 1:
        return 'assets/icons/food/filter_star_01.png';
      case 2:
        return 'assets/icons/food/filter_star_02.png';
      case 3:
        return 'assets/icons/food/filter_star_04.png';
      case 4:
        return 'assets/icons/food/filter_star_04.png';
      case 5:
        return 'assets/icons/food/filter_star_05.png';
      default:
        return 'assets/icons/food/filter_star_04.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40.09.w,
        height: 40.09.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
          border: Border.all(
            color: isActive ? const Color(0xFFFF9800) : const Color(0xFFE0E0E0),
            width: 1.w,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.star,
          size: 20.w,
          color: isActive ? const Color(0xFFFF9800) : const Color(0xFFE0E0E0),
        ),
      ),
    );
  }
}

class FoodStoreFilterSelection {
  const FoodStoreFilterSelection({
    required this.offers,
    this.deliveryTime,
    this.pricing,
    this.minRating,
  });

  final Set<FoodOfferOption> offers;
  final FoodDeliveryTimeOption? deliveryTime;
  final FoodPricingOption? pricing;
  final int? minRating;
}

enum FoodOfferOption { delivery, pickUp, offer, onlinePayment }

enum FoodDeliveryTimeOption { fast, medium, slow }

enum FoodPricingOption { low, medium, high }
