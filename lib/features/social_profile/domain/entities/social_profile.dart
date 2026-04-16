/// Single profile info block for create payload (`ProfileInfo` array).
class ProfileInfoEntry {
  const ProfileInfoEntry({
    required this.title,
    required this.description,
    this.emoji,
  });

  final String title;
  final String description;
  final String? emoji;
}

/// One profile/page row from `ProfilePage/getAll`.
class ProfilePageItem {
  const ProfilePageItem({
    required this.mongoId,
    required this.userId,
    required this.pageType,
    required this.name,
    required this.status,
    required this.profilePageId,
    this.profileImage,
    this.categoryId,
    this.createdAt,
  });

  final String mongoId;
  final int userId;
  final String pageType;
  final String name;
  final bool status;
  final int profilePageId;
  final String? profileImage;
  final int? categoryId;
  final DateTime? createdAt;
}

/// Paginated result for getAll profile pages.
class ProfilePageListResult {
  const ProfilePageListResult({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  final List<ProfilePageItem> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;
}

/// Social profile entity for creating a profile
class SocialProfile {
  const SocialProfile({
    required this.userId,
    required this.pageType,
    required this.name,
    required this.status,
    this.profileImage,
    this.profileInfo = const [],
    this.categoryId,
    this.pageCoverImage,
    this.inviteFriendsIds = const [],
    this.pageNotification,
    this.marketingPromotionalEmails,
  });

  final int userId;
  final String pageType; // "Personal" or "Professional"
  final String? profileImage; // URL of the profile image
  final String name;
  final bool status;
  final List<ProfileInfoEntry> profileInfo;
  final int? categoryId;
  final String? pageCoverImage;
  final List<int> inviteFriendsIds;
  final bool? pageNotification;
  final bool? marketingPromotionalEmails;
}

/// Social profile creation response entity
class SocialProfileResponse {
  const SocialProfileResponse({
    required this.success,
    this.message,
    this.data,
  });

  final bool success;
  final String? message;
  final Map<String, dynamic>? data;
}

