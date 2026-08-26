import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';

/// Firebase service for handling live stream comments using Cloud Firestore
class FirebaseCommentService {
  static final FirebaseCommentService _instance =
      FirebaseCommentService._internal();
  factory FirebaseCommentService() => _instance;
  FirebaseCommentService._internal();

  FirebaseFirestore? _firestore;
  bool _isInitialized = false;

  /// Initialize Firebase
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await Firebase.initializeApp();
      _firestore = FirebaseFirestore.instance;
      // Enable offline persistence
      _firestore!.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      _isInitialized = true;
      debugPrint('Firebase Comment Service initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize Firebase: $e');
      rethrow;
    }
  }

  /// Get real-time comments stream for a live session
  Stream<List<LiveComment>> getCommentsStream(String liveId) {
    if (!_isInitialized || _firestore == null) {
      return Stream.value([]);
    }

    return _firestore!
        .collection('live_comments')
        .doc(liveId)
        .collection('comments')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          final comments = <LiveComment>[];
          for (var doc in snapshot.docs) {
            try {
              final data = doc.data();
              final typeStr = data['type']?.toString() ?? 'comment';
              final type = switch (typeStr) {
                'heart' => LiveInteractionType.heart,
                'gift' => LiveInteractionType.gift,
                _ => LiveInteractionType.comment,
              };
              comments.add(
                LiveComment(
                  id: doc.id,
                  userName: data['userName']?.toString() ?? 'Anonymous',
                  message: data['message']?.toString() ?? '',
                  userAvatarUrl: data['userAvatarUrl']?.toString(),
                  type: type,
                  giftType: data['giftType']?.toString(),
                ),
              );
            } catch (e) {
              debugPrint('Error parsing comment: $e');
            }
          }
          return comments;
        });
  }

  /// Delete a comment (admin/moderator function)
  Future<void> deleteComment(String liveId, String commentId) async {
    if (!_isInitialized || _firestore == null) return;

    try {
      await _firestore!
          .collection('live_comments')
          .doc(liveId)
          .collection('comments')
          .doc(commentId)
          .delete();
      debugPrint('Comment deleted successfully');
    } catch (e) {
      debugPrint('Failed to delete comment: $e');
      rethrow;
    }
  }

  /// Clear all comments for a live session (when live ends)
  Future<void> clearComments(String liveId) async {
    if (!_isInitialized || _firestore == null) return;

    try {
      // Delete all comments in the subcollection
      final commentsSnapshot = await _firestore!
          .collection('live_comments')
          .doc(liveId)
          .collection('comments')
          .get();

      final batch = _firestore!.batch();
      for (var doc in commentsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Optionally delete the parent document
      await _firestore!.collection('live_comments').doc(liveId).delete();

      debugPrint('Comments cleared successfully');
    } catch (e) {
      debugPrint('Failed to clear comments: $e');
    }
  }

  /// Get comment count for a live session
  Stream<int> getCommentCount(String liveId) {
    if (!_isInitialized || _firestore == null) {
      return Stream.value(0);
    }

    return _firestore!
        .collection('live_comments')
        .doc(liveId)
        .collection('comments')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Dispose resources
  void dispose() {
    // Firestore handles connection management automatically
    _isInitialized = false;
  }
}
