import 'package:flutter/foundation.dart';

import 'package:mr_amani_customer_app/core/utils/profile_content_cache.dart';

/// Signals that the signed-in user's profile grid should reload (e.g. after creating a post).
class ProfileGridRefreshNotifier extends ChangeNotifier {
  ProfileGridRefreshNotifier._();

  static final ProfileGridRefreshNotifier instance =
      ProfileGridRefreshNotifier._();

  void requestRefresh() {
    ProfileContentCache.clear();
    notifyListeners();
  }
}
