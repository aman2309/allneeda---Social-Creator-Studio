import 'wallet_model.dart';

class WalletResponseModel {
  final bool success;
  final String message;
  final WalletModel data;

  const WalletResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory WalletResponseModel.fromJson(
      Map<String, dynamic> json) {
    return WalletResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: WalletModel.fromJson(json['data'] ?? {}),
    );
  }
}