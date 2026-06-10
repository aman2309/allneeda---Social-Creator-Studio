import 'dart:async';
import 'package:flutter/foundation.dart';
import 'firebase_comment_service.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_live_comment_list.dart';

/// Manages live comments state and provides reactive updates
class CommentManager extends ChangeNotifier {
  final FirebaseCommentService _firebaseService = FirebaseCommentService();
  StreamSubscription<List<LiveComment>>? _commentsSubscription;

  List<LiveComment> _comments = [];
  bool _isInitialized = false;
  String? _currentLiveId;

  List<LiveComment> get comments => _comments;
  int get commentCount =>
      _comments.where((c) => c.type == LiveInteractionType.comment).length;
  bool get isInitialized => _isInitialized;

  /// Count of hearts (derived from comments where type is heart)
  int get heartCount =>
      _comments.where((c) => c.type == LiveInteractionType.heart).length;

  /// Count of gifts (derived from comments where type is gift)
  int get giftCount =>
      _comments.where((c) => c.type == LiveInteractionType.gift).length;

  /// Count of rose gifts
  int get roseCount =>
      _comments.where((c) =>
          c.type == LiveInteractionType.gift &&
          (c.giftType?.toLowerCase() == 'rose')).length;

  /// Count of diamond gifts
  int get diamondCount =>
      _comments.where((c) =>
          c.type == LiveInteractionType.gift &&
          (c.giftType?.toLowerCase() == 'diamond')).length;

  /// Initialize for a specific live session
  Future<void> initializeForLive(String liveId) async {
    if (_currentLiveId == liveId && _isInitialized) return;

    // Clean up previous session
    await _cleanup();

    _currentLiveId = liveId;

    try {
      await _firebaseService.initialize();

      // Listen to comments stream (includes comments, hearts, gifts)
      _commentsSubscription = _firebaseService.getCommentsStream(liveId).listen(
        (comments) {
          _comments = comments;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Error listening to comments: $error');
        },
      );

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to initialize comment manager: $e');
      rethrow;
    }
  }

  /// Add a new comment
  Future<void> addComment({
    required String userName,
    required String message,
    String? userAvatarUrl,
    String? userId,
  }) async {
    if (!_isInitialized || _currentLiveId == null) {
      throw Exception('Comment manager not initialized');
    }

    await _firebaseService.addComment(
      liveId: _currentLiveId!,
      userName: userName,
      message: message,
      userAvatarUrl: userAvatarUrl,
      userId: userId,
    );
  }

  /// Send a heart reaction
  Future<void> sendHeart({
    required String userName,
    String? userAvatarUrl,
    String? userId,
  }) async {
    if (!_isInitialized || _currentLiveId == null) {
      throw Exception('Comment manager not initialized');
    }

    await _firebaseService.addHeart(
      liveId: _currentLiveId!,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      userId: userId,
    );
  }

  /// Send a gift reaction
  Future<void> sendGift({
    required String userName,
    String? userAvatarUrl,
    String? userId,
    String giftType = 'rose',
  }) async {
    if (!_isInitialized || _currentLiveId == null) {
      throw Exception('Comment manager not initialized');
    }

    await _firebaseService.addGift(
      liveId: _currentLiveId!,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      userId: userId,
      giftType: giftType,
    );
  }

  /// Delete a comment (admin function)
  Future<void> deleteComment(String commentId) async {
    if (!_isInitialized || _currentLiveId == null) return;

    await _firebaseService.deleteComment(_currentLiveId!, commentId);
  }

  /// Clear all comments (when live ends)
  Future<void> clearComments() async {
    if (!_isInitialized || _currentLiveId == null) return;

    await _firebaseService.clearComments(_currentLiveId!);
    _comments.clear();
    notifyListeners();
  }

  /// Clean up resources
  Future<void> _cleanup() async {
    await _commentsSubscription?.cancel();
    _commentsSubscription = null;
    _comments.clear();
    _isInitialized = false;
    _currentLiveId = null;
  }

  @override
  void dispose() {
    _cleanup();
    _firebaseService.dispose();
    super.dispose();
  }
}