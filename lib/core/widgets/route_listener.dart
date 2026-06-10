import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../presentation/providers/services_drawer_provider.dart';

/// Widget that listens to route changes and updates the drawer selection
class RouteListener extends StatefulWidget {
  const RouteListener({super.key, required this.child});

  final Widget child;

  @override
  State<RouteListener> createState() => _RouteListenerState();
}

class _RouteListenerState extends State<RouteListener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupRouteListener();
    });
  }

  void _setupRouteListener() {
    try {
      final router = GoRouter.of(context);
      // Add listener to router delegate to detect route changes
      router.routerDelegate.addListener(_onRouteChanged);
      _updateDrawerSelection();
    } catch (e) {
      // If route detection fails, ignore
    }
  }

  void _onRouteChanged() {
    _updateDrawerSelection();
  }

  void _updateDrawerSelection() {
    try {
      final router = GoRouter.of(context);
      final currentLocation =
          router.routerDelegate.currentConfiguration.uri.path;
      final queryParams =
          router.routerDelegate.currentConfiguration.uri.queryParameters;

      final provider = context.read<ServicesDrawerProvider>();
      provider.updateSelectionFromRoute(currentLocation, queryParams);
    } catch (e) {
      // If route detection fails, ignore
    }
  }

  @override
  void dispose() {
    try {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.routerDelegate.removeListener(_onRouteChanged);
      }
    } catch (e) {
      // Ignore errors during dispose
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

