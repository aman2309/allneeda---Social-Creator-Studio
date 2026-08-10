import 'package:mr_amani_customer_app/core/template_api/template_model.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/social_media_live.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_rooms/data/models/room_model.dart';

/// In-memory cache for the signed-in user's profile grid content.
/// Avoids shimmer reloads when returning from bottom navigation or switching tabs.
class ProfileContentCache {
  ProfileContentCache._();

  static const Duration _ttl = Duration(minutes: 10);

  static List<ReelModel>? posts;
  static List<RoomModel>? rooms;
  static List<ReelModel>? savedReels;
  static List<ReelDraftModel>? drafts;
  static List<TemplateModel>? savedTemplates;
  static List<SocialMediaLive>? savedLives;
  static List<SocialMediaLive>? highlightedLives;
  static DateTime? _cachedAt;

  static bool get hasData =>
      posts != null ||
      rooms != null ||
      savedReels != null ||
      drafts != null ||
      savedLives != null;

  static bool get isValid {
    if (_cachedAt == null || !hasData) return false;
    return DateTime.now().difference(_cachedAt!) < _ttl;
  }

  static void save({
    List<ReelModel>? posts,
    List<RoomModel>? rooms,
    List<ReelModel>? savedReels,
    List<ReelDraftModel>? drafts,
    List<TemplateModel>? savedTemplates,
    List<SocialMediaLive>? savedLives,
    List<SocialMediaLive>? highlightedLives,
  }) {
    if (posts != null) ProfileContentCache.posts = List<ReelModel>.from(posts);
    if (rooms != null) ProfileContentCache.rooms = List<RoomModel>.from(rooms);
    if (savedReels != null) {
      ProfileContentCache.savedReels = List<ReelModel>.from(savedReels);
    }
    if (drafts != null) {
      ProfileContentCache.drafts = List<ReelDraftModel>.from(drafts);
    }
    if (savedTemplates != null) {
      ProfileContentCache.savedTemplates = List<TemplateModel>.from(
        savedTemplates,
      );
    }
    if (savedLives != null) {
      ProfileContentCache.savedLives = List<SocialMediaLive>.from(savedLives);
    }
    if (highlightedLives != null) {
      ProfileContentCache.highlightedLives = List<SocialMediaLive>.from(
        highlightedLives,
      );
    }
    _cachedAt = DateTime.now();
  }

  static void clear() {
    posts = null;
    rooms = null;
    savedReels = null;
    drafts = null;
    savedTemplates = null;
    savedLives = null;
    highlightedLives = null;
    _cachedAt = null;
  }
}
