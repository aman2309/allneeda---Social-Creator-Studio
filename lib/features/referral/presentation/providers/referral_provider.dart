import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/referral_apply_result.dart';
import '../../domain/entities/referral_code_details.dart';
import '../../domain/entities/referral_contact.dart';
import '../../domain/entities/referral_screen.dart';
import '../../domain/entities/referral_send_invite_result.dart';
import '../../domain/entities/referral_share.dart';
import '../../domain/usecases/apply_referral_code.dart';
import '../../domain/usecases/get_referral_code.dart';
import '../../domain/usecases/get_referral_screen.dart';
import '../../domain/usecases/send_referral_invite.dart';

class ReferralProvider extends ChangeNotifier {
  ReferralProvider(
    this._getReferralScreen,
    this._getReferralCode,
    this._applyReferralCode,
    this._sendReferralInvite,
  );

  final GetReferralScreen _getReferralScreen;
  final GetReferralCode _getReferralCode;
  final ApplyReferralCode _applyReferralCode;
  final SendReferralInvite _sendReferralInvite;

  bool _isLoadingScreen = false;
  bool _isLoadingCode = false;
  bool _isApplyingCode = false;
  bool _isSendingInvite = false;
  Failure? _error;
  ReferralScreenData? _screenData;
  ReferralCodeDetails? _codeDetails;
  ReferralApplyResult? _applyResult;
  ReferralSendInviteResult? _lastInviteResult;

  bool get isLoadingScreen => _isLoadingScreen;
  bool get isLoadingCode => _isLoadingCode;
  bool get isApplyingCode => _isApplyingCode;
  bool get isSendingInvite => _isSendingInvite;
  Failure? get error => _error;
  ReferralScreenData? get screenData => _screenData;
  ReferralCodeDetails? get codeDetails => _codeDetails;
  ReferralApplyResult? get applyResult => _applyResult;
  ReferralSendInviteResult? get lastInviteResult => _lastInviteResult;

  ReferralShareInfo? get shareInfo => _screenData?.share;

  List<ReferralContact> get frequentlyContacted =>
      _screenData?.sendToSheet.frequentlyContacted ?? [];

  List<ReferralContact> get allContacts =>
      _screenData?.sendToSheet.allContacts ?? [];

  Future<void> loadScreen({
    int frequentLimit = 4,
    int allLimit = 20,
    bool forceRefresh = false,
  }) async {
    if (_isLoadingScreen) return;
    if (_screenData != null && !forceRefresh) return;

    _isLoadingScreen = true;
    _error = null;
    notifyListeners();

    final result = await _getReferralScreen(
      GetReferralScreenParams(
        frequentLimit: frequentLimit,
        allLimit: allLimit,
      ),
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoadingScreen = false;
      },
      (data) {
        _screenData = data;
        _isLoadingScreen = false;
      },
    );

    notifyListeners();
  }

  Future<ReferralCodeDetails?> fetchReferralCode(String code) async {
    _isLoadingCode = true;
    _error = null;
    notifyListeners();

    final result = await _getReferralCode(code);

    ReferralCodeDetails? details;
    result.fold(
      (failure) {
        _error = failure;
        _codeDetails = null;
      },
      (data) {
        _codeDetails = data;
        details = data;
      },
    );

    _isLoadingCode = false;
    notifyListeners();
    return details;
  }

  Future<bool> applyCode(String referralCode) async {
    _isApplyingCode = true;
    _error = null;
    notifyListeners();

    final result = await _applyReferralCode(referralCode);

    final success = result.fold(
      (failure) {
        _error = failure;
        _applyResult = null;
        return false;
      },
      (data) {
        _applyResult = data;
        return true;
      },
    );

    _isApplyingCode = false;
    notifyListeners();
    return success;
  }

  Future<bool> sendInvite({
    required List<int> recipientUserIds,
    String? message,
  }) async {
    if (recipientUserIds.isEmpty) return false;

    _isSendingInvite = true;
    _error = null;
    notifyListeners();

    final result = await _sendReferralInvite(
      SendReferralInviteParams(
        recipientUserIds: recipientUserIds,
        message: message ?? shareInfo?.shareMessage,
      ),
    );

    final success = result.fold(
      (failure) {
        _error = failure;
        _lastInviteResult = null;
        return false;
      },
      (data) {
        _lastInviteResult = data;
        return true;
      },
    );

    _isSendingInvite = false;
    notifyListeners();
    return success;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
