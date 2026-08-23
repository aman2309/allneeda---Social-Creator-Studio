import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/friend_requests/presentation/providers/friend_request_provider.dart';
import '../../features/user_profile/domain/entities/user_profile.dart';
import '../constants/app_constants.dart';
import '../navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import '../utils/app_snackbar.dart';
import 'qr_scan_payload_parser.dart';

/// Opens [UserProfilePage] after a successful QR scan.
class QrScanNavigation {
  QrScanNavigation._();

  static String profileShareLinkForUserId(int userId) {
    return AppConstants.buildUserProfileShareLink(userId);
  }

  static String profileShareLinkAllneedaScheme(int userId) {
    return 'allneeda://profile/$userId';
  }

  /// Parses [rawPayload], then replaces the current route with the user profile.
  static Future<void> openScannedUserProfile(
    BuildContext context, {
    required String rawPayload,
  }) async {
    final userId = QrScanPayloadParser.parseUserId(rawPayload);
    if (userId == null || userId.isEmpty) {
      if (context.mounted) {
        AppSnackbar.showError('Invalid QR code', context: context);
      }
      return;
    }

    final extra = await _buildProfileExtra(context, routeUserId: userId);
    if (!context.mounted) return;

    context.pushReplacement(AppRoutes.socialUserProfile, extra: extra);
  }

  static Future<Map<String, dynamic>> _buildProfileExtra(
    BuildContext context, {
    required String routeUserId,
  }) async {
    final profileProvider = context.read<ProfileProvider>();
    final authProfile = profileProvider.userProfile;
    final isOwnProfile = _isOwnProfile(authProfile, routeUserId);

    var isFollowed = false;
    if (!isOwnProfile) {
      final friendProvider = context.read<FriendRequestProvider>();
      if (friendProvider.friends.isEmpty && !friendProvider.isLoadingFriends) {
        await friendProvider.loadFriends();
      }
      if (context.mounted) {
        isFollowed = _isAlreadyFriend(friendProvider, routeUserId);
      }
    }

    return {
      'userId': routeUserId,
      'userName': '',
      'userAvatar': '',
      'isFollowed': isFollowed,
      'isOwnProfile': isOwnProfile,
    };
  }

  static bool _isOwnProfile(UserProfile? auth, String routeUserId) {
    if (auth == null) return false;
    final id = routeUserId.trim();
    if (id.isEmpty) return false;
    if (id == auth.userId.toString()) return true;
    if (id == auth.id.trim()) return true;
    return false;
  }

  static bool _isAlreadyFriend(
    FriendRequestProvider friendProvider,
    String routeUserId,
  ) {
    final id = routeUserId.trim();
    final numeric = int.tryParse(id);

    for (final friend in friendProvider.friends) {
      if (friend.userMongoId == id || friend.id == id) return true;
      if (numeric != null && friend.userId == numeric) return true;
      if (friend.userId.toString() == id) return true;
    }
    return false;
  }
}
