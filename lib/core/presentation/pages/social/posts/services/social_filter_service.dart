import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/constants/deepar_effects.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_filter_row.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/ar_objects_bottom_sheet.dart'
    show ArObjectItem;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/get_all_ar_objects.dart';

/// Service to fetch and combine all filters (effects + AR objects)
class SocialFilterService {
  SocialFilterService._();
  static final SocialFilterService instance = SocialFilterService._();

  List<FilterItem>? _cachedFilters;
  bool _isLoading = false;

  /// Get all filters (effects + AR objects) without categories
  Future<List<FilterItem>> getAllFilters() async {
    if (_cachedFilters != null) {
      return List.from(_cachedFilters!);
    }

    if (_isLoading) {
      // Wait for ongoing load
      await Future.delayed(const Duration(milliseconds: 100));
      if (_cachedFilters != null) {
        return List.from(_cachedFilters!);
      }
    }

    _isLoading = true;

    try {
      final allFilters = <FilterItem>[];

      // Add "no filter" / capture state as the very first item
      allFilters.add(FilterItem.fromEffect(_createEffectItem('none')));

      // Add all effects
      final allEffectIds = <String>[];
      // Add special effects first (vote, emotions). AR quick-filter hidden for now.
      allEffectIds.addAll(['vote', 'emotions']);
      // allEffectIds.add('ar'); // Re-enable for 3rd capture-row AR / Try-AR button
      // Add DeepAR effects
      allEffectIds.addAll(DeepAREffects.getAllEffectIds());
      
      for (final effectId in allEffectIds) {
        final effect = _createEffectItem(effectId);
        allFilters.add(FilterItem.fromEffect(effect));
      }

      // Add all AR objects with a single API call (cached per app session)
      try {
        final getAllArObjects = sl<GetAllArObjects>();
        final objectsResult = await getAllArObjects(
          const GetAllArObjectsParams(page: 1, limit: 10),
        );

        objectsResult.fold(
          (failure) {
            debugPrint('Failed to load AR objects: $failure');
          },
          (objectsResponse) {
            for (final arObjectModel in objectsResponse.data) {
              final arObject = ArObjectItem(
                id: arObjectModel.arId.toString(),
                name: arObjectModel.name,
                image: arObjectModel.thumbnailUrl.isNotEmpty
                    ? arObjectModel.thumbnailUrl
                    : arObjectModel.image,
                categoryId: arObjectModel.arCategorysId.arCategorysId,
                objectUrl: arObjectModel.image,
              );
              allFilters.add(FilterItem.fromArObject(arObject));
            }
          },
        );
      } catch (e) {
        debugPrint('Error loading AR objects: $e');
      }

      _cachedFilters = allFilters;
      _isLoading = false;
      return List.from(allFilters);
    } catch (e) {
      debugPrint('Error loading filters: $e');
      _isLoading = false;
      return [];
    }
  }

  EffectItem _createEffectItem(String id) {
    if (id == 'none') {
      return const EffectItem(
        id: 'none',
        name: 'None',
        imagePath: '',
        backgroundColor: Color(0xFF2A2A2A),
      );
    }

    final name = DeepAREffects.getEffectName(id);
    String imagePath;

    // Old effects (emotions, vote, ar) - keep original thumbnails
    if (id == 'emotions' || id == 'vote' || id == 'ar') {
      imagePath = 'assets/images/social/effect_$id.png';
    } else {
      // DeepAR effects - use thumbnails from deepar_effects/image folder
      final thumbnailMap = {
        'beauty': 'flower_face.png',
        'puppy': 'Elephant_Trunk.png',
        'rainy': 'burning_effect.png',
        'hearts': '8bitHearts.png',
        'fire': 'Fire_Effect.png',
        'flower': 'flower_face.png',
        'galaxy': 'Hope.png',
        'hope': 'Hope.png',
        'humanoid': 'Humanoid.png',
        'neon_horns': 'Neon_Devil_Horns.png',
        'pingpong': 'Ping_Pong.png',
        'snail': 'Snail.png',
        'splitview': 'Split_View_Look.jpg',
        'stallone': 'Stallone.png',
        'vendetta': 'Vendetta_Mask.png',
      };

      final thumbnailFile = thumbnailMap[id] ?? '8bitHearts.png';
      imagePath = 'assets/deepar_effects/image/$thumbnailFile';
    }

    return EffectItem(id: id, name: name, imagePath: imagePath);
  }

  void clearCache() {
    _cachedFilters = null;
  }
}
