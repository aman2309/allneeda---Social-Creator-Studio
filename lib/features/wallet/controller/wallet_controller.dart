import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/features/wallet/models/coin_transaction_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/linked_account_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/payment_connection_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/payment_method_summary_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/wallet_transaction_model.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/confirm_add_money_response.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/confirm_withdraw_response.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/initiate_add_money_request.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/initiate_add_money_response.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/initiate_withdraw_request.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/initiate_withdraw_response.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/withdraw_account_model.dart';

import '../models/wallet_model.dart';
import '../payments/models/payment_method_model.dart';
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

  /// Prevent duplicate pagination requests.
  bool _isTransactionRequestRunning = false;

  /// Used to ignore old API responses when user changes tab quickly.
  int _transactionRequestId = 0;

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


  double withdrawAmount = 50;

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


  // ======================================================
  // Payment Connection
  // PayPal / Apple Pay / Google Pay
  // ======================================================

  bool isPaymentConnectionLoading = false;

  String? paymentConnectionMethod;

  String? paymentConnectionIdentifier;

  PaymentConnectionModel? paymentConnectionResponse;

  String? paymentConnectionError;

  Future<void> loadWalletTransactions({
    bool refresh = false,
    String? type,
  }) async {
    // --------------------------------------------------
    // IMPORTANT:
    //
    // refresh/tab change:
    //   use the passed type
    //
    // pagination/scroll:
    //   keep the CURRENT selected tab
    //
    // This is the main fix.
    // --------------------------------------------------
    final String? requestedType =
    refresh ? type : selectedTransactionType;

    // --------------------------------------------------
    // Detect filter/tab change
    // --------------------------------------------------
    final bool isNewFilter =
        selectedTransactionType != requestedType;

    final bool shouldReset =
        refresh || isNewFilter;

    // --------------------------------------------------
    // RESET ONLY FOR:
    // - tab change
    // - pull to refresh
    // --------------------------------------------------
    if (shouldReset) {
      selectedTransactionType = requestedType;

      transactionPage = 1;
      transactionHasNextPage = true;

      walletTransactions.clear();

      // Invalidate previous API responses.
      _transactionRequestId++;
    }

    // --------------------------------------------------
    // No more pages
    // --------------------------------------------------
    if (!transactionHasNextPage) {
      return;
    }

    // --------------------------------------------------
    // Prevent duplicate pagination calls.
    //
    // For normal scrolling, if another request is
    // already running, simply ignore this scroll event.
    // --------------------------------------------------
    if (!shouldReset && _isTransactionRequestRunning) {
      return;
    }

    // --------------------------------------------------
    // Capture current request state.
    // --------------------------------------------------
    final int requestId = _transactionRequestId;

    final String? requestType =
        selectedTransactionType;

    final int requestPage =
        transactionPage;

    // --------------------------------------------------
    // Mark request running
    // --------------------------------------------------
    _isTransactionRequestRunning = true;

    // --------------------------------------------------
    // Loading state
    // --------------------------------------------------
    if (requestPage == 1) {
      isTransactionLoading = true;
    } else {
      isTransactionPaginationLoading = true;
    }

    notifyListeners();

    try {
      // --------------------------------------------------
      // API
      // --------------------------------------------------
      final result =
      await _repository.getWalletTransactions(
        page: requestPage,
        limit: 10,
        type: requestType,
      );

      // --------------------------------------------------
      // IMPORTANT:
      //
      // User may have changed tab while this API
      // request was running.
      //
      // Ignore old response.
      // --------------------------------------------------
      if (requestId != _transactionRequestId) {
        debugPrint(
          "Ignoring old transaction response | "
              "requestId=$requestId | "
              "currentId=$_transactionRequestId",
        );
        return;
      }

      // --------------------------------------------------
      // Make sure response belongs to current tab.
      // --------------------------------------------------
      if (requestType != selectedTransactionType) {
        debugPrint(
          "Ignoring transaction response | "
              "requestType=$requestType | "
              "currentType=$selectedTransactionType",
        );
        return;
      }

      // --------------------------------------------------
      // Parse transactions
      // --------------------------------------------------
      final List<WalletTransactionModel> list =
          result["transactions"] ?? [];

      final dynamic paginationData =
      result["pagination"];

      // --------------------------------------------------
      // Add ONLY current tab data
      // --------------------------------------------------
      walletTransactions.addAll(list);

      // --------------------------------------------------
      // Pagination
      // --------------------------------------------------
      if (paginationData is Map) {
        transactionHasNextPage =
            paginationData["hasNextPage"] ?? false;
      } else {
        transactionHasNextPage = false;
      }

      if (transactionHasNextPage) {
        transactionPage++;
      }

      debugPrint(
        "Wallet Transactions Loaded | "
            "type=$requestType | "
            "page=$requestPage | "
            "count=${list.length} | "
            "hasNext=$transactionHasNextPage",
      );
    } catch (e, stackTrace) {
      debugPrint(
        "Wallet Transaction Error : $e",
      );

      debugPrint(
        "Wallet Transaction StackTrace : $stackTrace",
      );
    } finally {
      // --------------------------------------------------
      // Only current request can change loading state.
      // --------------------------------------------------
      if (requestId == _transactionRequestId) {
        isTransactionLoading = false;
        isTransactionPaginationLoading = false;

        _isTransactionRequestRunning = false;

        notifyListeners();
      }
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
  // Future<void> refreshWalletTransactions() async {
  //   await loadWalletTransactions(
  //     refresh: true,
  //     type: selectedTransactionType,
  //   );
  // }
  Future<void> refreshWalletTransactions() async {
    await loadWalletTransactions(
      refresh: true,
      type: selectedTransactionType,
    );
  }
  // void changeTransactionTab(String? type) {
  //   loadWalletTransactions(
  //     refresh: true,
  //     type: type,
  //   );
  // }
  Future<void> changeTransactionTab(String? type) async {
    // Same tab hai to unnecessary API call nahi.
    if (selectedTransactionType == type) {
      return;
    }

    await loadWalletTransactions(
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

  void selectWithdrawQuickAmount(double amount) {
    withdrawAmount = amount;

    amountController.text = amount.toStringAsFixed(2);

    notifyListeners();
  }
  void onWithdrawAmountChanged(
      String value) {
    withdrawAmount =
        double.tryParse(value) ?? 0;

    notifyListeners();
  }


  Future<int?> initiateWithdraw() async {
    try {
      if (withdrawAmount <= 0) {
        debugPrint(
          "❌ [WITHDRAW] Invalid amount",
        );
        return null;
      }

      if (selectedWithdrawAccount == null) {
        debugPrint(
          "❌ [WITHDRAW] Account not selected",
        );
        return null;
      }

      isInitiateWithdrawLoading = true;
      notifyListeners();

      final request = InitiateWithdrawRequest(
        amount: withdrawAmount,
        accountId:
        selectedWithdrawAccount!.id.toString(),
      );

      debugPrint(
        "📤 [WITHDRAW] INITIATE REQUEST => "
            "${request.toJson()}",
      );

      initiateWithdrawResponse =
      await _repository.initiateWithdraw(
        request,
      );

      final transactionId =
          initiateWithdrawResponse!
              .transaction
              .walletTransactionId;

      debugPrint(
        "✅ [WITHDRAW] INITIATE SUCCESS",
      );

      debugPrint(
        "✅ [WITHDRAW] Transaction ID: $transactionId",
      );

      debugPrint(
        "✅ [WITHDRAW] Amount: $withdrawAmount",
      );

      debugPrint(
        "✅ [WITHDRAW] Account ID: "
            "${selectedWithdrawAccount!.id}",
      );

      debugPrint("========================================");

      return transactionId;
    } catch (e, stackTrace) {

      return null;
    } finally {
      isInitiateWithdrawLoading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmWithdraw({
    required int transactionId,
  }) async {
    debugPrint("========================================");
    debugPrint("💰 [WITHDRAW] CONFIRM START");

    debugPrint(
      "💰 [WITHDRAW] Transaction ID: $transactionId",
    );

    debugPrint(
      "💰 [WITHDRAW] PIN length: "
          "${withdrawPin.length}",
    );

    try {
      if (withdrawPin.length != 4) {
        debugPrint(
          "❌ [WITHDRAW] Invalid PIN",
        );

        return false;
      }

      isConfirmWithdrawLoading = true;
      notifyListeners();

      final pin =
      withdrawPinController.text.trim();

      debugPrint(
        "📤 [WITHDRAW] Calling CONFIRM API",
      );

      debugPrint(
        "📤 [WITHDRAW] Transaction ID: "
            "$transactionId",
      );

      debugPrint(
        "📤 [WITHDRAW] PIN length: ${pin.length}",
      );

      confirmWithdrawResponse =
      await _repository.confirmWithdraw(
        transactionId: transactionId,
        pin: pin,
      );

      debugPrint(
        "✅ [WITHDRAW] CONFIRM API SUCCESS",
      );

      debugPrint(
        "✅ [WITHDRAW] Response: "
            "${confirmWithdrawResponse.toString()}",
      );

      await loadWallet();

      debugPrint(
        "✅ [WITHDRAW] Wallet refreshed",
      );

      debugPrint(
        "✅ [WITHDRAW] CONFIRM COMPLETE",
      );

      debugPrint("========================================");

      return true;
    } catch (e, stackTrace) {
      debugPrint(
        "❌ [WITHDRAW] CONFIRM ERROR: $e",
      );

      debugPrint(
        "❌ [WITHDRAW] STACK TRACE:",
      );

      debugPrint(
        stackTrace.toString(),
      );

      debugPrint("========================================");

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
    if (withdrawPin.length >= 4) {
      debugPrint(
        "🔐 [WITHDRAW PIN] Already 4 digits",
      );
      return;
    }

    withdrawPin += value;

    // Keep controller in sync as well
    withdrawPinController.text = withdrawPin;

    debugPrint(
      "🔐 [WITHDRAW PIN] Digit added | length=${withdrawPin.length}",
    );

    notifyListeners();
  }
  void removeWithdrawPin() {
    if (withdrawPin.isEmpty) {
      return;
    }

    withdrawPin = withdrawPin.substring(
      0,
      withdrawPin.length - 1,
    );

    withdrawPinController.text = withdrawPin;

    notifyListeners();
  }

  void clearWithdrawPin() {
    withdrawPin = "";
    withdrawPinController.clear();

    notifyListeners();
  }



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

  Future<bool> connectPaymentMethod({
    required String method,
    required String identifier,
  }) async {
    try {
      final String cleanIdentifier =
      identifier.trim();

      if (cleanIdentifier.isEmpty) {
        paymentConnectionError =
        "Please enter your email address.";

        notifyListeners();
        return false;
      }

      isPaymentConnectionLoading = true;

      paymentConnectionMethod = method;

      paymentConnectionIdentifier =
          cleanIdentifier;

      paymentConnectionError = null;

      paymentConnectionResponse = null;

      notifyListeners();

      final response =
      await _repository.connectPaymentMethod(
        method: method,
        identifier: cleanIdentifier,
      );

      paymentConnectionResponse = response;

      // =====================================================
      // Refresh payment summary after successful connection
      // =====================================================

      await loadPaymentMethodSummary();

      return true;
    } catch (e) {
      debugPrint(
        "Connect Payment Method Error: $e",
      );


      return false;
    } finally {
      isPaymentConnectionLoading = false;

      notifyListeners();
    }
  }


  Future<bool> disconnectPaymentMethod({
    required String method,
    required String identifier,
  }) async {
    try {
      final String cleanIdentifier =
      identifier.trim();

      if (cleanIdentifier.isEmpty) {
        paymentConnectionError =
        "Payment identifier is missing.";

        notifyListeners();
        return false;
      }

      isPaymentConnectionLoading = true;

      paymentConnectionMethod = method;

      paymentConnectionIdentifier =
          cleanIdentifier;

      paymentConnectionError = null;

      notifyListeners();

      await _repository.disconnectPaymentMethod(
        method: method,
        identifier: cleanIdentifier,
      );

      paymentConnectionResponse = null;

      // =====================================================
      // Refresh payment summary after disconnect
      // =====================================================

      await loadPaymentMethodSummary();

      return true;
    } catch (e) {
      debugPrint(
        "Disconnect Payment Method Error: $e",
      );


      return false;
    } finally {
      isPaymentConnectionLoading = false;

      notifyListeners();
    }
  }

  Future<bool> connectPaypal({
    required String email,
  }) async {
    return connectPaymentMethod(
      method: "paypal",
      identifier: email,
    );
  }

  Future<bool> disconnectPaypal({
    required String email,
  }) async {
    return disconnectPaymentMethod(
      method: "paypal",
      identifier: email,
    );
  }


  Future<bool> connectApplePay({
    required String email,
  }) async {
    return connectPaymentMethod(
      method: "apple_pay",
      identifier: email,
    );
  }

  Future<bool> disconnectApplePay({
    required String email,
  }) async {
    return disconnectPaymentMethod(
      method: "apple_pay",
      identifier: email,
    );
  }


  Future<bool> connectGooglePay({
    required String email,
  }) async {
    return connectPaymentMethod(
      method: "google_pay",
      identifier: email,
    );
  }


  Future<bool> disconnectGooglePay({
    required String email,
  }) async {
    return disconnectPaymentMethod(
      method: "google_pay",
      identifier: email,
    );
  }

  bool isConnectingPaymentMethod(
      String method,
      ) {
    return isPaymentConnectionLoading &&
        paymentConnectionMethod == method;
  }

  void clearPaymentConnectionState() {
    isPaymentConnectionLoading = false;

    paymentConnectionMethod = null;

    paymentConnectionIdentifier = null;

    paymentConnectionResponse = null;

    paymentConnectionError = null;

    notifyListeners();
  }
  

  @override
  void dispose() {
    amountController.dispose();

    withdrawPinController.dispose();
    super.dispose();
  }
}