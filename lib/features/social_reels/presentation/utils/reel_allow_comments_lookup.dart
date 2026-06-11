import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists posts where comments were disabled at create time.
/// The feed API often omits [Reel.allowComments], so we keep a local allow-list.
class ReelAllowCommentsLookup {
  ReelAllowCommentsLookup._();

  static final ReelAllowCommentsLookup instance = ReelAllowCommentsLookup._();

  static const _storageKey = 'social_reels_comments_disabled_post_ids_v1';

  final Set<int> _disabledRealPostIds = {};
  bool _loaded = false;

  /// Whether the comment action should appear for [reel].
  bool commentsEnabled(Reel reel) {
    if (reel.allowComments == false) return false;
    final postId = reel.realPostId;
    if (postId != null && _disabledRealPostIds.contains(postId)) return false;
    return true;
  }

  bool isDisabled(int realPostId) => _disabledRealPostIds.contains(realPostId);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_storageKey);
      if (raw != null) {
        for (final id in raw) {
          final parsed = int.tryParse(id);
          if (parsed != null) _disabledRealPostIds.add(parsed);
        }
      }
    } catch (_) {
      // Ignore cache read errors.
    }
    _loaded = true;
  }

  Future<void> disable(int realPostId) async {
    await ensureLoaded();
    if (!_disabledRealPostIds.add(realPostId)) return;
    await _persist();
  }

  Future<void> enable(int realPostId) async {
    await ensureLoaded();
    if (!_disabledRealPostIds.remove(realPostId)) return;
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _storageKey,
        _disabledRealPostIds.map((e) => e.toString()).toList(),
      );
    } catch (_) {
      // Ignore cache write errors.
    }
  }

  List<Reel> applyToReels(List<Reel> reels) {
    return reels.map((reel) {
      if (reel.allowComments == false) {
        final postId = reel.realPostId;
        if (postId != null) {
          _disabledRealPostIds.add(postId);
        }
        return reel;
      }
      final postId = reel.realPostId;
      if (postId != null && _disabledRealPostIds.contains(postId)) {
        if (reel is ReelModel) {
          return reel.copyWithAllowComments(false);
        }
      }
      return reel;
    }).toList();
  }

  Future<void> syncPersistedDisabledIds() => _persist();
}
