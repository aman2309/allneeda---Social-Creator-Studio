import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/messaging/messages_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/orders/orders_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/promotions/promotion_page.dart';

import 'package:mr_amani_customer_app/core/widgets/bottom_nav_bar.dart';
import 'pro_biz_page.dart';
import 'services_dashboard_page.dart';

/// Main navigation page with bottom navigation bar
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  late int _currentIndex = _clampIndex(widget.initialIndex);
  final GlobalKey _servicesDashboardKey = GlobalKey();
  final GlobalKey _ordersPageKey = GlobalKey();
  final Set<int> _initializedPages = {};

  late final List<Widget> _pages = [
    ServicesDashboardPage(key: _servicesDashboardKey),
    const MessagesPage(),
    const ProBizPage(),
    OrdersPage(key: _ordersPageKey),
    const PromotionPage(),
  ];

  @override
  void initState() {
    super.initState();
    _initializePage(_currentIndex);
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _initializePage(index);
  }

  int _clampIndex(int index) {
    if (index < 0) return 0;
    if (index >= _pages.length) return _pages.length - 1;
    return index;
  }

  void _initializePage(int pageIndex) {
    if (_initializedPages.contains(pageIndex)) return;
    _initializedPages.add(pageIndex);

    if (pageIndex == 0) {
      (_servicesDashboardKey.currentState as dynamic)?.loadPageData();
    } else if (pageIndex == 3) {
      // OrdersPage is at index 3
      (_ordersPageKey.currentState as dynamic)?.loadPageData();
    }
  }

  @override
  void didUpdateWidget(covariant MainNavigationPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      final newIndex = _clampIndex(widget.initialIndex);
      if (newIndex != _currentIndex) {
        setState(() {
          _currentIndex = newIndex;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

