import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_repository.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';

/// Manages live comments state and provides reactive updates
class CommentManager extends ChangeNotifier {
  final SocialMediaLiveRepository _socialMediaLiveRepository;
  final LiveSocketService _socketService;

  CommentManager(this._socialMediaLiveRepository, this._socketService);

  List<LiveComment> _comments = [];
  bool _isInitialized = false;
  String? _currentLiveId;
  int? _socialMediaLiveId;
  bool _isSending = false;

  StreamSubscription? _commentSub;
  StreamSubscription? _likeSub;
  StreamSubscription? _giftSub;

  List<LiveComment> get comments => _comments;
  int get commentCount =>
      _comments.where((c) => c.type == LiveInteractionType.comment).length;
  bool get isInitialized => _isInitialized;
  bool get isSending => _isSending;
  int? get socialMediaLiveId => _socialMediaLiveId;

  /// Count of hearts (derived from comments where type is heart)
  int get heartCount =>
      _comments.where((c) => c.type == LiveInteractionType.heart).length;

  /// Count of gifts (derived from comments where type is gift)
  int get giftCount =>
      _comments.where((c) => c.type == LiveInteractionType.gift).length;

  /// Count of rose gifts
  int get roseCount => _comments
      .where(
        (c) =>
            c.type == LiveInteractionType.gift &&
            (c.giftType?.toLowerCase() == 'rose'),
      )
      .length;

  /// Count of diamond gifts
  int get diamondCount => _comments
      .where(
        (c) =>
            c.type == LiveInteractionType.gift &&
            (c.giftType?.toLowerCase() == 'diamond'),
      )
      .length;

  /// Initialize for a specific live session
  Future<void> initializeForLive(
    String liveId, {
    required int socialMediaLiveId,
  }) async {
    if (_currentLiveId == liveId &&
        _socialMediaLiveId == socialMediaLiveId &&
        _isInitialized) {
      return;
    }

    debugPrint('[LIVE_COMMENT_MANAGER][SUBSCRIBE] manager=${identityHashCode(this)} liveId=$liveId socialMediaLiveId=$socialMediaLiveId');

    // Clean up previous session
    await _cleanup();

    _currentLiveId = liveId;
    _socialMediaLiveId = socialMediaLiveId;

    _commentSub = _socketService.comments.listen((event) {
      debugPrint('[LIVE_COMMENT_MANAGER][RECEIVE] manager=${identityHashCode(this)} currentSocialMediaLiveId=$_socialMediaLiveId commentId=${event.commentId}');
      
      // Since we don't have liveId in the event payload, we rely on the fact that
      // the socket is joined to exactly one room.
      
      // Deduplicate comments
      final commentIdStr = event.commentId.toString();
      final exists = _comments.any((c) => c.id == commentIdStr);
      if (!exists) {
        final comment = LiveComment(
          id: commentIdStr,
          userName: '${event.firstName} ${event.lastName}'.trim(),
          message: event.commentText,
          userAvatarUrl: event.userImage,
          type: LiveInteractionType.comment,
        );
        
        // Remove any optimistic temp comment with same text from same user if it exists
        _comments.removeWhere((c) => 
          c.id.startsWith('temp_') && 
          c.message == event.commentText && 
          c.userName == comment.userName
        );

        _comments.add(comment);
        debugPrint('[LIVE_COMMENT_MANAGER][UPDATE] manager=${identityHashCode(this)} comments=${_comments.length}');
        notifyListeners();
      } else {
        debugPrint('[LIVE_COMMENT_MANAGER][DEDUPLICATE] manager=${identityHashCode(this)} commentId=${event.commentId}');
      }
    });

    _likeSub = _socketService.likes.listen((event) {
      debugPrint('[LIVE_LIKE_MANAGER][RECEIVE] manager=${identityHashCode(this)} likeId=${event.likeId}');
      // Deduplicate likes
      final exists = _comments.any((c) => c.id == 'like_${event.likeId}');
      if (!exists) {
        final heart = LiveComment(
          id: 'like_${event.likeId}',
          userName: event.firstName + ' ' + event.lastName,
          message: 'sent a heart ❤️',
          userAvatarUrl: event.userImage,
          type: LiveInteractionType.heart,
        );
        _comments.add(heart);
        notifyListeners();
      }
    });

    _giftSub = _socketService.gifts.listen((event) {
      debugPrint('[LIVE_GIFT_MANAGER][RECEIVE] manager=${identityHashCode(this)} giftName=${event.giftName}');
      // Deduplicate gifts
      final id = event.transactionId ?? 'gift_${DateTime.now().millisecondsSinceEpoch}';
      final exists = _comments.any((c) => c.id == id);
      if (!exists) {
        final gift = LiveComment(
          id: id,
          userName: event.senderName,
          message: 'sent a ${event.giftName} ${event.emoji}',
          userAvatarUrl: null,
          type: LiveInteractionType.gift,
          giftType: event.giftName,
        );
        _comments.add(gift);
        notifyListeners();
      }
    });

    _isInitialized = true;
    notifyListeners();
  }

  /// Add a new comment via REST API
  Future<void> addComment({
    required String userName,
    required String message,
    String? userAvatarUrl,
    String? userId,
  }) async {
    debugPrint('CommentManager: addComment called. '
        'initialized=$_isInitialized, liveId=$_socialMediaLiveId');

    if (!_isInitialized || _socialMediaLiveId == null) {
      debugPrint('CommentManager: Error - Not initialized');
      throw Exception('Comment manager not initialized');
    }

    if (_isSending) return;

    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    _isSending = true;
    notifyListeners();

    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final localComment = LiveComment(
      id: tempId,
      userName: userName,
      message: trimmed,
      userAvatarUrl: userAvatarUrl,
      type: LiveInteractionType.comment,
    );

    try {
      _comments.add(localComment);
      notifyListeners();

      final success = await _socialMediaLiveRepository.sendLiveComment(
        liveId: _socialMediaLiveId!,
        commentId: 0, // Root comment
        commentText: trimmed,
      );

      if (!success) {
        debugPrint('CommentManager: Failed to send comment (API returned false)');
        _comments.removeWhere((c) => c.id == tempId);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to send comment: $e');
      _comments.removeWhere((c) => c.id == tempId);
      notifyListeners();
      rethrow;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  /// Send a heart reaction via REST API
  Future<void> sendHeart({
    required String userName,
    String? userAvatarUrl,
    String? userId,
  }) async {
    if (!_isInitialized || _socialMediaLiveId == null) {
      throw Exception('Comment manager not initialized');
    }

    try {
      await _socialMediaLiveRepository.sendLiveLike(
        liveId: _socialMediaLiveId!,
        status: true,
      );

      // Local post-success update
      final localHeart = LiveComment(
        id: 'temp_heart_${DateTime.now().millisecondsSinceEpoch}',
        userName: userName,
        message: 'sent a heart ❤️',
        userAvatarUrl: userAvatarUrl,
        type: LiveInteractionType.heart,
      );
      _comments.add(localHeart);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to send heart: $e');
    }
  }

  /// Send a gift reaction
  Future<void> sendGift({
    required String userName,
    String? userAvatarUrl,
    String? userId,
    String giftType = 'rose',
  }) async {
    if (!_isInitialized || _socialMediaLiveId == null) {
      throw Exception('Comment manager not initialized');
    }

    // Gift logic uses SocialMediaLiveRepository too
    final success = await _socialMediaLiveRepository.giveVirtualCoin(
      liveId: _socialMediaLiveId!,
      virtualCoin: 1, // Default to 1 for now or pass real cost if available
    );

    if (success) {
      final localGift = LiveComment(
        id: 'temp_gift_${DateTime.now().millisecondsSinceEpoch}',
        userName: userName,
        message: 'sent a $giftType 🎁',
        userAvatarUrl: userAvatarUrl,
        type: LiveInteractionType.gift,
        giftType: giftType,
      );
      _comments.add(localGift);
      notifyListeners();
    }
  }

  /// Delete a comment (admin function)
  Future<void> deleteComment(String commentId) async {
    if (!_isInitialized) return;
    _comments.removeWhere((c) => c.id == commentId);
    notifyListeners();
  }

  /// Clear all comments (when live ends)
  Future<void> clearComments() async {
    if (!_isInitialized) return;
    _comments.clear();
    notifyListeners();
  }

  /// Clean up resources
  Future<void> _cleanup() async {
    _comments.clear();
    _isInitialized = false;
    _currentLiveId = null;
    _socialMediaLiveId = null;
    await _commentSub?.cancel();
    await _likeSub?.cancel();
    await _giftSub?.cancel();
    _commentSub = null;
    _likeSub = null;
    _giftSub = null;
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }
}
