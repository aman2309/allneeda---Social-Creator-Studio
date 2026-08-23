import 'package:flutter/foundation.dart';
import '../../navigation/app_routes.dart';

/// Provider for managing services drawer selection state
class ServicesDrawerProvider extends ChangeNotifier {
  ServicesDrawerProvider();

  String? _selectedRoute;

  /// Get the currently selected route
  String? get selectedRoute => _selectedRoute;

  /// Check if a route is active
  bool isRouteActive(String route) {
    return _selectedRoute == route;
  }

  /// Check if main navigation with specific index is active
  bool isMainNavigationWithIndex(int index) {
    // For index 3 (Orders tab), check if orders route is selected
    if (index == 3) {
      return _selectedRoute == AppRoutes.orders;
    }
    return false;
  }

  /// Set the selected route
  void setSelectedRoute(String? route) {
    if (_selectedRoute != route) {
      _selectedRoute = route;
      notifyListeners();
    }
  }

  /// Update selection based on current route
  void updateSelectionFromRoute(
    String currentLocation,
    Map<String, String> queryParams,
  ) {
    String? newSelection;

    // Check main navigation with index
    if (currentLocation == AppRoutes.mainNavigation) {
      final currentIndex = int.tryParse(queryParams['index'] ?? '') ?? 0;
      if (currentIndex == 3) {
        // Orders tab
        newSelection = AppRoutes.orders;
      }
    }

    // Check exact route matches and nested routes
    if (newSelection == null) {
      // Orders - check exact match or nested routes
      if (currentLocation == AppRoutes.orders ||
          (currentLocation.startsWith('${AppRoutes.orders}/') &&
              currentLocation.length > AppRoutes.orders.length)) {
        newSelection = AppRoutes.orders;
      }
      // Payment Methods - check exact match or related routes
      else if (currentLocation == AppRoutes.paymentMethods ||
          currentLocation == AppRoutes.addCard ||
          currentLocation == AppRoutes.ecommerceAddCard) {
        newSelection = AppRoutes.paymentMethods;
      }
      // Food Truck Bookings - check exact match or nested routes
      else if (currentLocation == AppRoutes.foodTruckBookings ||
          (currentLocation.startsWith('${AppRoutes.foodTruckBookings}/') &&
              currentLocation.length > AppRoutes.foodTruckBookings.length)) {
        newSelection = AppRoutes.foodTruckBookings;
      }
      // Saved Addresses - check exact match or add address
      else if (currentLocation == AppRoutes.savedAddresses ||
          currentLocation == AppRoutes.addAddress) {
        newSelection = AppRoutes.savedAddresses;
      }
      // Offers & Coupons - check exact match or nested routes
      else if (currentLocation == AppRoutes.offersCoupons ||
          (currentLocation.startsWith('${AppRoutes.offersCoupons}/') &&
              currentLocation.length > AppRoutes.offersCoupons.length)) {
        newSelection = AppRoutes.offersCoupons;
      }
      // Favorites - check exact match or nested routes
      else if (currentLocation == AppRoutes.favorites ||
          (currentLocation.startsWith('${AppRoutes.favorites}/') &&
              currentLocation.length > AppRoutes.favorites.length)) {
        newSelection = AppRoutes.favorites;
      }
      // Invite & Refer - check exact match or send to
      else if (currentLocation == AppRoutes.inviteRefer ||
          currentLocation == AppRoutes.inviteSendTo) {
        newSelection = AppRoutes.inviteRefer;
      }
      // Help & Support - check exact match or related routes
      else if (currentLocation == AppRoutes.helpSupport ||
          currentLocation == AppRoutes.contactSupport ||
          currentLocation == AppRoutes.chatSupport ||
          currentLocation == AppRoutes.reportIssue ||
          currentLocation == AppRoutes.servicesContact) {
        newSelection = AppRoutes.helpSupport;
      }
      // FAQs - check exact match or detail
      else if (currentLocation == AppRoutes.faq ||
          currentLocation == AppRoutes.faqDetail) {
        newSelection = AppRoutes.faq;
      }
      // Feedback - check exact match or nested routes
      else if (currentLocation == AppRoutes.feedback ||
          (currentLocation.startsWith('${AppRoutes.feedback}/') &&
              currentLocation.length > AppRoutes.feedback.length)) {
        newSelection = AppRoutes.feedback;
      }
    }

    setSelectedRoute(newSelection);
  }

  /// Clear selection
  void clearSelection() {
    setSelectedRoute(null);
  }
}
