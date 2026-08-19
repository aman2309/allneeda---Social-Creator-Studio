import '../models/account_auth_session_model.dart';
import '../models/account_center_data_model.dart';
import '../models/create_account_result_model.dart';
import '../models/link_account_otp_model.dart';

/// Remote data source for the Account Center feature.
///
/// Kept entirely separate from [AuthRemoteDataSource]: these endpoints live
/// on their own auth-service routes (`/auth/switchAccount`,
/// `/auth/createAccount`, etc.) and must not be mixed with the primary
/// login/signup data source.
abstract class AccountCenterRemoteDataSource {
  /// `GET /user/accountCenter`
  Future<AccountCenterDataModel> getAccountCenter();

  /// `POST /auth/switchAccount`
  Future<AccountAuthSessionModel> switchAccount(int userId);

  /// `POST /auth/linkAccount/sendOtp`
  Future<LinkAccountOtpModel> sendLinkAccountOtp(String phoneNo);

  /// `POST /auth/linkAccount/verify`
  Future<LinkAccountVerifyResultModel> verifyLinkAccountOtp({
    required String phoneNo,
    required String otp,
  });

  /// `POST /auth/createAccount`
  Future<CreateAccountResultModel> createAccount({
    required String accountType,
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String email,
    required String dob,
    String? referralCode,
    required bool isAgreeTermsConditions,
  });

  /// `POST /auth/verifySignupOtp` (public endpoint, no auth header required)
  Future<AccountAuthSessionModel> verifySignupOtp({
    required String phoneNo,
    required String email,
    required String phoneOtp,
    required String emailOtp,
  });

  /// `PUT /user/interests`
  Future<void> updateInterests(List<String> interests);

  /// `PUT /user/interests` with `{ skip: true }`
  Future<void> skipInterests();
}
