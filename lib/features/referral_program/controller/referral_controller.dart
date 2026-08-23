import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_faq_model.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_leaderboard_model.dart';

import '../models/referral_model.dart';
import '../repository/referral_repository.dart';

class ReferralController extends ChangeNotifier {
  ReferralController(this._repository);

  final ReferralRepository _repository;

  bool isLoading = false;

  String? errorMessage;

  ReferralRewardsModel? rewards;

  ReferralCodeModel? referralCode;

  /// =========================================================
  /// Load Referral Page
  /// =========================================================

  Future<void> loadReferralData() async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      final data = await _repository.getReferralData();

      rewards = data.rewards;
      referralCode = data.referralCode;
    } catch (e, stackTrace) {
      errorMessage = e.toString();

      debugPrint('Referral API Error: $e');

      debugPrint('Referral API StackTrace: $stackTrace');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// =========================================================
  /// Refresh
  /// =========================================================

  Future<void> refreshReferralData() async {
    try {
      errorMessage = null;

      final data = await _repository.getReferralData();

      rewards = data.rewards;
      referralCode = data.referralCode;

      notifyListeners();
    } catch (e, stackTrace) {
      errorMessage = e.toString();

      debugPrint('Referral Refresh Error: $e');

      debugPrint('Referral Refresh StackTrace: $stackTrace');

      notifyListeners();
    }
  }

  // =========================================================
  // REFERRAL LEADERBOARD
  // =========================================================

  bool isLeaderboardLoading = false;

  bool isLeaderboardPaginationLoading = false;

  String? leaderboardErrorMessage;

  List<ReferralLeaderboardUser> referralLeaderboard = [];

  ReferralLeaderboardMe? referralLeaderboardMe;

  ReferralLeaderboardPagination? referralLeaderboardPagination;

  String selectedLeaderboardPeriod = 'this_month';

  int leaderboardPage = 1;

  bool leaderboardHasNextPage = true;

  // =========================================================
  // LOAD LEADERBOARD
  // =========================================================

  Future<void> loadReferralLeaderboard({
    String? period,
    bool refresh = false,
  }) async {
    final String requestedPeriod = period ?? selectedLeaderboardPeriod;

    final bool periodChanged = requestedPeriod != selectedLeaderboardPeriod;

    final bool shouldReset = refresh || periodChanged;

    if (shouldReset) {
      selectedLeaderboardPeriod = requestedPeriod;

      leaderboardPage = 1;

      leaderboardHasNextPage = true;

      referralLeaderboard.clear();

      referralLeaderboardMe = null;

      referralLeaderboardPagination = null;

      leaderboardErrorMessage = null;
    }

    if (!leaderboardHasNextPage) {
      return;
    }

    if (isLeaderboardLoading || isLeaderboardPaginationLoading) {
      return;
    }

    final bool isFirstPage = leaderboardPage == 1;

    if (isFirstPage) {
      isLeaderboardLoading = true;
    } else {
      isLeaderboardPaginationLoading = true;
    }

    leaderboardErrorMessage = null;

    notifyListeners();

    try {
      final result = await _repository.getReferralLeaderboard(
        period: selectedLeaderboardPeriod,
        page: leaderboardPage,
        limit: 10,
      );

      if (isFirstPage) {
        referralLeaderboard = List<ReferralLeaderboardUser>.from(
          result.leaderboard,
        );
      } else {
        referralLeaderboard.addAll(result.leaderboard);
      }

      referralLeaderboardMe = result.me;

      referralLeaderboardPagination = result.pagination;

      leaderboardHasNextPage = result.pagination.hasNextPage;

      if (leaderboardHasNextPage) {
        leaderboardPage++;
      }
    } catch (e, stackTrace) {
      leaderboardErrorMessage = e.toString();

      debugPrint('Referral Leaderboard Error: $e');

      debugPrint(
        'Referral Leaderboard StackTrace: '
        '$stackTrace',
      );
    } finally {
      isLeaderboardLoading = false;

      isLeaderboardPaginationLoading = false;

      notifyListeners();
    }
  }

  // =========================================================
  // CHANGE LEADERBOARD PERIOD
  // =========================================================

  Future<void> changeLeaderboardPeriod(String period) async {
    if (period == selectedLeaderboardPeriod) {
      return;
    }

    await loadReferralLeaderboard(period: period, refresh: true);
  }

  // =========================================================
  // REFRESH LEADERBOARD
  // =========================================================

  Future<void> refreshReferralLeaderboard() async {
    await loadReferralLeaderboard(
      period: selectedLeaderboardPeriod,
      refresh: true,
    );
  }

  // =========================================================
  // REFERRAL FAQ
  // =========================================================

  bool isFaqLoading = false;

  String? faqErrorMessage;

  ReferralFaqResponse? referralFaq;

  Future<void> loadReferralFaq({bool refresh = false}) async {
    if (isFaqLoading) {
      return;
    }

    if (!refresh && referralFaq != null) {
      return;
    }

    isFaqLoading = true;
    faqErrorMessage = null;

    notifyListeners();

    try {
      referralFaq = await _repository.getReferralFaq();
    } catch (e, stackTrace) {
      faqErrorMessage = e.toString();

      debugPrint('Referral FAQ Error: $e');

      debugPrint('Referral FAQ StackTrace: $stackTrace');
    } finally {
      isFaqLoading = false;

      notifyListeners();
    }
  }

  Future<void> refreshReferralFaq() async {
    await loadReferralFaq(refresh: true);
  }

  /// =========================================================
  /// Helpers
  /// =========================================================

  double get totalEarned {
    return rewards?.totalEarned ?? 0.0;
  }

  double get availableBalance {
    return rewards?.walletBalance ?? 0.0;
  }

  int get friendsJoined {
    return rewards?.friendsJoined ?? 0;
  }

  String get currency {
    return rewards?.currency ?? 'USD';
  }

  String get shareLink {
    return referralCode?.shareLink ?? '';
  }

  String get referralCodeValue {
    return referralCode?.referralCode ?? '';
  }

  String get shareTitle {
    return referralCode?.shareTitle ?? 'Refer a Friend';
  }

  String get shareMessage {
    return referralCode?.shareMessage ?? '';
  }

  bool get hasReferralLink {
    return shareLink.trim().isNotEmpty;
  }
}
