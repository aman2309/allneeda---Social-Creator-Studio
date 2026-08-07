import 'search_result_item.dart';

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> j) => Pagination(
        currentPage: j['currentPage'] as int? ?? 1,
        totalPages: j['totalPages'] as int? ?? 1,
        totalItems: j['totalItems'] as int? ?? 0,
        itemsPerPage: j['itemsPerPage'] as int? ?? 20,
        hasNextPage: j['hasNextPage'] as bool? ?? false,
        hasPrevPage: j['hasPrevPage'] as bool? ?? false,
      );
}

class SearchAllSection<T> {
  final List<T> items;
  final int totalItems;
  SearchAllSection({required this.items, required this.totalItems});
}

class SearchAllResult {
  final SearchAllSection<UserResult> users;
  final SearchAllSection<SoundResult> sounds;
  final SearchAllSection<VideoResult> videos;
  final SearchAllSection<HashtagResult> hashtags;

  SearchAllResult({
    required this.users, 
    required this.sounds, 
    required this.videos, 
    required this.hashtags,
  });

  factory SearchAllResult.fromJson(Map<String, dynamic> j) {
    SearchAllSection<T> section<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      final s = j[key] as Map<String, dynamic>?;
      if (s == null) return SearchAllSection<T>(items: [], totalItems: 0);
      
      return SearchAllSection<T>(
        items: (s['items'] as List? ?? [])
            .map((e) => fromJson(e as Map<String, dynamic>))
            .toList(),
        totalItems: s['totalItems'] as int? ?? 0,
      );
    }

    return SearchAllResult(
      users: section('users', UserResult.fromJson),
      sounds: section('sounds', SoundResult.fromJson),
      videos: section('videos', VideoResult.fromJson),
      hashtags: section('hashtags', HashtagResult.fromJson),
    );
  }
}
