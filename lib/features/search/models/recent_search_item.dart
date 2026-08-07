class RecentSearchItem {
  final int searchId;
  final String keyword;
  final String searchType;
  final DateTime searchedAt;

  RecentSearchItem({
    required this.searchId,
    required this.keyword,
    required this.searchType,
    required this.searchedAt,
  });

  factory RecentSearchItem.fromJson(Map<String, dynamic> j) => RecentSearchItem(
        searchId: j['search_id'] as int? ?? 0,
        keyword: j['keyword'] as String? ?? '',
        searchType: j['searchType'] as String? ?? 'all',
        searchedAt: j['searched_at'] != null 
            ? DateTime.tryParse(j['searched_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}
