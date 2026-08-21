import 'account_center_account.dart';
import 'account_center_business_page.dart';

/// Full payload for `GET /user/accountCenter`.
class AccountCenterData {
  const AccountCenterData({
    required this.personalAccounts,
    required this.creatorAccounts,
    required this.partnerAccounts,
    required this.businessPages,
  });

  final List<AccountCenterAccount> personalAccounts;
  final List<AccountCenterAccount> creatorAccounts;
  final List<AccountCenterAccount> partnerAccounts;
  final List<AccountCenterBusinessPage> businessPages;

  static const empty = AccountCenterData(
    personalAccounts: [],
    creatorAccounts: [],
    partnerAccounts: [],
    businessPages: [],
  );
}
