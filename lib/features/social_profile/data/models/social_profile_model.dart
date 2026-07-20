import '../../domain/entities/social_profile.dart';

/// Social profile model
class SocialProfileModel extends SocialProfile {
  const SocialProfileModel({
    required super.userId,
    required super.pageType,
    required super.name,
    required super.status,
    super.profileImage,
    super.profileInfo = const [],
    super.categoryId,
    super.pageCoverImage,
    super.inviteFriendsIds = const [],
    super.pageNotification,
    super.marketingPromotionalEmails,
  });

  factory SocialProfileModel.fromJson(Map<String, dynamic> json) {
    return SocialProfileModel(
      userId: json['user_id'] as int,
      pageType: json['PageType'] as String,
      profileImage: json['ProfileImage'] as String?,
      name: json['Name'] as String,
      status: json['Status'] as bool? ?? true,
      profileInfo: _parseProfileInfo(json['ProfileInfo']),
      categoryId: json['Category_id'] as int?,
      pageCoverImage: json['pageCover_image'] as String?,
      inviteFriendsIds: _parseIntList(json['inviteFriends_id']),
      pageNotification: json['PageNotification'] as bool?,
      marketingPromotionalEmails: json['MarketingPromotionalEmails'] as bool?,
    );
  }

  static List<ProfileInfoEntry> _parseProfileInfo(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(
          (e) => ProfileInfoEntry(
            title: e['Title'] as String? ?? '',
            description: e['Description'] as String? ?? '',
            emoji: e['Emozi'] as String?,
          ),
        )
        .toList();
  }

  static List<int> _parseIntList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e is int ? e : int.tryParse(e.toString()))
        .whereType<int>()
        .toList();
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'user_id': userId,
      'PageType': pageType,
      'Name': name,
      'Status': status,
    };
    if (profileImage != null && profileImage!.isNotEmpty) {
      map['ProfileImage'] = profileImage;
    }
    if (profileInfo.isNotEmpty) {
      map['ProfileInfo'] = profileInfo
          .map(
            (e) => <String, dynamic>{
              'Title': e.title,
              'Description': e.description,
              if (e.emoji != null && e.emoji!.isNotEmpty) 'Emozi': e.emoji,
            },
          )
          .toList();
    }
    if (categoryId != null) {
      map['Category_id'] = categoryId;
    }
    if (pageCoverImage != null && pageCoverImage!.isNotEmpty) {
      map['pageCover_image'] = pageCoverImage;
    }
    if (inviteFriendsIds.isNotEmpty) {
      map['inviteFriends_id'] = inviteFriendsIds;
    }
    if (pageNotification != null) {
      map['PageNotification'] = pageNotification;
    }
    if (marketingPromotionalEmails != null) {
      map['MarketingPromotionalEmails'] = marketingPromotionalEmails;
    }
    return map;
  }
}

/// Social profile response model
class SocialProfileResponseModel extends SocialProfileResponse {
  const SocialProfileResponseModel({
    required super.success,
    super.message,
    super.data,
  });

  factory SocialProfileResponseModel.fromJson(Map<String, dynamic> json) {
    return SocialProfileResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null) 'data': data,
    };
  }
}

/// Model for one row in getAll response.
class ProfilePageItemModel extends ProfilePageItem {
  const ProfilePageItemModel({
    required super.mongoId,
    required super.userId,
    required super.pageType,
    required super.name,
    required super.status,
    required super.profilePageId,
    super.profileImage,
    super.categoryId,
    super.createdAt,
  });

  factory ProfilePageItemModel.fromJson(Map<String, dynamic> json) {
    DateTime? createdAt;
    final raw = json['created_at'];
    if (raw is String) {
      createdAt = DateTime.tryParse(raw);
    }
    return ProfilePageItemModel(
      mongoId: json['_id'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      pageType: json['PageType'] as String? ?? 'Personal',
      name: json['Name'] as String? ?? '',
      status: json['Status'] as bool? ?? true,
      profilePageId: json['ProfilePage_id'] as int? ?? 0,
      profileImage: json['ProfileImage'] as String?,
      categoryId: json['Category_id'] as int?,
      createdAt: createdAt,
    );
  }
}

class ProfilePageListResultModel extends ProfilePageListResult {
  const ProfilePageListResultModel({
    required super.items,
    required super.currentPage,
    required super.totalPages,
    required super.totalItems,
    required super.itemsPerPage,
    required super.hasNextPage,
    required super.hasPrevPage,
  });

  factory ProfilePageListResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final list = data is List
        ? data
              .whereType<Map<String, dynamic>>()
              .map(ProfilePageItemModel.fromJson)
              .toList()
        : <ProfilePageItemModel>[];

    final pagination = json['pagination'];
    if (pagination is Map<String, dynamic>) {
      return ProfilePageListResultModel(
        items: list,
        currentPage: pagination['currentPage'] as int? ?? 1,
        totalPages: pagination['totalPages'] as int? ?? 1,
        totalItems: pagination['totalItems'] as int? ?? list.length,
        itemsPerPage: pagination['itemsPerPage'] as int? ?? 10,
        hasNextPage: pagination['hasNextPage'] as bool? ?? false,
        hasPrevPage: pagination['hasPrevPage'] as bool? ?? false,
      );
    }

    return ProfilePageListResultModel(
      items: list,
      currentPage: 1,
      totalPages: 1,
      totalItems: list.length,
      itemsPerPage: list.length,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }
}
