import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/token_storage.dart';
import '../../data/datasources/account_center_remote_data_source.dart';
import '../../data/models/account_auth_session_model.dart';
import '../../data/models/account_center_data_model.dart';
import '../../data/models/create_account_result_model.dart';

/// State for the Account Center feature: viewing linked accounts, switching
/// between them, linking an existing account, and creating a new one.
///
/// Deliberately independent from the primary auth provider/usecases — these
/// screens talk to a distinct set of endpoints (`/auth/switchAccount`,
/// `/auth/createAccount`, ...) that must not be entangled with login/signup.
class AccountCenterProvider extends ChangeNotifier {
  AccountCenterProvider(this._dataSource);

  final AccountCenterRemoteDataSource _dataSource;

  AccountCenterDataModel _data = AccountCenterDataModel.empty;
  bool _isLoading = false;
  String? _errorMessage;

  bool _isSubmitting = false;

  /// Result of the most recent `createAccount` call, held so the OTP step
  /// knows which phone/email to verify.
  CreateAccountResultModel? _pendingNewAccount;
  String? _pendingUnmaskedPhoneNo;
  String? _pendingUnmaskedEmail;

  AccountCenterDataModel get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;
  CreateAccountResultModel? get pendingNewAccount => _pendingNewAccount;
  String? get pendingUnmaskedPhoneNo => _pendingUnmaskedPhoneNo;
  String? get pendingUnmaskedEmail => _pendingUnmaskedEmail;

  Future<void> loadAccountCenter() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _dataSource.getAccountCenter();
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Failed to load Account Center';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Switches the active session to [userId] (must be in the same account
  /// group). Persists the new tokens on success.
  Future<bool> switchAccount(int userId) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await _dataSource.switchAccount(userId);
      await _persistSession(session);
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to switch account';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Step 1 of "Login to your existing account": sends an OTP to prove
  /// ownership of [phoneNo]. Returns the OTP for dev/testing echo, if any.
  Future<String?> sendLinkAccountOtp(String phoneNo) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _dataSource.sendLinkAccountOtp(phoneNo);
      return result.otp;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e) {
      _errorMessage = 'Failed to send OTP';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Step 2: verifies the OTP and links the account into the current group.
  /// The linked account still needs an explicit [switchAccount] to become
  /// active, per the API's own messaging.
  Future<bool> verifyLinkAccountOtp({
    required String phoneNo,
    required String otp,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dataSource.verifyLinkAccountOtp(phoneNo: phoneNo, otp: otp);
      await loadAccountCenter();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to verify OTP';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Creates a new Personal account linked into the current group. On
  /// success, holds onto the result so the OTP step can reference it.
  Future<CreateAccountResultModel?> createPersonalAccount({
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

    try {
      final result = await _dataSource.createAccount(
        accountType: 'Personal',
        firstName: firstName,
        lastName: lastName,
        phoneNo: phoneNo,
        email: email,
        dob: dob,
        referralCode: referralCode,
        isAgreeTermsConditions: isAgreeTermsConditions,
      );
      _pendingNewAccount = result;
      // The API echoes back a masked phone/email; keep the unmasked values
      // the user actually submitted for the verify step.
      _pendingUnmaskedPhoneNo = phoneNo;
      _pendingUnmaskedEmail = email;
      return result;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e) {
      _errorMessage = 'Failed to create account';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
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

    try {
      final session = await _dataSource.verifySignupOtp(
        phoneNo: phoneNo,
        email: email,
        phoneOtp: phoneOtp,
        emailOtp: emailOtp,
      );
      await _persistSession(session);
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to verify OTP';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> saveInterests(List<String> interests) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _dataSource.updateInterests(interests);
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to save interests';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> skipInterests() async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await _dataSource.skipInterests();
      return true;
    } catch (e) {
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearPendingNewAccount() {
    _pendingNewAccount = null;
    _pendingUnmaskedPhoneNo = null;
    _pendingUnmaskedEmail = null;
  }

  Future<void> _persistSession(AccountAuthSessionModel session) async {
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
