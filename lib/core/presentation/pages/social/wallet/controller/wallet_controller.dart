import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/confirm_add_money_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/confirm_withdraw_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_add_money_request.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_add_money_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_withdraw_request.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_withdraw_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/payment_method_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/withdraw_account_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/coin_transaction_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/linked_account_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/payment_method_summary_model.dart';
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


  /// ======================================
  /// Add Money
  /// ======================================

  bool isPaymentMethodLoading = false;

  bool isInitiateAddMoneyLoading = false;

  bool isConfirmAddMoneyLoading = false;

  List<PaymentMethodModel> paymentMethods = [];

  PaymentMethodModel? selectedPaymentMethod;

  final TextEditingController amountController =
  TextEditingController();

  double selectedAmount = 50;

  String currency = "USD";

  InitiateAddMoneyResponse? initiateResponse;

  ConfirmAddMoneyResponse? confirmResponse;




  final List<double> quickAmounts = [
    10,
    25,
    50,
    100,
    200,
  ];

  int availableCoins = 0;

  /// ======================================
  /// Payment Methods Summary
  /// ======================================

  bool isPaymentMethodSummaryLoading = false;

  List<PaymentMethodSummaryModel> paymentMethodSummary = [];

  String? paymentMethodSummaryError;

  // ======================================================
// Linked Accounts
// ======================================================

  bool isLinkedAccountsLoading = false;

  bool isAddLinkedAccountLoading = false;

  bool isUpdateLinkedAccountLoading = false;

  bool isDeleteLinkedAccountLoading = false;

  bool isSetDefaultLinkedAccountLoading = false;

  List<LinkedAccountModel> linkedAccounts = [];

  String? linkedAccountsError;

  LinkedAccountModel? selectedLinkedAccount;

  /// ======================================
  /// Withdraw
  /// ======================================
  String withdrawPin = "";

  bool isWithdrawAccountsLoading = false;

  bool isInitiateWithdrawLoading = false;

  bool isConfirmWithdrawLoading = false;

  List<WithdrawAccountModel> withdrawAccounts = [];

  WithdrawAccountModel? selectedWithdrawAccount;

  InitiateWithdrawResponse? initiateWithdrawResponse;

  ConfirmWithdrawResponse? confirmWithdrawResponse;

  final TextEditingController withdrawPinController =
  TextEditingController();


  double withdrawAmount = 0;

  Future<void> loadAvailableCoins() async {
    try {
      availableCoins = await _repository.getAvailableCoins();
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> loadWallet() async {
    try {
      isLoading = true;
      notifyListeners();

      wallet = await _repository.getWallet();
      availableCoins = wallet?.coins ?? 0;

      await loadRecentTransactions();

      amountController.text =
          selectedAmount.toStringAsFixed(2);
      notifyListeners();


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


  void selectQuickAmount(double amount) {
    selectedAmount = amount;

    amountController.text =
        amount.toStringAsFixed(2);

    notifyListeners();
  }

  void onAmountChanged(String value) {
    final amount =
        double.tryParse(value) ?? 0;

    selectedAmount = amount;

    notifyListeners();
  }

  void selectPaymentMethod(
      PaymentMethodModel method) {
    selectedPaymentMethod = method;

    notifyListeners();
  }

  Future<void> loadPaymentMethods() async {
    try {
      isPaymentMethodLoading = true;

      notifyListeners();

      paymentMethods =
      await _repository.getPaymentMethods();

      if (paymentMethods.isNotEmpty &&
          selectedPaymentMethod == null) {
        selectedPaymentMethod =
            paymentMethods.first;
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isPaymentMethodLoading = false;

      notifyListeners();
    }
  }

  Future<bool> initiateAddMoney() async {
    try {
      if (selectedAmount <= 0) {
        return false;
      }

      if (selectedPaymentMethod == null) {
        return false;
      }

      isInitiateAddMoneyLoading = true;

      notifyListeners();

      initiateResponse =
      await _repository.initiateAddMoney(
        InitiateAddMoneyRequest(
          amount: selectedAmount,
          method: selectedPaymentMethod!.key,
          currency: currency,
        ),
      );

      return true;
    } catch (e) {
      debugPrint(e.toString());

      return false;
    } finally {
      isInitiateAddMoneyLoading = false;

      notifyListeners();
    }
  }


  Future<bool> confirmAddMoney() async {
    try {
      if (initiateResponse == null) {
        return false;
      }

      isConfirmAddMoneyLoading = true;

      notifyListeners();

      confirmResponse =
      await _repository.confirmAddMoney(
        initiateResponse!
            .transaction
            .walletTransactionId
            .toString(),
      );

      await loadWallet();

      return true;
    } catch (e) {
      debugPrint(e.toString());

      return false;
    } finally {
      isConfirmAddMoneyLoading = false;

      notifyListeners();
    }
  }

  bool get canContinue {
    return selectedAmount > 0 &&
        selectedPaymentMethod != null;
  }


  bool isRechargeCoinLoading = false;

  Future<bool> rechargeCoins(int packageId) async {
    try {

      isRechargeCoinLoading = true;
      notifyListeners();

      await _repository.rechargeCoins(packageId);


      await loadWallet();
      await loadAvailableCoins();

      await refreshCoinTransactions();

      return true;
    } catch (e, s) {
      return false;
    } finally {
      isRechargeCoinLoading = false;
      notifyListeners();
    }
  }


  Future<void> loadWithdrawAccounts() async {
    try {
      isWithdrawAccountsLoading = true;
      notifyListeners();

      withdrawAccounts =
      await _repository.getWithdrawAccounts();

      if (withdrawAccounts.isNotEmpty &&
          selectedWithdrawAccount == null) {
        selectedWithdrawAccount =
            withdrawAccounts.firstWhere(
                  (e) => e.isDefault,
              orElse: () => withdrawAccounts.first,
            );
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isWithdrawAccountsLoading = false;
      notifyListeners();
    }
  }


  void selectWithdrawAccount(
      WithdrawAccountModel account) {
    selectedWithdrawAccount = account;

    notifyListeners();
  }

  void onWithdrawAmountChanged(
      String value) {
    withdrawAmount =
        double.tryParse(value) ?? 0;

    notifyListeners();
  }

  Future<bool> initiateWithdraw() async {
    try {
      if (withdrawAmount <= 0) {
        return false;
      }

      if (selectedWithdrawAccount == null) {
        return false;
      }

      isInitiateWithdrawLoading = true;

      notifyListeners();

      initiateWithdrawResponse =
      await _repository.initiateWithdraw(
        InitiateWithdrawRequest(
          amount: withdrawAmount,
          accountId: selectedWithdrawAccount?.id.toString()??"",
        ),
      );

      return true;
    } catch (e) {
      debugPrint(e.toString());

      return false;
    } finally {
      isInitiateWithdrawLoading = false;

      notifyListeners();
    }
  }

  Future<bool> confirmWithdraw() async {
    try {
      if (initiateWithdrawResponse == null) {
        return false;
      }

      isConfirmWithdrawLoading = true;

      notifyListeners();

      confirmWithdrawResponse =
      await _repository.confirmWithdraw(
        transactionId:
        initiateWithdrawResponse!
            .transaction
            .walletTransactionId,
        pin: withdrawPinController.text,
      );

      await loadWallet();

      return true;
    } catch (e) {
      debugPrint(e.toString());

      return false;
    } finally {
      isConfirmWithdrawLoading = false;

      notifyListeners();
    }
  }

  Future<void> loadPaymentMethodSummary() async {
    try {
      isPaymentMethodSummaryLoading = true;
      paymentMethodSummaryError = null;

      notifyListeners();

      paymentMethodSummary =
      await _repository.getPaymentMethodSummary();

      debugPrint(
        "Payment Method Summary Loaded: "
            "${paymentMethodSummary.length}",
      );
    } catch (e) {
      paymentMethodSummaryError =
      "Unable to load payment methods.";

      debugPrint(
        "Payment Method Summary Error: $e",
      );
    } finally {
      isPaymentMethodSummaryLoading = false;

      notifyListeners();
    }
  }
  PaymentMethodSummaryModel? getPaymentMethodSummaryByMethod(
      String method,
      ) {
    try {
      return paymentMethodSummary.firstWhere(
            (item) => item.method == method,
      );
    } catch (_) {
      return null;
    }
  }

  bool isPaymentMethodConnected(String method) {
    final item =
    getPaymentMethodSummaryByMethod(method);

    return item?.connected ?? false;
  }

  int getPaymentMethodCount(String method) {
    final item =
    getPaymentMethodSummaryByMethod(method);

    return item?.count ?? 0;
  }

  bool get canWithdraw {
    return withdrawAmount > 0 &&
        selectedWithdrawAccount != null;
  }

  void addWithdrawPin(String value) {
    if (withdrawPin.length >= 4) return;

    withdrawPin += value;
    notifyListeners();
  }

  void removeWithdrawPin() {
    if (withdrawPin.isEmpty) return;

    withdrawPin =
        withdrawPin.substring(
          0,
          withdrawPin.length - 1,
        );

    notifyListeners();
  }

  void clearWithdrawPin() {
    withdrawPin = "";
    notifyListeners();
  }



  // Future<void> loadLinkedAccounts({
  //   required String method,
  // }) async {
  //   try {
  //     isLinkedAccountsLoading = true;
  //     linkedAccountsError = null;
  //
  //     notifyListeners();
  //
  //     linkedAccounts =
  //     await _repository.getLinkedAccounts(
  //       method: method,
  //     );
  //
  //     notifyListeners();
  //   } catch (e) {
  //     debugPrint(
  //       "Load Linked Accounts Error: $e",
  //     );
  //
  //
  //     linkedAccounts = [];
  //
  //     notifyListeners();
  //   } finally {
  //     isLinkedAccountsLoading = false;
  //     notifyListeners();
  //   }
  // }
  //
  Future<void> loadLinkedAccounts({
    required String method,
  }) async {
    try {
      isLinkedAccountsLoading = true;
      linkedAccountsError = null;

      notifyListeners();

      final accounts =
      await _repository.getLinkedAccounts(
        method: method,
      );

      linkedAccounts = accounts;

      // If API already has a default account,
      // keep that account selected.
      //
      // If API has no default account,
      // automatically use the first account as
      // the UI default.
      if (linkedAccounts.isNotEmpty) {
        final defaultAccount =
        linkedAccounts.where(
              (account) => account.isDefault,
        );

        if (defaultAccount.isNotEmpty) {
          selectedLinkedAccount =
              defaultAccount.first;
        } else {
          selectedLinkedAccount =
              linkedAccounts.first;
        }
      } else {
        selectedLinkedAccount = null;
      }

      notifyListeners();
    } catch (e) {
      debugPrint(
        "Load Linked Accounts Error: $e",
      );

      linkedAccounts = [];
      selectedLinkedAccount = null;

      notifyListeners();
    } finally {
      isLinkedAccountsLoading = false;
      notifyListeners();
    }
  }
  void selectLinkedAccount(
      LinkedAccountModel account,
      ) {
    selectedLinkedAccount = account;
    notifyListeners();
  }


  Future<bool> addLinkedAccount({
    required String method,
    required String accountHolderName,
    String? bankName,
    String? accountNumber,
    String? routingNumber,
    String? address,
    String? cardNumber,
  }) async {
    try {
      isAddLinkedAccountLoading = true;
      notifyListeners();

      await _repository.addLinkedAccount(
        method: method,
        accountHolderName:
        accountHolderName,
        bankName: bankName,
        accountNumber: accountNumber,
        routingNumber: routingNumber,
        address: address,
        cardNumber: cardNumber,
      );

      await loadLinkedAccounts(
        method: method,
      );

      return true;
    } catch (e) {
      debugPrint(
        "Add Linked Account Error: $e",
      );

      return false;
    } finally {
      isAddLinkedAccountLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateLinkedAccount({
    required int id,
    required String accountHolderName,
    required String bankName,
    required String method,
  }) async {
    try {
      isUpdateLinkedAccountLoading = true;
      notifyListeners();

      await _repository.updateLinkedAccount(
        id: id,
        accountHolderName:
        accountHolderName,
        bankName: bankName,
      );

      await loadLinkedAccounts(
        method: method,
      );

      return true;
    } catch (e) {
      debugPrint(
        "Update Linked Account Error: $e",
      );

      return false;
    } finally {
      isUpdateLinkedAccountLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteLinkedAccount({
    required int id,
    required String method,
  }) async {
    try {
      isDeleteLinkedAccountLoading = true;
      notifyListeners();

      await _repository.deleteLinkedAccount(id);

      if (selectedLinkedAccount?.id == id) {
        selectedLinkedAccount = null;
      }

      await loadLinkedAccounts(
        method: method,
      );

      return true;
    } catch (e) {
      debugPrint(
        "Delete Linked Account Error: $e",
      );

      return false;
    } finally {
      isDeleteLinkedAccountLoading = false;
      notifyListeners();
    }
  }
  Future<bool> setDefaultLinkedAccount({
    required int id,
    required String method,
  }) async {
    try {
      isSetDefaultLinkedAccountLoading = true;
      notifyListeners();

      await _repository.setDefaultLinkedAccount(
        id,
      );

      await loadLinkedAccounts(
        method: method,
      );

      return true;
    } catch (e) {
      debugPrint(
        "Set Default Linked Account Error: $e",
      );


      return false;
    } finally {
      isSetDefaultLinkedAccountLoading = false;
      notifyListeners();
    }
  }


  @override
  void dispose() {
    amountController.dispose();

    withdrawPinController.dispose();
    super.dispose();
  }
}