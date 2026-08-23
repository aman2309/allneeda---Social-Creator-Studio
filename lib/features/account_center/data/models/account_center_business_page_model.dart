import '../../domain/entities/account_center_business_page.dart';

/// Business page entry inside the Account Center. Business page creation
/// isn't wired up yet server-side (the API returns an empty list today), so
/// this only carries the fields needed to render a row if any ever appear.
class AccountCenterBusinessPageModel extends AccountCenterBusinessPage {
  const AccountCenterBusinessPageModel({
    required super.pageId,
    required super.name,
    required super.image,
  });

  factory AccountCenterBusinessPageModel.fromJson(Map<String, dynamic> json) {
    return AccountCenterBusinessPageModel(
      pageId: json['page_id'] as int? ?? json['user_id'] as int? ?? 0,
      name:
          json['name'] as String? ??
          json['displayName'] as String? ??
          json['pageName'] as String? ??
          '',
      image: json['image'] as String? ?? json['user_image'] as String?,
    );
  }
}
