import 'package:flutter/foundation.dart';

import '../../../../core/utils/token_storage.dart';
import '../../domain/entities/account_auth_session.dart';
import '../../domain/entities/account_center_data.dart';
import '../../domain/entities/create_account_result.dart';
import '../../domain/usecases/create_account.dart';
import '../../domain/usecases/get_account_center.dart';
import '../../domain/usecases/skip_interests.dart';
import '../../domain/usecases/switch_account.dart';
import '../../domain/usecases/update_interests.dart';
import '../../domain/usecases/verify_signup_otp.dart';

/// State for the Account Center feature: viewing linked accounts, switching
/// between them, linking an existing account, and creating a new one.
///
/// Deliberately independent from the primary auth provider/usecases — these
/// screens talk to a distinct set of endpoints (`/auth/switchAccount`,
/// `/auth/createAccount`, ...) that must not be entangled with login/signup.
class AccountCenterProvider extends ChangeNotifier {
  AccountCenterProvider(
    this._getAccountCenter,
    this._switchAccount,
    this._createAccount,
    this._verifySignupOtp,
    this._updateInterests,
    this._skipInterests,
  );

  final GetAccountCenter _getAccountCenter;
  final SwitchAccount _switchAccount;
  final CreateAccount _createAccount;
  final VerifySignupOtp _verifySignupOtp;
  final UpdateInterests _updateInterests;
  final SkipInterests _skipInterests;

  AccountCenterData _data = AccountCenterData.empty;
  bool _isLoading = false;
  String? _errorMessage;

  bool _isSubmitting = false;

  /// Result of the most recent `createAccount` call, held so the OTP step
  /// knows which phone/email to verify.
  CreateAccountResult? _pendingNewAccount;
  String? _pendingUnmaskedPhoneNo;
  String? _pendingUnmaskedEmail;

  AccountCenterData get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;
  CreateAccountResult? get pendingNewAccount => _pendingNewAccount;
  String? get pendingUnmaskedPhoneNo => _pendingUnmaskedPhoneNo;
  String? get pendingUnmaskedEmail => _pendingUnmaskedEmail;

  Future<void> loadAccountCenter() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getAccountCenter();
    result.fold(
      (failure) => _errorMessage = failure.message,
      (data) => _data = data,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Switches the active session to [userId] (must be in the same account
  /// group). Persists the new tokens on success.
  Future<bool> switchAccount(int userId) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _switchAccount(userId);
    final success = await result.fold<Future<bool>>(
      (failure) async {
        _errorMessage = failure.message;
        return false;
      },
      (session) async {
        await _persistSession(session);
        return true;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // Note: "Login to your existing account" no longer calls a dedicated
  // link API from here. It reuses the standard LoginPage/OtpVerificationPage
  // flow unmodified — the server auto-links (and switches into) the target
  // account as a side effect of `verify_otp` when it sees the current
  // session's Bearer token attached, which happens automatically.

  /// Creates a new Personal account linked into the current group. On
  /// success, holds onto the result so the OTP step can reference it.
  Future<CreateAccountResult?> createPersonalAccount({
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String email,
    required String dob,
    String? referralCode,
    required bool isAgreeTermsConditions,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _createAccount(
      CreateAccountParams(
        accountType: 'Personal',
        firstName: firstName,
        lastName: lastName,
        phoneNo: phoneNo,
        email: email,
        dob: dob,
        referralCode: referralCode,
        isAgreeTermsConditions: isAgreeTermsConditions,
      ),
    );

    CreateAccountResult? createdAccount;
    result.fold((failure) => _errorMessage = failure.message, (account) {
      createdAccount = account;
      _pendingNewAccount = account;
      // The API echoes back a masked phone/email; keep the unmasked
      // values the user actually submitted for the verify step.
      _pendingUnmaskedPhoneNo = phoneNo;
      _pendingUnmaskedEmail = email;
    });

    _isSubmitting = false;
    notifyListeners();
    return createdAccount;
  }

  /// Verifies the phone + email OTP for the account just created and
  /// switches the active session into it.
  Future<bool> verifyNewAccountOtp({
    required String phoneNo,
    required String email,
    required String phoneOtp,
    required String emailOtp,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _verifySignupOtp(
      VerifySignupOtpParams(
        phoneNo: phoneNo,
        email: email,
        phoneOtp: phoneOtp,
        emailOtp: emailOtp,
      ),
    );

    final success = await result.fold<Future<bool>>(
      (failure) async {
        _errorMessage = failure.message;
        return false;
      },
      (session) async {
        await _persistSession(session);
        return true;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  Future<bool> saveInterests(List<String> interests) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _updateInterests(interests);
    final success = result.fold((failure) {
      _errorMessage = failure.message;
      return false;
    }, (_) => true);

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  Future<bool> skipInterests() async {
    _isSubmitting = true;
    notifyListeners();

    final result = await _skipInterests();
    final success = result.fold((_) => false, (_) => true);

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  void clearPendingNewAccount() {
    _pendingNewAccount = null;
    _pendingUnmaskedPhoneNo = null;
    _pendingUnmaskedEmail = null;
  }

  Future<void> _persistSession(AccountAuthSession session) async {
    await TokenStorage.saveAccessToken(session.accessToken);
    await TokenStorage.saveRefreshToken(session.refreshToken);
    await TokenStorage.saveUserId(session.userId.toString());
    if (session.mongoId != null) {
      await TokenStorage.saveMongoUserId(session.mongoId!);
    }
    await TokenStorage.saveFirstName(session.firstName);
    await TokenStorage.saveLastName(session.lastName);
    if (session.userImage != null) {
      await TokenStorage.saveProfileImage(session.userImage!);
    }
  }
}
