class ReferralEarningHistoryResponse {
  final bool success;
  final String message;
  final List<ReferralEarningHistoryModel> data;
  final ReferralEarningPagination pagination;
  final String timestamp;

  const ReferralEarningHistoryResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    required this.timestamp,
  });

  factory ReferralEarningHistoryResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    final data = json['data'];

    return ReferralEarningHistoryResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: data is List
          ? data
          .whereType<Map<String, dynamic>>()
          .map(
        ReferralEarningHistoryModel.fromJson,
      )
          .toList()
          : const [],
      pagination: ReferralEarningPagination.fromJson(
        json['pagination'] is Map
            ? Map<String, dynamic>.from(
          json['pagination'] as Map,
        )
            : <String, dynamic>{},
      ),
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}


class ReferralEarningHistoryModel {
  final String id;
  final int walletTransactionId;
  final String type;
  final String title;
  final String status;
  final double amount;
  final String currency;
  final ReferralFriendModel? friend;
  final DateTime? createdAt;

  const ReferralEarningHistoryModel({
    required this.id,
    required this.walletTransactionId,
    required this.type,
    required this.title,
    required this.status,
    required this.amount,
    required this.currency,
    required this.friend,
    required this.createdAt,
  });

  factory ReferralEarningHistoryModel.fromJson(
      Map<String, dynamic> json,
      ) {
    ReferralFriendModel? friend;

    final rawFriend = json['friend'];

    if (rawFriend is Map) {
      friend = ReferralFriendModel.fromJson(
        Map<String, dynamic>.from(rawFriend),
      );
    }

    DateTime? createdAt;

    final rawCreatedAt = json['created_at'];

    if (rawCreatedAt != null) {
      createdAt = DateTime.tryParse(
        rawCreatedAt.toString(),
      );
    }

    return ReferralEarningHistoryModel(
      id: json['_id']?.toString() ?? '',
      walletTransactionId:
      _toInt(json['walletTransaction_id']),
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      amount: _toDouble(json['amount']),
      currency: json['currency']?.toString() ?? 'USD',
      friend: friend,
      createdAt: createdAt,
    );
  }

  bool get isReferral => type == 'referral';

  bool get isMilestone => type == 'milestone';

  String get displayTitle {
    if (friend != null &&
        friend!.name.trim().isNotEmpty) {
      return friend!.name;
    }

    return title;
  }

  String get formattedAmount {
    final symbol =
    currency.toUpperCase() == 'USD'
        ? '\$'
        : currency;

    return '+$symbol${amount.toStringAsFixed(0)}';
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value?.toString() ?? '',
    ) ??
        0.0;
  }
}


class ReferralFriendModel {
  final int userId;
  final String name;
  final String image;

  const ReferralFriendModel({
    required this.userId,
    required this.name,
    required this.image,
  });

  factory ReferralFriendModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralFriendModel(
      userId: _toInt(json['user_id']),
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }
}


class ReferralEarningPagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  const ReferralEarningPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory ReferralEarningPagination.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralEarningPagination(
      currentPage: _toInt(
        json['currentPage'],
      ),
      totalPages: _toInt(
        json['totalPages'],
      ),
      totalItems: _toInt(
        json['totalItems'],
      ),
      itemsPerPage: _toInt(
        json['itemsPerPage'],
      ),
      hasNextPage:
      json['hasNextPage'] == true,
      hasPrevPage:
      json['hasPrevPage'] == true,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }
}