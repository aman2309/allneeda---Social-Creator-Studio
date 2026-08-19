/// Business page entry inside the Account Center. Business page creation
/// isn't wired up yet server-side (the API returns an empty list today), so
/// this only carries the fields needed to render a row if any ever appear.
class AccountCenterBusinessPageModel {
  const AccountCenterBusinessPageModel({
    required this.pageId,
    required this.name,
    required this.image,
  });

  final int pageId;
  final String name;
  final String? image;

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
