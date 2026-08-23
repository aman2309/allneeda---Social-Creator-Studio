import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_earning_history_model.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_faq_model.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_leaderboard_model.dart';

import '../models/referral_model.dart';

class ReferralRepository {
  ReferralRepository(this._dio);

  final Dio _dio;

  /// =========================================================
  /// Get referral rewards
  /// =========================================================

  Future<ReferralRewardsModel> getReferralRewards() async {
    final response = await _dio.get(ApiEndpoints.referralRewards);

    final dynamic data = response.data['data'];

    if (data is! Map) {
      throw Exception('Invalid referral rewards response');
    }

    return ReferralRewardsModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// =========================================================
  /// Get referral code / share link
  /// =========================================================

  Future<ReferralCodeModel> getReferralCode() async {
    final response = await _dio.get(ApiEndpoints.referralMyCode);

    final dynamic data = response.data['data'];

    if (data is! Map) {
      throw Exception('Invalid referral code response');
    }

    return ReferralCodeModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// =========================================================
  /// Referral FAQ
  /// =========================================================

  Future<ReferralFaqResponse> getReferralFaq() async {
    final response = await _dio.get(
      ApiEndpoints.referralFaqScreen,
      queryParameters: {'category': 'referral'},
    );

    final dynamic responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid referral FAQ response');
    }

    final Map<String, dynamic> json = Map<String, dynamic>.from(responseData);

    if (json['success'] != true) {
      throw Exception(
        json['message']?.toString() ?? 'Unable to load referral FAQ',
      );
    }

    return ReferralFaqResponse.fromJson(json);
  }

  /// =========================================================
  /// Get earning history
  /// =========================================================

  Future<ReferralEarningHistoryResponse> getEarningHistory({
    required String period,
    required int page,
    int limit = 10,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.referralEarningHistory,
      queryParameters: {'period': period, 'page': page, 'limit': limit},
    );

    final dynamic responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid earning history response');
    }

    final Map<String, dynamic> json = Map<String, dynamic>.from(responseData);

    if (json['success'] != true) {
      throw Exception(
        json['message']?.toString() ?? 'Unable to load earning history',
      );
    }

    return ReferralEarningHistoryResponse.fromJson(json);
  }

  /// =========================================================
  /// Get referral leaderboard
  /// =========================================================

  // Future<ReferralLeaderboardResponse>
  // getReferralLeaderboard({
  //   required String period,
  //   required int page,
  //   int limit = 10,
  // }) async {
  //   final response = await _dio.get(
  //     ApiEndpoints.referralLeaderboard,
  //     queryParameters: {
  //       'period': period,
  //       'page': page,
  //       'limit': limit,
  //     },
  //   );
  //
  //   final dynamic responseData =
  //       response.data;
  //
  //   if (responseData is! Map) {
  //     throw Exception(
  //       'Invalid referral leaderboard response',
  //     );
  //   }
  //
  //   final Map<String, dynamic> json =
  //   Map<String, dynamic>.from(
  //     responseData,
  //   );
  //
  //   if (json['success'] != true) {
  //     throw Exception(
  //       json['message']?.toString() ??
  //           'Unable to load referral leaderboard',
  //     );
  //   }
  //
  //   return ReferralLeaderboardResponse.fromJson(
  //     json,
  //   );
  // }

  /// =========================================================
  /// Get referral leaderboard
  /// =========================================================

  Future<ReferralLeaderboardResponse> getReferralLeaderboard({
    required String period,
    required int page,
    int limit = 10,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.referralLeaderboard,
      queryParameters: {'period': period, 'page': page, 'limit': limit},
    );

    final dynamic responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid referral leaderboard response');
    }

    final Map<String, dynamic> json = Map<String, dynamic>.from(responseData);

    if (json['success'] != true) {
      throw Exception(
        json['message']?.toString() ?? 'Unable to load referral leaderboard',
      );
    }

    final result = ReferralLeaderboardResponse.fromJson(json);

    // =========================================================
    // TEMPORARY UI TESTING
    //
    // Backend currently returns an empty leaderboard.
    // Once real leaderboard data starts coming,
    // this automatically uses the real API response.
    // =========================================================

    if (result.leaderboard.isEmpty) {
      return _dummyReferralLeaderboard();
    }

    return result;
  }

  /// =========================================================
  /// Load complete referral data
  /// =========================================================

  Future<ReferralData> getReferralData() async {
    final results = await Future.wait([
      getReferralRewards(),
      getReferralCode(),
    ]);

    return ReferralData(
      rewards: results[0] as ReferralRewardsModel,
      referralCode: results[1] as ReferralCodeModel,
    );
  }
}

class ReferralData {
  final ReferralRewardsModel rewards;
  final ReferralCodeModel referralCode;

  const ReferralData({required this.rewards, required this.referralCode});
}

/// =========================================================
/// Dummy leaderboard for UI testing
/// =========================================================

ReferralLeaderboardResponse _dummyReferralLeaderboard() {
  return ReferralLeaderboardResponse(
    leaderboard: const [
      ReferralLeaderboardUser(
        rank: 1,
        userId: 22,
        name: 'Elon Mask',
        image:
            'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200',
        friendsCount: 150,
        totalEarned: 3240,
      ),
      ReferralLeaderboardUser(
        rank: 2,
        userId: 19,
        name: 'Sarah Khan',
        image:
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
        friendsCount: 110,
        totalEarned: 2400,
      ),
      ReferralLeaderboardUser(
        rank: 3,
        userId: 31,
        name: 'Ali Akbar',
        image:
            'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
        friendsCount: 96,
        totalEarned: 1650,
      ),
      ReferralLeaderboardUser(
        rank: 4,
        userId: 40,
        name: 'Liam Carter',
        image:
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
        friendsCount: 150,
        totalEarned: 1256,
      ),
      ReferralLeaderboardUser(
        rank: 5,
        userId: 41,
        name: 'Maya Thompson',
        image:
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
        friendsCount: 150,
        totalEarned: 1166,
      ),
      ReferralLeaderboardUser(
        rank: 6,
        userId: 42,
        name: 'Ethan Brooks',
        image:
            'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=200',
        friendsCount: 150,
        totalEarned: 1054,
      ),
      ReferralLeaderboardUser(
        rank: 7,
        userId: 43,
        name: 'Sophia Reed',
        image:
            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200',
        friendsCount: 150,
        totalEarned: 856,
      ),
      ReferralLeaderboardUser(
        rank: 8,
        userId: 44,
        name: 'Noah Bennett',
        image:
            'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?w=200',
        friendsCount: 150,
        totalEarned: 633,
      ),
      ReferralLeaderboardUser(
        rank: 9,
        userId: 45,
        name: 'Olivia Hayes',
        image:
            'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
        friendsCount: 150,
        totalEarned: 589,
      ),
    ],
    me: const ReferralLeaderboardMe(
      rank: 56,
      userId: 55,
      friendsCount: 12,
      totalEarned: 340,
    ),
    pagination: const ReferralLeaderboardPagination(
      currentPage: 1,
      totalPages: 8,
      totalItems: 73,
      itemsPerPage: 10,
      hasNextPage: true,
      hasPrevPage: false,
    ),
  );
}
