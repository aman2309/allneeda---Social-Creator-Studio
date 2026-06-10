import 'package:flutter/material.dart';

/// Global route observer for tracking route changes across the app.
/// Used for pausing/resuming media playback when navigating between routes.
final RouteObserver<PageRoute> appRouteObserver = RouteObserver<PageRoute>();
