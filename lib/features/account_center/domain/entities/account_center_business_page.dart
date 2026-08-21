/// Business page entry inside the Account Center. Business page creation
/// isn't wired up yet server-side (the API returns an empty list today), so
/// this only carries the fields needed to render a row if any ever appear.
class AccountCenterBusinessPage {
  const AccountCenterBusinessPage({
    required this.pageId,
    required this.name,
    required this.image,
  });

  final int pageId;
  final String name;
  final String? image;
}
