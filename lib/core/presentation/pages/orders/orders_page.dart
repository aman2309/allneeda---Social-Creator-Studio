import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/order_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

enum _OrderStatusFilter { outForDelivery, inProgress }

/// Orders page for viewing order history and tracking
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with AutomaticKeepAliveClientMixin {
  late OrderProvider _orderProvider;
  bool _hasLoadedData = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _orderProvider = di.sl<OrderProvider>();
  }

  /// Load page data - called by parent navigation page when page becomes visible
  void loadPageData() {
    if (_hasLoadedData || !mounted) return;
    _hasLoadedData = true;
    // Load both ongoing and completed orders
    _orderProvider.loadOrders();
    _orderProvider.loadCompletedOrders();
  }

  static const List<_FilterCategoryOption> _filterCategories = [
    _FilterCategoryOption(
      labelKey: 'ordersFilterCategoryFood',
      fallback: 'Food Delivery',
      categoryIndex: 1,
    ),
    _FilterCategoryOption(
      labelKey: 'ordersFilterCategoryGrocery',
      fallback: 'Grocery Essentials',
      categoryIndex: 2,
    ),
    _FilterCategoryOption(
      labelKey: 'ordersFilterCategoryShopping',
      fallback: 'Shopping Deals',
      categoryIndex: 3,
    ),
    _FilterCategoryOption(
      labelKey: 'ordersFilterCategoryItServices',
      fallback: 'IT Services',
      categoryIndex: 4,
    ),
    _FilterCategoryOption(
      labelKey: 'ordersFilterCategoryHomeServices',
      fallback: 'Home Services',
      categoryIndex: 6,
    ),
  ];

  static const List<_FilterStatusOption> _filterStatuses = [
    _FilterStatusOption(
      labelKey: 'ordersStatusOutForDelivery',
      fallback: 'Out for Delivery',
      filter: _OrderStatusFilter.outForDelivery,
    ),
    _FilterStatusOption(
      labelKey: 'ordersStatusInProgress',
      fallback: 'In-Progress',
      filter: _OrderStatusFilter.inProgress,
    ),
  ];

  final GlobalKey _filterButtonKey = GlobalKey();

  static const List<_CategoryConfig> _mainCategories = [
    _CategoryConfig('ordersChipAll', 'All'),
    _CategoryConfig('ordersChipFood', '🍎 Food Orders'),
    _CategoryConfig('ordersChipGrocery', '🛒 Grocery Orders'),
    _CategoryConfig('ordersChipShopping', 'Shopping Deals'),
    _CategoryConfig('ordersChipItServices', '💻 IT Services'),
    _CategoryConfig('ordersChipCatering', '🚚 Catering & Truck Services'),
    _CategoryConfig('ordersChipHomeServices', '🧑 Home Services'),
  ];

  int _selectedOngoingCategory = 0;
  int _selectedCompletedCategory = 0;
  _OrderStatusFilter? _ongoingStatusFilter;
  _OrderStatusFilter? _completedStatusFilter;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final localizations = AppLocalizations.of(context);

    return ChangeNotifierProvider.value(
      value: _orderProvider,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: DefaultTabController(
          length: 2,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ServicesAppBar(useSliver: false),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          color: Colors.white,
                          child: Text(
                            localizations?.translate('ordersTitle') ??
                                'Order History',
                            style: AppTypography.h3.copyWith(
                              fontSize: 18.sp,
                              color: AppColors.lightBlack,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        key: _filterButtonKey,
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.tune,
                            size: 18.w,
                            color: AppColors.lightBlack,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () => _showFilterDialog(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: Colors.white,
                  child: TabBar(
                    labelColor: AppColors.lightBlack,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: AppColors.lightBlack,
                    indicatorWeight: 3.w,
                    labelStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    tabs: [
                      Tab(
                        text:
                            localizations?.translate('ordersTabOngoing') ??
                            'Ongoing',
                      ),
                      Tab(
                        text:
                            localizations?.translate('ordersTabCompleted') ??
                            'Completed',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildOngoingTab(context),
                      _buildCompletedTab(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOngoingTab(BuildContext context) {
    final isGrocerySelected = _selectedOngoingCategory == 2;
    final isShoppingSelected = _selectedOngoingCategory == 3;
    final statusFilter = _ongoingStatusFilter;

    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        return Column(
          children: [
            _buildCategoryChips(
              context: context,
              categories: _mainCategories,
              selectedIndex: _selectedOngoingCategory,
              onSelected: (index) {
                setState(() => _selectedOngoingCategory = index);
              },
            ),
            // Show loading or error state
            if (orderProvider.isLoading)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: const Center(child: ThemedLoader()),
                ),
              )
            else if (orderProvider.error != null)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error loading orders',
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ElevatedButton(
                        onPressed: () => orderProvider.refreshOrders(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => orderProvider.refreshOrders(),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isGrocerySelected)
                          ..._buildOngoingGrocerySections(
                            context,
                            statusFilter: statusFilter,
                          )
                        else if (isShoppingSelected)
                          ..._buildOngoingShoppingSections(
                            context,
                            statusFilter: statusFilter,
                          )
                        else
                          ..._buildOngoingDefaultSections(
                            context,
                            statusFilter: statusFilter,
                          ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCompletedTab(BuildContext context) {
    final isGrocerySelected = _selectedCompletedCategory == 2;
    final statusFilter = _completedStatusFilter;

    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        return Column(
          children: [
            _buildCategoryChips(
              context: context,
              categories: _mainCategories,
              selectedIndex: _selectedCompletedCategory,
              onSelected: (index) {
                setState(() => _selectedCompletedCategory = index);
              },
            ),
            // Show loading or error state
            if (orderProvider.isLoadingCompleted)
              Padding(
                padding: EdgeInsets.all(16.w),
                child: const Center(child: ThemedLoader()),
              )
            else if (orderProvider.completedError != null)
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Text(
                      'Error loading completed orders',
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ElevatedButton(
                      onPressed: () => orderProvider.refreshCompletedOrders(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => orderProvider.refreshCompletedOrders(),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isGrocerySelected)
                        ..._buildCompletedGrocerySections(
                          context,
                          statusFilter: statusFilter,
                        )
                      else
                        ..._buildCompletedDefaultSections(
                          context,
                          statusFilter: statusFilter,
                        ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showFilterDialog(BuildContext context) async {
    final tabController = DefaultTabController.of(context);
    final activeTabIndex = tabController.index;
    final renderBox =
        _filterButtonKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final offset = renderBox != null && overlay != null
        ? renderBox.localToGlobal(Offset.zero, ancestor: overlay)
        : Offset.zero;
    final buttonSize = renderBox?.size ?? Size.zero;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (dialogContext) {
        final panelWidth = 196.w;
        final left = math.max(
          16.w,
          (offset.dx + buttonSize.width) - panelWidth,
        );
        final top = offset.dy + buttonSize.height + 8.h;
        final localizations = AppLocalizations.of(context);

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(dialogContext).pop(),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              child: Material(
                color: Colors.transparent,
                child: _OrderFilterPanel(
                  localizations: localizations,
                  categories: _filterCategories,
                  statuses: _filterStatuses,
                  activeCategoryIndex: activeTabIndex == 0
                      ? _selectedOngoingCategory
                      : _selectedCompletedCategory,
                  activeStatusFilter: activeTabIndex == 0
                      ? _ongoingStatusFilter
                      : _completedStatusFilter,
                  onCategorySelected: (categoryIndex) {
                    Navigator.of(dialogContext).pop();
                    setState(() {
                      if (activeTabIndex == 0) {
                        _selectedOngoingCategory = categoryIndex;
                      } else {
                        _selectedCompletedCategory = categoryIndex;
                      }
                    });
                  },
                  onStatusSelected: (statusFilter) {
                    Navigator.of(dialogContext).pop();
                    setState(() {
                      if (activeTabIndex == 0) {
                        _ongoingStatusFilter = statusFilter;
                      } else {
                        _completedStatusFilter = statusFilter;
                      }
                    });
                  },
                  onClearStatus: () {
                    Navigator.of(dialogContext).pop();
                    setState(() {
                      if (activeTabIndex == 0) {
                        _ongoingStatusFilter = null;
                      } else {
                        _completedStatusFilter = null;
                      }
                    });
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryChips({
    required BuildContext context,
    required List<_CategoryConfig> categories,
    required int selectedIndex,
    required ValueChanged<int> onSelected,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 12.h, bottom: 4.h),
      child: Row(
        children: [
          for (var i = 0; i < categories.length; i++)
            Padding(
              padding: EdgeInsets.only(
                right: i == categories.length - 1 ? 0 : 10.w,
              ),
              child: _CategoryChip(
                label:
                    AppLocalizations.of(
                      context,
                    )?.translate(categories[i].key) ??
                    categories[i].fallback,
                isSelected: i == selectedIndex,
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildOngoingDefaultSections(
    BuildContext context, {
    _OrderStatusFilter? statusFilter,
  }) {
    final localizations = AppLocalizations.of(context);
    final orderProvider = context.read<OrderProvider>();

    // Don't show empty message while loading
    if (orderProvider.isLoading) {
      return [];
    }

    // Get ongoing orders from API
    final apiOrders = orderProvider.ongoingOrders;

    if (apiOrders.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.all(24.w),
          child: Center(
            child: Text(
              'No ongoing orders found',
              style: AppTypography.bodyMedium.copyWith(color: Colors.grey),
            ),
          ),
        ),
      ];
    }

    // Build order cards from API data
    final orderCards = apiOrders
        .where((order) {
          // Filter out orders with empty products
          return order.products.isNotEmpty;
        })
        .map((order) {
          // Calculate total from products
          final total = order.totalPrice;
          final itemCount = order.totalQuantity;

          // Format date
          final date =
              '${order.createdAt.day} ${_getMonthName(order.createdAt.month)}, ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}';

          // Get first product name or create a bundle description
          final productNames = order.products
              .map((p) => p.itemDetails?.name ?? 'Item')
              .take(2)
              .join(' + ');

          // Get restaurant name from first product or use default
          final restaurantName =
              order.products.first.itemDetails?.businessBranch?.firstName ??
              order.products.first.itemDetails?.name ??
              'Restaurant';

          return _FoodOrderCard(
            data: _FoodOrderData(
              bundleName: productNames.isNotEmpty ? productNames : 'Order',
              typeLabel: 'Type : ${order.service?.name ?? 'Food Delivery'}',
              restaurantName: restaurantName,
              orderId: '#${order.orderNowId}',
              orderNowId: order.orderNowId,
              amountLabel: '₹ ${total.toStringAsFixed(2)}',
              scheduleLabel: date,
              metaLabel: '$itemCount items',
              statusLabel: order.orderStatus,
              statusColor: _getStatusColor(order.orderStatus),
              imageAsset:
                  'assets/images/food/food_chicken_burger.png', // Default image
            ),
            primaryButtonLabel:
                localizations?.translate('ordersButtonTrackOrder') ??
                'Track Order',
          );
        })
        .toList();

    return [
      _SectionTitle(
        title:
            localizations?.translate('ordersSectionFoodDelivery') ?? 'Orders',
      ),
      ...orderCards,
    ];
  }

  Color _getStatusColor(String status) {
    final statusLower = status.toLowerCase();
    if (statusLower.contains('pending')) return const Color(0xFFFF7A22);
    if (statusLower.contains('completed')) return const Color(0xFF00B545);
    if (statusLower.contains('cancelled')) return Colors.red;
    if (statusLower.contains('delivered')) return const Color(0xFF00B545);
    return const Color(0xFF6308C5);
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  List<Widget> _buildOngoingGrocerySections(
    BuildContext context, {
    _OrderStatusFilter? statusFilter,
  }) {
    final localizations = AppLocalizations.of(context);

    final statusLabel =
        localizations?.translate('ordersStatusOutForDelivery') ??
        'Out for Delivery';

    if (!_matchesStatus(statusLabel, statusFilter)) {
      return [];
    }

    return [
      _SectionTitle(
        title:
            localizations?.translate('ordersSectionGroceryEssentials') ??
            'Grocery Essentials',
      ),
      _GroceryTrackingCard(
        statusLabel: statusLabel,
        orderCode: '#GROC12345',
        date: '22 Jul 2025',
        vendor: 'BigBasket Express',
        items: [
          '🥛 Amul Milk – 1L',
          '🥔 Potatoes – 1kg',
          '🧼 Vim Dishwash Gel – 750ml',
          '🍅 Tomatoes – 1kg',
        ],
        eta: '28 mins',
        totalLabel: '₹258',
        helpLabel: localizations?.translate('ordersButtonHelp') ?? 'Help',
        trackLabel:
            localizations?.translate('ordersButtonTrackOrder') ?? 'Track Order',
      ),
    ];
  }

  List<Widget> _buildOngoingShoppingSections(
    BuildContext context, {
    _OrderStatusFilter? statusFilter,
  }) {
    final localizations = AppLocalizations.of(context);

    const shoppingOrders = [
      _ShoppingOngoingData(
        orderCode: 'Order #ELEC1122',
        statusFallback: '✅ Shipped',
        statusLocalizationKey: 'ordersStatusShipped',
        statusEmoji: null,
        date: '20 Jul 2025',
        vendorLabel: '📱 Electronics Bazaar | 1 item',
        deliveryLabel: 'Deliver By Tuesday',
        totalLabel: '₹1,999',
      ),
      _ShoppingOngoingData(
        orderCode: 'Order #HOME7789',
        statusFallback: 'Out for Delivery',
        statusLocalizationKey: 'ordersStatusOutForDelivery',
        statusEmoji: '🚚',
        date: '18 Jul 2025',
        vendorLabel: 'ðŸ  Home Living | 2 items',
        deliveryLabel: 'Deliver By Tomorrow',
        totalLabel: '₹2,850',
      ),
    ];

    final cards = <Widget>[];

    for (final order in shoppingOrders) {
      final localizedStatus = order.statusLocalizationKey == null
          ? order.statusFallback
          : localizations?.translate(order.statusLocalizationKey!) ??
                order.statusFallback;
      final statusLabel = order.statusEmoji == null
          ? localizedStatus
          : '${order.statusEmoji} $localizedStatus';

      if (!_matchesStatus(statusLabel, statusFilter)) {
        continue;
      }

      cards.add(
        _ShoppingOrderCard(
          statusLabel: statusLabel,
          orderCode: order.orderCode,
          date: order.date,
          vendor: order.vendorLabel,
          scheduleLabel: order.deliveryLabel,
          totalLabel: order.totalLabel,
          primaryButtonLabel:
              localizations?.translate('ordersButtonTrackOrder') ??
              'Track Order',
          secondaryButtonLabel:
              localizations?.translate('ordersButtonViewDetails') ??
              'View Details',
        ),
      );
    }

    if (cards.isEmpty) {
      return [];
    }

    return [
      _SectionTitle(
        title:
            localizations?.translate('ordersSectionShoppingDeals') ??
            'Shopping Deals',
      ),
      ...cards,
    ];
  }

  List<Widget> _buildCompletedDefaultSections(
    BuildContext context, {
    _OrderStatusFilter? statusFilter,
  }) {
    final localizations = AppLocalizations.of(context);
    final orderProvider = context.read<OrderProvider>();

    // Get completed orders from API
    final apiOrders = orderProvider.completedOrdersList;

    if (apiOrders.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.all(24.w),
          child: Center(
            child: Text(
              'No completed orders found',
              style: AppTypography.bodyMedium.copyWith(color: Colors.grey),
            ),
          ),
        ),
      ];
    }

    // Build order cards from API data
    final orderCards = apiOrders
        .where((order) {
          // Filter out orders with empty products
          return order.products.isNotEmpty;
        })
        .map((order) {
          // Calculate total from products
          final total = order.totalPrice;
          final itemCount = order.totalQuantity;

          // Format date
          final date =
              '${order.createdAt.day} ${_getMonthName(order.createdAt.month)}, ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}';

          // Get first product name or create a bundle description
          final productNames = order.products
              .map((p) => p.itemDetails?.name ?? 'Item')
              .take(3)
              .join(' + ');

          // Get restaurant name from first product or use default
          final restaurantName =
              order.products.first.itemDetails?.businessBranch?.firstName ??
              order.products.first.itemDetails?.name ??
              'Restaurant';

          return _CompletedFoodOrderCard(
            data: _FoodOrderData(
              bundleName: productNames.isNotEmpty ? productNames : 'Order',
              typeLabel: order.service != null
                  ? 'Type : ${order.service!.name}'
                  : null,
              restaurantName: restaurantName,
              orderId: '#${order.orderNowId}',
              orderNowId: order.orderNowId,
              amountLabel: '₹ ${total.toStringAsFixed(2)}',
              scheduleLabel: date,
              metaLabel: '$itemCount items',
              statusLabel: order.orderStatus,
              statusColor: _getStatusColor(order.orderStatus),
              imageAsset:
                  'assets/images/food/food_chicken_burger.png', // Default image
            ),
            statusLabel:
                localizations?.translate('ordersStatusCompleted') ??
                order.orderStatus,
            rateLabel: localizations?.translate('ordersButtonRate') ?? 'Rate',
            refundLabel:
                localizations?.translate('ordersButtonRefund') ?? 'Refund',
            reorderLabel:
                localizations?.translate('ordersButtonReorder') ?? 'Re-Order',
            onRate: () => _showOrderRatingDialog(
              context,
              orderId: '#${order.orderNowId}',
            ),
          );
        })
        .toList();

    return [
      _SectionTitle(
        title:
            localizations?.translate('ordersSectionFoodDelivery') ?? 'Orders',
      ),
      ...orderCards,
    ];
  }

  List<Widget> _buildCompletedGrocerySections(
    BuildContext context, {
    _OrderStatusFilter? statusFilter,
  }) {
    final localizations = AppLocalizations.of(context);

    const groceryOrders = [
      _GroceryCompletedData(
        orderCode: '#GROC11545',
        date: '20 Jul 2025',
        vendor: 'BigBasket Express',
        items: ['ðŸŒ Banana â€“ Yelakki â€“ 500g', '🧃 Tropicana Juice – 1L'],
        totalLabel: '₹205',
      ),
      _GroceryCompletedData(
        orderCode: '#GROC12378',
        date: '20 Jul 2025',
        vendor: 'Zepto Express',
        items: ['🧂 Tata Salt – 1kg', '🧻 Kitchen Roll – 2 rolls'],
        totalLabel: '₹158',
      ),
    ];

    final cards = <Widget>[];

    for (final order in groceryOrders) {
      final statusLabel =
          localizations?.translate('ordersStatusDelivered') ?? 'Delivered';
      if (!_matchesStatus(statusLabel, statusFilter)) {
        continue;
      }

      cards.add(
        _GroceryCompletedCard(
          data: order,
          statusLabel: statusLabel,
          rateLabel: localizations?.translate('ordersButtonRate') ?? 'Rate',
          refundLabel:
              localizations?.translate('ordersButtonRefund') ?? 'Refund',
          reorderLabel:
              localizations?.translate('ordersButtonReorder') ?? 'Re-Order',
          onRate: () =>
              _showOrderRatingDialog(context, orderId: order.orderCode),
        ),
      );
    }

    if (cards.isEmpty) {
      return [];
    }

    return [
      _SectionTitle(
        title:
            localizations?.translate('ordersSectionGroceryEssentials') ??
            'Grocery Essentials',
      ),
      ...cards,
    ];
  }

  bool _matchesStatus(String statusLabel, _OrderStatusFilter? filter) {
    if (filter == null) {
      return true;
    }

    final normalized = statusLabel.toLowerCase();

    switch (filter) {
      case _OrderStatusFilter.outForDelivery:
        return normalized.contains('out for delivery');
      case _OrderStatusFilter.inProgress:
        return normalized.contains('progress') ||
            normalized.contains('ship') ||
            normalized.contains('ready for pickup') ||
            normalized.contains('pickup') ||
            normalized.contains('preparing') ||
            normalized.contains('processing');
    }
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isSelected ? AppColors.brandBlue : Colors.white;
    final borderColor = isSelected
        ? AppColors.brandBlue
        : const Color(0xFF888888);
    final textColor = isSelected ? Colors.white : const Color(0xFF888888);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 39.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(60.r),
          border: Border.all(color: borderColor, width: 0.8.w),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _CategoryConfig {
  const _CategoryConfig(this.key, this.fallback);

  final String key;
  final String fallback;
}

class _FilterCategoryOption {
  const _FilterCategoryOption({
    required this.labelKey,
    required this.fallback,
    required this.categoryIndex,
  });

  final String labelKey;
  final String fallback;
  final int categoryIndex;
}

class _FilterStatusOption {
  const _FilterStatusOption({
    required this.labelKey,
    required this.fallback,
    required this.filter,
  });

  final String labelKey;
  final String fallback;
  final _OrderStatusFilter filter;
}

class _FoodOrderData {
  const _FoodOrderData({
    required this.bundleName,
    required this.restaurantName,
    required this.orderId,
    required this.amountLabel,
    required this.scheduleLabel,
    required this.metaLabel,
    required this.statusLabel,
    required this.statusColor,
    required this.imageAsset,
    required this.orderNowId,
    this.typeLabel,
    this.extraTags,
  });

  final String bundleName;
  final String? typeLabel;
  final String restaurantName;
  final String orderId;
  final int orderNowId;
  final String amountLabel;
  final String scheduleLabel;
  final String metaLabel;
  final String statusLabel;
  final Color statusColor;
  final String imageAsset;
  final List<String>? extraTags;
}

class _ShoppingOngoingData {
  const _ShoppingOngoingData({
    required this.orderCode,
    required this.statusFallback,
    this.statusLocalizationKey,
    this.statusEmoji,
    required this.date,
    required this.vendorLabel,
    required this.deliveryLabel,
    required this.totalLabel,
  });

  final String orderCode;
  final String statusFallback;
  final String? statusLocalizationKey;
  final String? statusEmoji;
  final String date;
  final String vendorLabel;
  final String deliveryLabel;
  final String totalLabel;
}

class _FoodOrderCard extends StatelessWidget {
  const _FoodOrderCard({required this.data, required this.primaryButtonLabel});

  final _FoodOrderData data;
  final String primaryButtonLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDEDEDE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  data.bundleName,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
              ),
              if (data.typeLabel != null)
                Text(
                  data.typeLabel!,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11.sp,
                    color: const Color(0xFF6B6E82),
                  ),
                  textAlign: TextAlign.right,
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1.h, color: const Color(0xFFE8E8E8)),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.asset(
                  data.imageAsset,
                  width: 58.w,
                  height: 55.h,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            data.restaurantName,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF181C2E),
                            ),
                          ),
                        ),
                        Text(
                          data.orderId,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: AppColors.borderDark,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          data.amountLabel,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF181C2E),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  data.scheduleLabel.toUpperCase(),
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 10.sp,
                                    color: const Color(0xFF6B6E82),
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              _Dot(),
                              SizedBox(width: 6.w),
                              Flexible(
                                child: Text(
                                  data.metaLabel,
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 10.sp,
                                    color: const Color(0xFF6B6E82),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (data.extraTags != null &&
                        data.extraTags!.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 4.h,
                        children: data.extraTags!
                            .map(
                              (tag) => Text(
                                tag,
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 11.sp,
                                  color: const Color(0xFF6B6E82),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Text(
                data.statusLabel,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: data.statusColor,
                ),
              ),
              const Spacer(),
              _PrimaryActionButton(
                label: primaryButtonLabel,
                onTap: () => context.push(
                  '${AppRoutes.trackOrder}?orderId=${data.orderNowId}',
                ),
                width: 128.w,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroceryTrackingCard extends StatelessWidget {
  const _GroceryTrackingCard({
    required this.statusLabel,
    required this.orderCode,
    required this.date,
    required this.vendor,
    required this.items,
    required this.eta,
    required this.totalLabel,
    required this.helpLabel,
    required this.trackLabel,
  });

  final String statusLabel;
  final String orderCode;
  final String date;
  final String vendor;
  final List<String> items;
  final String eta;
  final String totalLabel;
  final String helpLabel;
  final String trackLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDEDEDE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                orderCode,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF8F8F8F),
                ),
              ),
              const Spacer(),
              Text(
                statusLabel,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFF7A22),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1.h, color: const Color(0xFFE8E8E8)),
          SizedBox(height: 12.h),
          Text(
            '📅 Date: $date',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF6D6D6D),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'ðŸª Vendor: $vendor',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF6D6D6D),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '📋 Items:',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF6D6D6D),
            ),
          ),
          SizedBox(height: 4.h),
          ...items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 4.h, left: 8.w),
              child: Text(
                item,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFF6D6D6D),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                '⏰ ETA: $eta',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFF6D6D6D),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(45.r),
                ),
                child: Text(
                  '💰 Total: $totalLabel',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _OutlinedActionButton(
                  config: _ActionButtonConfig(
                    label: helpLabel,
                    borderColor: AppColors.lightBlack,
                    textColor: AppColors.lightBlack,
                    onPressed: () => context.push(AppRoutes.messageDetail),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _PrimaryActionButton(
                  label: trackLabel,
                  onTap: () => context.push(AppRoutes.trackOrder),
                  width: 152.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShoppingOrderCard extends StatelessWidget {
  const _ShoppingOrderCard({
    required this.statusLabel,
    required this.orderCode,
    required this.date,
    required this.vendor,
    required this.scheduleLabel,
    required this.totalLabel,
    required this.primaryButtonLabel,
    required this.secondaryButtonLabel,
  });

  final String statusLabel;
  final String orderCode;
  final String date;
  final String vendor;
  final String scheduleLabel;
  final String totalLabel;
  final String primaryButtonLabel;
  final String secondaryButtonLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDEDEDE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                orderCode,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF8F8F8F),
                ),
              ),
              const Spacer(),
              Text(
                statusLabel,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: statusLabel.contains('✅')
                      ? const Color(0xFF3603AF)
                      : const Color(0xFFFF7A22),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1.h, color: const Color(0xFFE8E8E8)),
          SizedBox(height: 12.h),
          Text(
            '📅 Date: $date',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF6D6D6D),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            vendor,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF6D6D6D),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                '⏰ $scheduleLabel',
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFF6D6D6D),
                ),
              ),
              const Spacer(),
              Text(
                '💰 Total: $totalLabel',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _OutlinedActionButton(
                  config: _ActionButtonConfig(
                    label: secondaryButtonLabel,
                    borderColor: AppColors.lightBlack,
                    textColor: AppColors.lightBlack,
                    backgroundColor: Colors.white,
                    onPressed: () => context.push(AppRoutes.orderDetail),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _PrimaryActionButton(
                  label: primaryButtonLabel,
                  onTap: () => context.push(AppRoutes.trackOrder),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompletedFoodOrderCard extends StatelessWidget {
  const _CompletedFoodOrderCard({
    required this.data,
    required this.statusLabel,
    required this.rateLabel,
    required this.refundLabel,
    required this.reorderLabel,
    required this.onRate,
  });

  final _FoodOrderData data;
  final String statusLabel;
  final String rateLabel;
  final String refundLabel;
  final String reorderLabel;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    final metadataStyle = AppTypography.bodySmall.copyWith(
      fontSize: 12.sp,
      color: const Color(0xFF6B6E82),
    );

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDEDEDE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.bundleName,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 12.h),
          Divider(height: 1.h, color: const Color(0xFFE8E8E8)),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.asset(
                  data.imageAsset,
                  width: 58.w,
                  height: 55.h,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            data.restaurantName,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF181C2E),
                            ),
                          ),
                        ),
                        Text(
                          data.orderId,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: const Color(0xFF6B6E82),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Text(
                          data.amountLabel,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF181C2E),
                          ),
                        ),
                        Container(
                          width: 1.w,
                          height: 12.h,
                          margin: EdgeInsets.symmetric(horizontal: 10.w),
                          color: const Color(0xFFE4E4E4),
                        ),
                        Expanded(
                          child: Text(
                            '${data.scheduleLabel.toUpperCase()} • ${data.metaLabel}',
                            style: metadataStyle.copyWith(
                              fontSize: 11.sp,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (data.extraTags != null && data.extraTags!.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Wrap(
                          spacing: 6.w,
                          runSpacing: 4.h,
                          children: data.extraTags!
                              .map(
                                (tag) => Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF2F2F2),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    tag,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 11.sp,
                                      color: const Color(0xFF6B6E82),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Text(
                statusLabel,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: data.statusColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _OutlinedActionButton(
                  config: _ActionButtonConfig(
                    label: '👍 $rateLabel',
                    borderColor: AppColors.lightBlack,
                    textColor: AppColors.lightBlack,
                    backgroundColor: Colors.white,
                    onPressed: onRate,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _OutlinedActionButton(
                  config: _ActionButtonConfig(
                    label: refundLabel,
                    borderColor: const Color(0xFF006B20),
                    textColor: const Color(0xFF020000),
                    backgroundColor: Colors.white,
                    onPressed: () => context.push(AppRoutes.orderRefund),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _PrimaryActionButton(
                  label: reorderLabel,
                  onTap: () => context.push(AppRoutes.yourCart),
                  backgroundColor: const Color(0xFF14A66D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroceryCompletedData {
  const _GroceryCompletedData({
    required this.orderCode,
    required this.date,
    required this.vendor,
    required this.items,
    required this.totalLabel,
  });

  final String orderCode;
  final String date;
  final String vendor;
  final List<String> items;
  final String totalLabel;
}

class _GroceryCompletedCard extends StatelessWidget {
  const _GroceryCompletedCard({
    required this.data,
    required this.statusLabel,
    required this.rateLabel,
    required this.refundLabel,
    required this.reorderLabel,
    required this.onRate,
  });

  final _GroceryCompletedData data;
  final String statusLabel;
  final String rateLabel;
  final String refundLabel;
  final String reorderLabel;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDEDEDE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                data.orderCode,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF8F8F8F),
                ),
              ),
              const Spacer(),
              Text(
                statusLabel,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF088F18),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1.h, color: const Color(0xFFE8E8E8)),
          SizedBox(height: 12.h),
          _InfoRow(label: '📅 Date: ${data.date}'),
          SizedBox(height: 6.h),
          _InfoRow(label: '👤 Vendor: ${data.vendor}'),
          SizedBox(height: 10.h),
          Text(
            '📋 Items:',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 6.h),
          ...data.items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 12.w),
                  Container(
                    width: 5.w,
                    height: 5.w,
                    margin: EdgeInsets.only(top: 6.h),
                    decoration: const BoxDecoration(
                      color: Color(0xFF04A009),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 13.sp,
                        color: const Color(0xFF6D6D6D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(45.r),
              border: Border.all(color: const Color(0xFFE8E8E8)),
            ),
            child: Text(
              '💰 Total: ${data.totalLabel}',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.lightBlack,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _OutlinedActionButton(
                  config: _ActionButtonConfig(
                    label: '👍 $rateLabel',
                    borderColor: AppColors.lightBlack,
                    textColor: AppColors.lightBlack,
                    backgroundColor: Colors.white,
                    onPressed: onRate,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _OutlinedActionButton(
                  config: _ActionButtonConfig(
                    label: refundLabel,
                    borderColor: const Color(0xFF006B20),
                    textColor: const Color(0xFF020000),
                    backgroundColor: Colors.white,
                    onPressed: () => context.push(AppRoutes.orderRefund),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _PrimaryActionButton(
                  label: '🛒 $reorderLabel',
                  onTap: () => context.push(AppRoutes.yourCart),
                  backgroundColor: const Color(0xFF14A66D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.bodySmall.copyWith(
        fontSize: 13.sp,
        color: const Color(0xFF6D6D6D),
      ),
    );
  }
}

class _OrderFilterPanel extends StatelessWidget {
  const _OrderFilterPanel({
    required this.localizations,
    required this.categories,
    required this.statuses,
    required this.activeCategoryIndex,
    required this.activeStatusFilter,
    required this.onCategorySelected,
    required this.onStatusSelected,
    required this.onClearStatus,
  });

  final AppLocalizations? localizations;
  final List<_FilterCategoryOption> categories;
  final List<_FilterStatusOption> statuses;
  final int activeCategoryIndex;
  final _OrderStatusFilter? activeStatusFilter;
  final ValueChanged<int> onCategorySelected;
  final ValueChanged<_OrderStatusFilter> onStatusSelected;
  final VoidCallback onClearStatus;

  @override
  Widget build(BuildContext context) {
    final categoryTitle =
        localizations?.translate('ordersFilterByCategory') ??
        'Filter By Category';
    final statusTitle =
        localizations?.translate('ordersFilterByStatus') ?? 'Filter By Status';

    final categoryWidgets = <Widget>[];
    for (var i = 0; i < categories.length; i++) {
      final option = categories[i];
      final label =
          localizations?.translate(option.labelKey) ?? option.fallback;
      final isActive = option.categoryIndex == activeCategoryIndex;
      categoryWidgets.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onCategorySelected(option.categoryIndex),
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: AppColors.brandRed,
              decoration: isActive
                  ? TextDecoration.underline
                  : TextDecoration.none,
              decorationColor: AppColors.brandRed,
              decorationThickness: 1.5,
            ),
          ),
        ),
      );
      if (i != categories.length - 1) {
        categoryWidgets.add(SizedBox(height: 11.h));
      }
    }

    final statusWidgets = <Widget>[];
    for (var i = 0; i < statuses.length; i++) {
      final option = statuses[i];
      final label =
          localizations?.translate(option.labelKey) ?? option.fallback;
      final isActive = option.filter == activeStatusFilter;
      statusWidgets.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () =>
              isActive ? onClearStatus() : onStatusSelected(option.filter),
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: AppColors.brandRed,
              decoration: isActive
                  ? TextDecoration.underline
                  : TextDecoration.none,
              decorationColor: AppColors.brandRed,
              decorationThickness: 1.5,
            ),
          ),
        ),
      );
      if (i != statuses.length - 1) {
        statusWidgets.add(SizedBox(height: 8.h));
      }
    }

    return Container(
      width: 196.w,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            categoryTitle,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 13.h),
          ...categoryWidgets,
          SizedBox(height: 16.h),
          Text(
            statusTitle,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 8.h),
          ...statusWidgets,
        ],
      ),
    );
  }
}

Future<void> _showOrderRatingDialog(
  BuildContext context, {
  required String orderId,
}) async {
  final l10n = AppLocalizations.of(context);
  final orderLabelTemplate =
      l10n?.translate('orderRatingOrderLabel') ?? 'Order {orderId}';
  final orderLabel = orderLabelTemplate.replaceAll('{orderId}', orderId);
  final questionLabel =
      l10n?.translate('orderRatingQuestion') ??
      'How was your order experience?';
  final reviewLabel =
      l10n?.translate('orderRatingReviewLabel') ?? 'Write a quick review';
  final reviewOptional =
      l10n?.translate('orderRatingReviewOptional') ?? '(optional)';
  final placeholder = l10n?.translate('orderRatingPlaceholder') ?? 'Write here';
  final title = l10n?.translate('orderRatingTitle') ?? 'Rate Your Order';
  final submitLabel = l10n?.translate('orderRatingSubmit') ?? 'Submit Rating';

  final reviewController = TextEditingController();
  int rating = 0;

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          return Dialog(
            insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  const Divider(color: Color(0xFFDBDBDB), height: 1),
                  SizedBox(height: 16.h),
                  Text(
                    orderLabel,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: const Color(0xFF8F8F8F),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    questionLabel,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandRed,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(5, (index) {
                      final isFilled = index < rating;
                      return IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        iconSize: 26.w,
                        onPressed: () {
                          setState(() {
                            rating = index + 1;
                          });
                        },
                        icon: Icon(
                          Icons.star,
                          color: isFilled
                              ? const Color(0xFFFFB400)
                              : const Color(0xFFD9D9D9),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 18.h),
                  RichText(
                    text: TextSpan(
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRed,
                      ),
                      children: [
                        TextSpan(text: reviewLabel),
                        TextSpan(
                          text: ' ',
                          style: TextStyle(color: AppColors.brandRed),
                        ),
                        TextSpan(
                          text: reviewOptional,
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                            color: AppColors.brandRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECECEC),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    child: AppTextField(
                      controller: reviewController,
                      hintText: placeholder,
                      maxLines: 4,
                      fillColor: Colors.transparent,
                      borderColor: Colors.transparent,
                      focusedBorderColor: Colors.transparent,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    height: 44.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        submitLabel,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  reviewController.dispose();
}

class _ActionButtonConfig {
  const _ActionButtonConfig({
    required this.label,
    required this.borderColor,
    this.textColor,
    this.backgroundColor,
    this.onPressed,
  });

  final String label;
  final Color borderColor;
  final Color? textColor;
  final Color? backgroundColor;
  final VoidCallback? onPressed;
}

class _OutlinedActionButton extends StatelessWidget {
  const _OutlinedActionButton({required this.config});

  final _ActionButtonConfig config;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 41.h,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: config.borderColor, width: 1.w),
          backgroundColor: config.backgroundColor ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        onPressed: config.onPressed ?? () {},
        child: Text(
          config.label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: config.textColor ?? AppColors.lightBlack,
          ),
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.onTap,
    this.width,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback onTap;
  final double? width;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 41.h,
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: backgroundColor ?? AppColors.brandBlue,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        title,
        style: AppTypography.h3.copyWith(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.lightBlack,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4.w,
      height: 4.w,
      decoration: const BoxDecoration(
        color: Color(0xFF6B6E82),
        shape: BoxShape.circle,
      ),
    );
  }
}
