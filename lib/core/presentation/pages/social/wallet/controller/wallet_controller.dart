import 'package:flutter/material.dart';

import '../models/wallet_model.dart';
import '../repository/wallet_repository.dart';

class WalletController extends ChangeNotifier {
  WalletController(this._repository);

  final WalletRepository _repository;

  bool isLoading = false;

  WalletModel? wallet;

  bool hideBalance = false;

  Future<void> loadWallet() async {
    try {
      isLoading = true;
      notifyListeners();

      wallet = await _repository.getWallet();
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleBalance() {
    hideBalance = !hideBalance;
    notifyListeners();
  }
}