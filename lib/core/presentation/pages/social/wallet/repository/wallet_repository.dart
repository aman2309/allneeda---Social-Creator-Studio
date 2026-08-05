import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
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
}