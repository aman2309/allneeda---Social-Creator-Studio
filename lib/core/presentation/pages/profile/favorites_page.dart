import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

import '../food/food_store_detail_page.dart';
import '../food/widgets/add_to_cart_sheet.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  int _selectedIndex = 0;
  final Set<int> _initializedPages = {};
  final GlobalKey _foodFavoritesKey = GlobalKey();
  final GlobalKey _groceryFavoritesKey = GlobalKey();
  final GlobalKey _miscFavoritesKey = GlobalKey();

  void _changeTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
    _initializePage(index);
  }

  void _initializePage(int pageIndex) {
    if (_initializedPages.contains(pageIndex)) {
      return;
    }
    _initializedPages.add(pageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (pageIndex) {
        case 0:
          (_foodFavoritesKey.currentState as dynamic)?.loadPageData();
          break;
        case 1:
          (_groceryFavoritesKey.currentState as dynamic)?.loadPageData();
          break;
        case 2:
          (_miscFavoritesKey.currentState as dynamic)?.loadPageData();
          break;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePage(_selectedIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<FavoritesProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              const ServicesAppBar(
                useSliver: false,
                activeAction: ServicesAppBarAction.favorites,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: Row(
                  children: [
                    _BackButton(),
                    SizedBox(width: 12.w),
                    Text(
                      localizations.favoritesTitle,
                      style: AppTypography.h2.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                    ),
                  ],
                ),
              ),
              _FavoritesTabs(
                selectedIndex: _selectedIndex,
                onChanged: _changeTab,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      _FoodFavoritesGrid(key: _foodFavoritesKey),
                      _GroceryFavoritesGrid(key: _groceryFavoritesKey),
                      _MiscFavoritesGrid(key: _miscFavoritesKey),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
              color: Colors.black.withOpacity(0.08),
            ),
          ],
        ),
        child: Icon(Icons.arrow_back, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _FavoritesTabs extends StatelessWidget {
  const _FavoritesTabs({required this.selectedIndex, required this.onChanged});

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final tabs = [
      _FavoritesTabConfig(
        label: localizations.favoritesTabFood,
        color: AppColors.brandRed,
      ),
      _FavoritesTabConfig(
        label: localizations.favoritesTabGrocery,
        color: AppColors.promotionGreen,
      ),
      _FavoritesTabConfig(
        label: localizations.favoritesTabMisc,
        color: AppColors.brandBlue,
      ),
    ];

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: const Color(0xFFE1E1E1)),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final tab = tabs[index];
          final isActive = selectedIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: isActive ? tab.color : Colors.transparent,
                  borderRadius: BorderRadius.circular(28.r),
                ),
                child: Text(
                  tab.label,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive ? Colors.white : const Color(0xFF9C9C9C),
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

class _FavoritesTabConfig {
  const _FavoritesTabConfig({required this.label, required this.color});

  final String label;
  final Color color;
}

class _FoodFavoritesGrid extends StatefulWidget {
  const _FoodFavoritesGrid({super.key});

  @override
  State<_FoodFavoritesGrid> createState() => _FoodFavoritesGridState();
}

class _FoodFavoritesGridState extends State<_FoodFavoritesGrid> {
  bool _hasInitialized = false;

  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;
    final provider = context.read<FavoritesProvider>();
    provider.loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<FavoritesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.favorites.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: ThemedLoader(),
            ),
          );
        }

        if (provider.error != null && provider.favorites.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Failed to load favorites',
                    style: AppTypography.bodyMedium,
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () => provider.refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.favorites.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('No favorites yet', style: AppTypography.bodyMedium),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 40.w - 16.w) / 2;
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Wrap(
                spacing: 16.w,
                runSpacing: 15.h,
                children: provider.favorites
                    .map(
                      (favorite) => SizedBox(
                        width: cardWidth,
                        child: _FoodMenuCard(
                          item: _favoriteToFoodStoreMenuItem(favorite),
                          l10n: l10n,
                          favoriteId: favorite.id,
                          onDelete: () => provider.deleteFavorite(favorite.id),
                          isDeleting: provider.isDeleting,
                        ),
                      ),
                    )
                    .toList(),
              ),
            );
          },
        );
      },
    );
  }

  FoodStoreMenuItem _favoriteToFoodStoreMenuItem(favorite) {
    final item = favorite.item;
    final deliveryTimeMinutes = item.deliveryTime != null
        ? int.tryParse(item.deliveryTime!.replaceAll(RegExp(r'[^0-9]'), '')) ??
              30
        : 30;
    return FoodStoreMenuItem(
      title: item.name,
      price: item.price.toInt(),
      rating: item.rating ?? 0.0,
      deliveryMinutes: deliveryTimeMinutes,
      imageAsset:
          item.imageUrl ?? 'assets/images/food/food_chicken_over_rice.png',
      offers: {FoodOfferOption.delivery},
    );
  }
}

class _GroceryFavoritesGrid extends StatefulWidget {
  const _GroceryFavoritesGrid({super.key});

  @override
  State<_GroceryFavoritesGrid> createState() => _GroceryFavoritesGridState();
}

class _GroceryFavoritesGridState extends State<_GroceryFavoritesGrid> {
  bool _hasInitialized = false;

  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;
    // TODO: Implement grocery favorites API when available
  }

  static final List<_GroceryFavoriteItem> _items = [
    _GroceryFavoriteItem(
      name: 'Oranges',
      priceLabel: '₹90 / KG',
      price: 90,
      imageAsset: 'assets/images/food/grocery_oranges.png',
    ),
    _GroceryFavoriteItem(
      name: 'Watermelon',
      priceLabel: '₹40 / KG',
      price: 40,
      imageAsset: 'assets/images/food/grocery_watermelon.png',
    ),
    _GroceryFavoriteItem(
      name: 'Cherry',
      priceLabel: '₹150 / KG',
      price: 150,
      imageAsset: 'assets/images/food/grocery_cherry.png',
    ),
    _GroceryFavoriteItem(
      name: 'Avocado',
      priceLabel: '₹450 / KG',
      price: 450,
      imageAsset: 'assets/images/food/grocery_avocado.png',
    ),
    _GroceryFavoriteItem(
      name: 'Broccoli',
      priceLabel: '₹180 / KG',
      price: 180,
      imageAsset: 'assets/images/food/grocery_broccoli.png',
    ),
    _GroceryFavoriteItem(
      name: 'Phenyl',
      priceLabel: '₹70 / KG',
      price: 70,
      imageAsset: 'assets/images/food/grocery_phenyl.png',
    ),
    _GroceryFavoriteItem(
      name: 'Oranges',
      priceLabel: '₹90 / KG',
      price: 90,
      imageAsset: 'assets/images/food/grocery_oranges.png',
    ),
    _GroceryFavoriteItem(
      name: 'Cucumber',
      priceLabel: '₹45 / KG',
      price: 45,
      imageAsset: 'assets/images/food/grocery_cucumber.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(19.w, 17.h, 19.w, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.13),
            blurRadius: 12.r,
            offset: Offset(0, 0),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 20.h),
        child: Column(
          children: [
            for (var i = 0; i < _items.length; i += 2)
              Padding(
                padding: EdgeInsets.only(bottom: 15.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _GroceryFavoriteCard(item: _items[i])),
                    SizedBox(width: 15.w),
                    if (i + 1 < _items.length)
                      Expanded(child: _GroceryFavoriteCard(item: _items[i + 1]))
                    else
                      const Spacer(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiscFavoritesGrid extends StatefulWidget {
  const _MiscFavoritesGrid({super.key});

  @override
  State<_MiscFavoritesGrid> createState() => _MiscFavoritesGridState();
}

class _MiscFavoritesGridState extends State<_MiscFavoritesGrid> {
  bool _hasInitialized = false;

  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;
    // TODO: Implement misc favorites API when available
  }

  static final List<_MiscFavoriteItem> _items = [
    _MiscFavoriteItem(
      name: 'Pigeon Electric Kettle – 1.5L',
      price: '₹780',
      priceValue: 780,
      imageAsset: 'assets/images/misc/pigeon_electric_kettle.png',
    ),
    _MiscFavoriteItem(
      name: 'OnePlus Nord CE 3 Lite',
      price: '₹19,000',
      priceValue: 19000,
      imageAsset: 'assets/images/misc/oneplus_nord_ce3_lite_1.png',
    ),
    _MiscFavoriteItem(
      name: 'LG Front Door Washing Machine',
      price: '₹90,000',
      priceValue: 90000,
      imageAsset: 'assets/images/misc/lg_washing_machine_1.png',
    ),
    _MiscFavoriteItem(
      name: 'Whirlpool Intellifresh 308 Litres',
      price: '₹45,000',
      priceValue: 45000,
      imageAsset: 'assets/images/misc/whirlpool_refrigerator.png',
    ),
    _MiscFavoriteItem(
      name: 'Wonderchef Knife Set',
      price: '₹980',
      priceValue: 980,
      imageAsset: 'assets/images/misc/wonderchef_knife_set.png',
    ),
    _MiscFavoriteItem(
      name: 'Milton 3-Tier Tiffin Box',
      price: '₹949',
      priceValue: 949,
      imageAsset: 'assets/images/misc/milton_tiffin_box_1.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return _FavoritesGrid(
      itemCount: _items.length,
      itemBuilder: (context, index) => _MiscFavoriteCard(
        item: _items[index],
        addLabel: localizations.favoritesAddButton,
      ),
    );
  }
}

class _FavoritesGrid extends StatelessWidget {
  const _FavoritesGrid({required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16.h,
          crossAxisSpacing: 16.w,
          childAspectRatio: 0.68,
        ),
        itemBuilder: itemBuilder,
      ),
    );
  }
}

class _FoodFavoriteItem {
  const _FoodFavoriteItem({
    required this.name,
    required this.imageAsset,
    required this.price,
    required this.rating,
    required this.prepTime,
  });

  final String name;
  final String imageAsset;
  final String price;
  final String rating;
  final String prepTime;

  FoodStoreMenuItem toFoodStoreMenuItem() {
    final ratingValue = double.tryParse(rating) ?? 4.5;
    final prepTimeMinutes =
        int.tryParse(prepTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 30;
    final priceValue =
        int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    return FoodStoreMenuItem(
      title: name,
      price: priceValue,
      rating: ratingValue,
      deliveryMinutes: prepTimeMinutes,
      imageAsset: imageAsset,
      offers: {FoodOfferOption.delivery},
    );
  }
}

class _FoodMenuCard extends StatelessWidget {
  const _FoodMenuCard({
    required this.item,
    required this.l10n,
    required this.favoriteId,
    required this.onDelete,
    this.isDeleting = false,
  });

  final FoodStoreMenuItem item;
  final AppLocalizations l10n;
  final String favoriteId;
  final VoidCallback onDelete;
  final bool isDeleting;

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
              // Delete button (top-right)
              Positioned(
                top: 5.h,
                right: 5.w,
                child: GestureDetector(
                  onTap: isDeleting ? null : onDelete,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4.r,
                        ),
                      ],
                    ),
                    child: isDeleting
                        ? SizedBox(
                            width: 12.w,
                            height: 12.w,
                            child: ThemedLoader(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.delete_outline,
                            size: 16.w,
                            color: AppColors.brandRed,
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

class _FoodFavoriteCard extends StatelessWidget {
  const _FoodFavoriteCard({required this.item});

  final _FoodFavoriteItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandRed,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandRed.withOpacity(0.25),
            blurRadius: 16.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      child: Column(
        children: [
          Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: const Color(0xFFFCC606), width: 2.w),
            ),
            child: ClipOval(
              child: Image.asset(item.imageAsset, fit: BoxFit.cover),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'â­ ${item.rating}',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                '⏰ ${item.prepTime}',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.price,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFCC606),
                ),
              ),
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCC606),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add, size: 16.w, color: AppColors.brandRed),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroceryFavoriteItem {
  const _GroceryFavoriteItem({
    required this.name,
    required this.priceLabel,
    required this.price,
    required this.imageAsset,
  });

  final String name;
  final String priceLabel;
  final int price;
  final String imageAsset;
}

class _GroceryFavoriteCard extends StatefulWidget {
  const _GroceryFavoriteCard({required this.item});

  final _GroceryFavoriteItem item;

  @override
  State<_GroceryFavoriteCard> createState() => _GroceryFavoriteCardState();
}

class _GroceryFavoriteCardState extends State<_GroceryFavoriteCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDCDCDC)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 8.h),
      child: Column(
        children: [
          Container(
            height: 103.181.h,
            margin: EdgeInsets.only(top: 8.h, bottom: 10.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.495.r),
            ),
            child: Center(
              child: SizedBox(
                width: 83.713.w,
                height: 103.181.h,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18.495.r),
                  child: Image.asset(
                    widget.item.imageAsset,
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
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Column(
              children: [
                Text(
                  widget.item.name,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Price: ${widget.item.priceLabel}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 14.sp,
                    color: const Color(0xFF7E7E7E),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: 117.w,
            child: ElevatedButton(
              onPressed: () {
                showProductAddToCartSheet(
                  context: context,
                  price: '₹${widget.item.price}',
                  unit: 'KG',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.promotionGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(45.75.r),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 9.734.h,
                ),
                elevation: 0,
              ),
              child: Text(
                'Add',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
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

class _MiscFavoriteItem {
  const _MiscFavoriteItem({
    required this.name,
    required this.price,
    required this.priceValue,
    required this.imageAsset,
  });

  final String name;
  final String price;
  final int priceValue;
  final String imageAsset;
}

class _MiscFavoriteCard extends StatefulWidget {
  const _MiscFavoriteCard({required this.item, required this.addLabel});

  final _MiscFavoriteItem item;
  final String addLabel;

  @override
  State<_MiscFavoriteCard> createState() => _MiscFavoriteCardState();
}

class _MiscFavoriteCardState extends State<_MiscFavoriteCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDCDCDC)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 8.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 103.h,
            width: 84.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.495.r),
              child: Image.asset(
                widget.item.imageAsset,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.image_outlined,
                      size: 30.w,
                      color: Colors.grey[400],
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Column(
              children: [
                Text(
                  widget.item.name,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                    letterSpacing: -0.25.sp,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Price: ${widget.item.price}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 13.sp,
                    color: const Color(0xFF7E7E7E),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: 117.w,
            child: ElevatedButton(
              onPressed: () {
                showProductAddToCartSheet(
                  context: context,
                  price: '₹${widget.item.price}',
                  unit: 'KG',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0077B6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(45.75.r),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 9.734.h,
                ),
                elevation: 0,
              ),
              child: Text(
                widget.addLabel,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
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
