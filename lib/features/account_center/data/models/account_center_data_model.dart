import 'account_center_account_model.dart';
import 'account_center_business_page_model.dart';

/// Full payload for `GET /user/accountCenter`.
class AccountCenterDataModel {
  const AccountCenterDataModel({
    required this.personalAccounts,
    required this.creatorAccounts,
    required this.partnerAccounts,
    required this.businessPages,
  });

  final List<AccountCenterAccountModel> personalAccounts;
  final List<AccountCenterAccountModel> creatorAccounts;
  final List<AccountCenterAccountModel> partnerAccounts;
  final List<AccountCenterBusinessPageModel> businessPages;

  factory AccountCenterDataModel.fromJson(Map<String, dynamic> json) {
    List<AccountCenterAccountModel> parseAccounts(String key) {
      final list = json[key] as List<dynamic>?;
      if (list == null) return const [];
      return list
          .map(
            (e) =>
                AccountCenterAccountModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    }

    final businessPagesList = json['businessPages'] as List<dynamic>?;

    return AccountCenterDataModel(
      personalAccounts: parseAccounts('personalAccounts'),
      creatorAccounts: parseAccounts('creatorAccounts'),
      partnerAccounts: parseAccounts('partnerAccounts'),
      businessPages:
          businessPagesList
              ?.map(
                (e) => AccountCenterBusinessPageModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
    );
  }

  static const empty = AccountCenterDataModel(
    personalAccounts: [],
    creatorAccounts: [],
    partnerAccounts: [],
    businessPages: [],
  );
}
