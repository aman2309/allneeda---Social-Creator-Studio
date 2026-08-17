class ReferralLeaderboardUser {
  final int rank;
  final int userId;
  final String name;
  final String image;
  final int friendsCount;
  final double totalEarned;

  const ReferralLeaderboardUser({
    required this.rank,
    required this.userId,
    required this.name,
    required this.image,
    required this.friendsCount,
    required this.totalEarned,
  });

  factory ReferralLeaderboardUser.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralLeaderboardUser(
      rank: _toInt(json['rank']),
      userId: _toInt(
        json['user_id'] ?? json['userId'],
      ),
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      friendsCount: _toInt(
        json['friendsCount'] ?? json['friends_count'],
      ),
      totalEarned: _toDouble(
        json['totalEarned'] ?? json['total_earned'],
      ),
    );
  }

  ReferralLeaderboardUser copyWith({
    int? rank,
    int? userId,
    String? name,
    String? image,
    int? friendsCount,
    double? totalEarned,
  }) {
    return ReferralLeaderboardUser(
      rank: rank ?? this.rank,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      image: image ?? this.image,
      friendsCount: friendsCount ?? this.friendsCount,
      totalEarned: totalEarned ?? this.totalEarned,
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


// ============================================================
// MY RANK
// ============================================================

class ReferralLeaderboardMe {
  final int? rank;
  final int userId;
  final int friendsCount;
  final double totalEarned;

  const ReferralLeaderboardMe({
    required this.rank,
    required this.userId,
    required this.friendsCount,
    required this.totalEarned,
  });

  factory ReferralLeaderboardMe.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralLeaderboardMe(
      rank: _parseNullableInt(
        json['rank'],
      ),
      userId: _toInt(
        json['user_id'] ?? json['userId'],
      ),
      friendsCount: _toInt(
        json['friendsCount'] ?? json['friends_count'],
      ),
      totalEarned: _toDouble(
        json['totalEarned'] ?? json['total_earned'],
      ),
    );
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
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


// ============================================================
// PAGINATION
// ============================================================

class ReferralLeaderboardPagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  const ReferralLeaderboardPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory ReferralLeaderboardPagination.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralLeaderboardPagination(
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


// ============================================================
// RESPONSE
// ============================================================

class ReferralLeaderboardResponse {
  final List<ReferralLeaderboardUser> leaderboard;
  final ReferralLeaderboardMe me;
  final ReferralLeaderboardPagination pagination;

  const ReferralLeaderboardResponse({
    required this.leaderboard,
    required this.me,
    required this.pagination,
  });

  factory ReferralLeaderboardResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    final dynamic data = json['data'];

    if (data is! Map) {
      throw Exception(
        'Invalid referral leaderboard data',
      );
    }

    final Map<String, dynamic> dataMap =
    Map<String, dynamic>.from(data);

    final dynamic leaderboardData =
    dataMap['leaderboard'];

    final List<ReferralLeaderboardUser>
    leaderboard = [];

    if (leaderboardData is List) {
      for (final item in leaderboardData) {
        if (item is Map) {
          leaderboard.add(
            ReferralLeaderboardUser.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    final dynamic meData =
    dataMap['me'];

    if (meData is! Map) {
      throw Exception(
        'Invalid referral leaderboard me data',
      );
    }

    final dynamic paginationData =
    json['pagination'];

    final ReferralLeaderboardPagination
    pagination;

    if (paginationData is Map) {
      pagination =
          ReferralLeaderboardPagination.fromJson(
            Map<String, dynamic>.from(
              paginationData,
            ),
          );
    } else {
      pagination =
      const ReferralLeaderboardPagination(
        currentPage: 1,
        totalPages: 1,
        totalItems: 0,
        itemsPerPage: 10,
        hasNextPage: false,
        hasPrevPage: false,
      );
    }

    return ReferralLeaderboardResponse(
      leaderboard: leaderboard,
      me: ReferralLeaderboardMe.fromJson(
        Map<String, dynamic>.from(meData),
      ),
      pagination: pagination,
    );
  }
}