import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/models/wallet_model.dart';


class WalletRepository {
  WalletRepository(this._dio);

  final Dio _dio;

  Future<WalletModel> getWallet() async {
    final response = await _dio.get(
      ApiEndpoints.wallet,
    );

    return WalletModel.fromJson(response.data['data']);
  }
}