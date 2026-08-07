import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/confirm_add_money_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/confirm_withdraw_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_add_money_request.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_add_money_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_withdraw_request.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/initiate_withdraw_response.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/payment_method_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/withdraw_account_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/coin_transaction_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/wallet_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/wallet_transaction_model.dart';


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

      debugPrint("StatusCode : ${response.statusCode}");
      debugPrint("Response : ${response.data}");
      debugPrint("====================================");
    } on DioException catch (e) {
      debugPrint("=========== RECHARGE ERROR ===========");
      debugPrint("Status : ${e.response?.statusCode}");
      debugPrint("Response : ${e.response?.data}");
      debugPrint("Message : ${e.message}");
      debugPrint("======================================");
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
}