import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/business_tag/domain/repositories/business_tag_repository.dart';
import 'package:mr_amani_customer_app/features/business_tag/domain/usecases/get_all_business_tags.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_business_tag.dart';

/// In-memory cache to resolve business tag ids → names for feed display.
class BusinessTagLookup {
  BusinessTagLookup._();

  static final BusinessTagLookup instance = BusinessTagLookup._();

  final Map<int, String> _nameById = <int, String>{};
  bool _isLoaded = false;
  bool _isLoading = false;

  Future<void> ensureLoaded() async {
    if (_isLoaded || _isLoading) return;
    _isLoading = true;
    try {
      final getAll = sl<GetAllBusinessTags>();
      final result = await getAll(
        const GetAllBusinessTagsParams(page: 1, limit: 500, status: true),
      );
      result.fold((_) {}, (response) {
        _nameById.clear();
        for (final tag in response.data) {
          if (tag.isStatic) continue;
          if (tag.id > 0 && tag.name.trim().isNotEmpty) {
            _nameById[tag.id] = tag.name.trim();
          }
        }
        _isLoaded = true;
      });
    } catch (e) {
      debugPrint('BusinessTagLookup.ensureLoaded: $e');
    } finally {
      _isLoading = false;
    }
  }

  String? nameForId(int id) => _nameById[id];

  List<String> namesForTags(List<ReelBusinessTag> tags) {
    final names = <String>[];
    for (final tag in tags) {
      final resolved = tag.name.trim().isNotEmpty
          ? tag.name.trim()
          : (tag.id > 0 ? (_nameById[tag.id] ?? '') : '');
      if (resolved.isNotEmpty) {
        names.add(resolved);
      }
    }
    return names;
  }
}
