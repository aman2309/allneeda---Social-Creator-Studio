import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/coin_transaction_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/wallet_transaction_model.dart';

import '../models/wallet_model.dart';
import '../repository/wallet_repository.dart';

class WalletController extends ChangeNotifier {
  WalletController(this._repository);

  final WalletRepository _repository;

  bool isLoading = false;

  WalletModel? wallet;

  bool hideBalance = false;


  /// =====================
  /// Coin Transactions
  /// =====================

  bool isCoinLoading = false;

  List<CoinTransactionModel> coinTransactions = [];

  int currentPage = 1;

  bool hasNextPage = true;

  bool isPaginationLoading = false;

  /// =====================
  /// Wallet Transactions
  /// =====================

  bool isTransactionLoading = false;

  bool isTransactionPaginationLoading = false;

  List<WalletTransactionModel> walletTransactions = [];

  int transactionPage = 1;

  bool transactionHasNextPage = true;

  /// null = All
  /// credit = Money In
  /// debit = Money Out
  String? selectedTransactionType;

  Future<void> loadWallet() async {
    try {
      isLoading = true;
      notifyListeners();

      wallet = await _repository.getWallet();
      await loadRecentTransactions();

    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadWalletTransactions({
    bool refresh = false,
    String? type,
  }) async {
    try {
      if (refresh || selectedTransactionType != type) {
        selectedTransactionType = type;

        transactionPage = 1;
        transactionHasNextPage = true;
        walletTransactions.clear();
      }

      if (!transactionHasNextPage) return;

      if (transactionPage == 1) {
        isTransactionLoading = true;
      } else {
        isTransactionPaginationLoading = true;
      }

      notifyListeners();

      final result =
      await _repository.getWalletTransactions(
        page: transactionPage,
        limit: 10,
        type: selectedTransactionType,
      );

      final List<WalletTransactionModel> list =
      result["transactions"];

      final pagination =
      result["pagination"];

      walletTransactions.addAll(list);

      transactionHasNextPage =
          pagination["hasNextPage"] ?? false;

      if (transactionHasNextPage) {
        transactionPage++;
      }
    } catch (e) {
      debugPrint(
        "Wallet Transaction Error : $e",
      );
    } finally {
      isTransactionLoading = false;
      isTransactionPaginationLoading = false;

      notifyListeners();
    }
  }
  void toggleBalance() {
    hideBalance = !hideBalance;
    notifyListeners();
  }

  Future<void> loadCoinTransactions({
    bool refresh = false,
  }) async {
    try {
      if (refresh) {
        currentPage = 1;
        hasNextPage = true;
        coinTransactions.clear();
      }

      if (!hasNextPage) return;

      if (currentPage == 1) {
        isCoinLoading = true;
      } else {
        isPaginationLoading = true;
      }

      notifyListeners();


      final result =
      await _repository.getCoinTransactions(
        page: currentPage,
        limit: 10,
      );

      final List<CoinTransactionModel> list =
      result["transactions"];

      final pagination =
      result["pagination"];

      coinTransactions.addAll(list);

      hasNextPage =
          pagination["hasNextPage"] ?? false;

      if (hasNextPage) {
        currentPage++;
      }
    } catch (e) {
      debugPrint(
        "Coin Transaction Error : $e",
      );
    } finally {
      isCoinLoading = false;
      isPaginationLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshCoinTransactions() async {
    await loadCoinTransactions(
      refresh: true,
    );
  }
  Future<void> refreshWalletTransactions() async {
    await loadWalletTransactions(
      refresh: true,
      type: selectedTransactionType,
    );
  }
  void changeTransactionTab(String? type) {
    loadWalletTransactions(
      refresh: true,
      type: type,
    );
  }
  Future<void> loadRecentTransactions() async {
    try {
      final result =
      await _repository.getWalletTransactions(
        page: 1,
        limit: 3,
      );

      walletTransactions =
      result["transactions"];
    } catch (e) {
      debugPrint(
        "Recent Transaction Error : $e",
      );
    }

    notifyListeners();
  }
}