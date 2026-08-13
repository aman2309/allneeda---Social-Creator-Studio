import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/features/wallet/models/coin_transaction_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/linked_account_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/payment_connection_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/payment_method_summary_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/wallet_pin_create_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/wallet_pin_otp_send_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/wallet_pin_otp_verify_model.dart';
import 'package:mr_amani_customer_app/features/wallet/models/wallet_pin_status_model.dart';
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


class WalletRepository {
  WalletRepository(this._dio);

  final Dio _dio;

  Future<WalletModel> getWallet() async {
    final response = await _dio.get(
      ApiEndpoints.wallet,
    );

    return WalletModel.fromJson(response.data['data']);
  }


  Future<Map<String, dynamic>> getWalletTransactions({
    int page = 1,
    int limit = 10,
    String? type,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.walletTransactions,
      queryParameters: {
        "page": page,
        "limit": limit,
        if (type != null) "type": type,
      },
    );

    final List list = response.data["data"] ?? [];

    return {
      "transactions": list
          .map(
            (e) => WalletTransactionModel.fromJson(e),
      )
          .toList(),

      "pagination": response.data["pagination"],
    };
  }

  Future<int> getAvailableCoins() async {
    final response = await _dio.get(
      ApiEndpoints.walletCoins,
    );

    return response.data["data"]["availableCoins"] as int;
  }

  Future<Map<String, dynamic>> getCoinTransactions({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.walletCoinTransactions,
      queryParameters: {
        "page": page,
        "limit": limit,
      },
    );

    final List list = response.data["data"] ?? [];

    return {
      "transactions": list
          .map(
            (e) => CoinTransactionModel.fromJson(e),
      )
          .toList(),

      "pagination": response.data["pagination"],
    };
  }

  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _dio.get(
      ApiEndpoints.walletPaymentMethods,
    );

    final List list = response.data["data"] ?? [];

    return list
        .map(
          (e) => PaymentMethodModel.fromJson(e),
    )
        .toList();
  }

  Future<InitiateAddMoneyResponse> initiateAddMoney(
      InitiateAddMoneyRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.initiateAddMoney,
      data: request.toJson(),
    );

    return InitiateAddMoneyResponse.fromJson(
      response.data["data"],
    );
  }

  Future<ConfirmAddMoneyResponse> confirmAddMoney(
      String transactionId) async {
    final response = await _dio.post(
      ApiEndpoints.confirmAddMoney,
      data: {
        "transactionId": transactionId,
      },
    );

    return ConfirmAddMoneyResponse.fromJson(
      response.data["data"],
    );
  }

  Future<void> rechargeCoins(int packageId) async {
    try {

      final response = await _dio.post(
        ApiEndpoints.rechargeCoins,
        data: {
          "packageId": packageId.toString(),
        },
      );

    } on DioException catch (e) {
      rethrow;
    } catch (e) {
      debugPrint("Recharge Exception : $e");
      rethrow;
    }
  }


  Future<List<WithdrawAccountModel>> getWithdrawAccounts() async {
    final response = await _dio.get(
      ApiEndpoints.withdrawAccounts,
    );

    final List list = response.data["data"] ?? [];

    return list
        .map(
          (e) => WithdrawAccountModel.fromJson(e),
    )
        .toList();
  }

  Future<InitiateWithdrawResponse> initiateWithdraw(
      InitiateWithdrawRequest request,
      ) async {
    final response = await _dio.post(
      ApiEndpoints.initiateWithdraw,
      data: request.toJson(),
    );

    return InitiateWithdrawResponse.fromJson(
      response.data["data"],
    );
  }


  Future<ConfirmWithdrawResponse> confirmWithdraw({
    required int transactionId,
    required String pin,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.confirmWithdraw,
      data: {
        "transactionId": transactionId.toString(),
        "pin": pin,
      },
    );

    return ConfirmWithdrawResponse.fromJson(
      response.data["data"],
    );
  }


  Future<List<PaymentMethodSummaryModel>>
  getPaymentMethodSummary() async {
    final response = await _dio.get(
      ApiEndpoints.walletPaymentMethodsSummary,
    );

    debugPrint(
      "Payment Methods Summary Status: ${response.statusCode}",
    );

    debugPrint(
        "Payment Methods Summary Response: ${response.data}",);

    final List list = response.data['data'] ?? [];

    return list
        .map(
          (e) => PaymentMethodSummaryModel.fromJson(
        Map<String, dynamic>.from(e),
      ),
    )
        .toList();
  }


  Future<List<LinkedAccountModel>> getLinkedAccounts({
    required String method,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.linkedAccounts,
      queryParameters: {
        "method": method,
      },
    );

    final List list =
        response.data["data"] ?? [];

    return list
        .map(
          (e) => LinkedAccountModel.fromJson(
        Map<String, dynamic>.from(e),
      ),
    )
        .toList();
  }

  Future<LinkedAccountModel> addLinkedAccount({
    required String method,
    required String accountHolderName,
    String? bankName,
    String? accountNumber,
    String? routingNumber,
    String? address,
    String? cardNumber,
  }) async {
    final Map<String, dynamic> data = {
      "method": method,
      "accountHolderName": accountHolderName,
    };

    if (bankName != null &&
        bankName.trim().isNotEmpty) {
      data["bankName"] = bankName;
    }

    if (accountNumber != null &&
        accountNumber.trim().isNotEmpty) {
      data["accountNumber"] = accountNumber;
    }

    if (routingNumber != null &&
        routingNumber.trim().isNotEmpty) {
      data["routingNumber"] = routingNumber;
    }

    if (address != null &&
        address.trim().isNotEmpty) {
      data["address"] = address;
    }

    if (cardNumber != null &&
        cardNumber.trim().isNotEmpty) {
      data["cardNumber"] = cardNumber;
    }

    final response = await _dio.post(
      ApiEndpoints.linkedAccounts,
      data: data,
    );

    return LinkedAccountModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"],
      ),
    );
  }

  Future<LinkedAccountModel> updateLinkedAccount({
    required int id,
    required String accountHolderName,
    required String bankName,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.linkedAccountById(id),
      data: {
        "accountHolderName":
        accountHolderName.trim(),
        "bankName":
        bankName.trim(),
      },
    );

    return LinkedAccountModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"],
      ),
    );
  }

  Future<void> deleteLinkedAccount(
      int id,
      ) async {
    await _dio.delete(
      ApiEndpoints.linkedAccountById(id),
    );
  }

  Future<LinkedAccountModel> setDefaultLinkedAccount(
      int id,
      ) async {
    final response = await _dio.patch(
      ApiEndpoints.linkedAccountSetDefault(id),
    );

    return LinkedAccountModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"],
      ),
    );
  }


  Future<PaymentConnectionModel> connectPaymentMethod({
    required String method,
    required String identifier,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.paymentMethodConnect(method),
      data: {
        "identifier": identifier.trim(),
      },
    );

    return PaymentConnectionModel.fromJson(
      Map<String, dynamic>.from(
        response.data,
      ),
    );
  }


  Future<void> disconnectPaymentMethod({
    required String method,
    required String identifier,
  }) async {
    final response = await _dio.delete(
      ApiEndpoints.paymentMethodConnect(method),
      data: {
        "identifier": identifier.trim(),
      },
    );

  }


  Future<WalletPinStatusModel> getWalletPinStatus() async {
    final response = await _dio.get(
      ApiEndpoints.walletPinStatus,
    );

    return WalletPinStatusModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"] ?? {},
      ),
    );
  }

  Future<WalletPinOtpSendModel> sendWalletPinOtp({
    required String channel,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.walletPinOtpSend,
      data: {
        "channel": channel,
      },
    );


    return WalletPinOtpSendModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"] ?? {},
      ),
    );
  }

  Future<WalletPinOtpVerifyModel> verifyWalletPinOtp({
    required int otpId,
    required String code,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.walletPinOtpVerify,
      data: {
        "otpId": otpId.toString(),
        "code": code,
      },
    );

    return WalletPinOtpVerifyModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"] ?? {},
      ),
    );
  }

  Future<WalletPinCreateModel> createWalletPin({
    required int otpId,
    required String pin,
    required String confirmPin,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.walletPinCreate,
      data: {
        "otpId": otpId.toString(),
        "pin": pin,
        "confirmPin": confirmPin,
      },
    );

    return WalletPinCreateModel.fromJson(
      Map<String, dynamic>.from(
        response.data["data"] ?? {},
      ),
    );
  }


  Future<Map<String, dynamic>> updateWalletPin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.walletPinUpdate,
      data: {
        "currentPin": currentPin,
        "newPin": newPin,
        "confirmNewPin": confirmNewPin,
      },
    );

    return Map<String, dynamic>.from(
      response.data,
    );
  }
}