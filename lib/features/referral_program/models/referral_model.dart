class ReferralRewardsModel {
  final double walletBalance;
  final String currency;
  final int friendsJoined;
  final double pending;
  final double withdrawn;
  final double totalEarned;
  final ReferralThisMonthModel thisMonth;

  const ReferralRewardsModel({
    required this.walletBalance,
    required this.currency,
    required this.friendsJoined,
    required this.pending,
    required this.withdrawn,
    required this.totalEarned,
    required this.thisMonth,
  });

  factory ReferralRewardsModel.fromJson(Map<String, dynamic> json) {
    return ReferralRewardsModel(
      walletBalance: _toDouble(json['walletBalance']),
      currency: json['currency']?.toString() ?? 'USD',
      friendsJoined: _toInt(json['friendsJoined']),
      pending: _toDouble(json['pending']),
      withdrawn: _toDouble(json['withdrawn']),
      totalEarned: _toDouble(json['totalEarned']),
      thisMonth: ReferralThisMonthModel.fromJson(
        json['thisMonth'] is Map
            ? Map<String, dynamic>.from(json['thisMonth'])
            : <String, dynamic>{},
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }
}

class ReferralThisMonthModel {
  final double earned;
  final int joined;
  final double withdrawn;

  const ReferralThisMonthModel({
    required this.earned,
    required this.joined,
    required this.withdrawn,
  });

  factory ReferralThisMonthModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralThisMonthModel(
      earned: _toDouble(json['earned']),
      joined: _toInt(json['joined']),
      withdrawn: _toDouble(json['withdrawn']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }
}

class ReferralCodeModel {
  final ReferralUserModel? user;
  final String referralCode;
  final String shareLink;
  final String deepLink;
  final String shareTitle;
  final String shareMessage;
  final ReferralStatsModel stats;

  const ReferralCodeModel({
    required this.user,
    required this.referralCode,
    required this.shareLink,
    required this.deepLink,
    required this.shareTitle,
    required this.shareMessage,
    required this.stats,
  });

  factory ReferralCodeModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralCodeModel(
      user: json['user'] is Map
          ? ReferralUserModel.fromJson(
        Map<String, dynamic>.from(json['user']),
      )
          : null,
      referralCode: json['referralCode']?.toString() ?? '',
      shareLink: json['shareLink']?.toString() ?? '',
      deepLink: json['deepLink']?.toString() ?? '',
      shareTitle: json['shareTitle']?.toString() ?? 'Refer a Friend',
      shareMessage: json['shareMessage']?.toString() ?? '',
      stats: ReferralStatsModel.fromJson(
        json['stats'] is Map
            ? Map<String, dynamic>.from(json['stats'])
            : <String, dynamic>{},
      ),
    );
  }
}

class ReferralUserModel {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String profilePic;

  const ReferralUserModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.profilePic,
  });

  factory ReferralUserModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralUserModel(
      id: json['_id']?.toString() ?? '',
      userId: _toInt(json['user_id']),
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      profilePic: json['profilePic']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }
}

class ReferralStatsModel {
  final int totalReferred;
  final int activeReferrals;
  final int earnedReferrals;

  const ReferralStatsModel({
    required this.totalReferred,
    required this.activeReferrals,
    required this.earnedReferrals,
  });

  factory ReferralStatsModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ReferralStatsModel(
      totalReferred: _toInt(json['totalReferred']),
      activeReferrals: _toInt(json['activeReferrals']),
      earnedReferrals: _toInt(json['earnedReferrals']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }
}