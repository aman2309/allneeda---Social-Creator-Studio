import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/comment_user_model.dart';
import '../../data/models/reel_comment_model.dart';
import '../../data/models/reel_comment_response_model.dart';
import '../../domain/entities/reel_comment.dart';
import '../../domain/repositories/social_reel_comment_repository.dart';
import '../../domain/usecases/create_reel_comment.dart';
import '../../domain/usecases/get_all_reel_comments.dart';
import '../../domain/usecases/like_reel_comment.dart';
import '../../domain/usecases/dislike_reel_comment.dart';

/// Provider for social reel comments
class SocialReelCommentProvider extends ChangeNotifier {
  SocialReelCommentProvider(
    this._getAllReelComments,
    this._createReelComment,
    this._likeReelComment,
    this._dislikeReelComment,
    this._repository,
  );

  final GetAllReelComments _getAllReelComments;
  final CreateReelComment _createReelComment;
  final LikeReelComment _likeReelComment;
  final DislikeReelComment _dislikeReelComment;
  final SocialReelCommentRepository _repository;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isCreating = false;
  Failure? _error;
  String? _createError; // Shown as SnackBar, does not replace list
  List<ReelComment> _comments = [];
  PaginationModel? _pagination;
  int? _currentRealPostId;
  // Map to store replies for each comment (key: commentId, value: list of replies)
  final Map<int, List<ReelComment>> _repliesMap = {};
  final Map<int, bool> _repliesLoadingMap = {};
  // Map to track which comment IDs are replies (key: reply comment ID, value: parent comment ID)
  final Map<int, int> _replyToParentMap = {};

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isCreating => _isCreating;
  Failure? get error => _error;
  String? get createError => _createError;
  List<ReelComment> get comments => _comments;
  PaginationModel? get pagination => _pagination;

  Future<void> loadComments({
    int? realPostId,
    int page = 1,
    int limit = 20,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    bool silent = false, // If true, don't show loading state
  }) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      _currentRealPostId = realPostId;
      notifyListeners();
    } else {
      _currentRealPostId = realPostId;
    }

    final params = GetAllReelCommentsParams(
      realPostId: realPostId,
      page: page,
      limit: limit,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    final result = await _getAllReelComments(params);

    result.fold(
      (failure) {
        _error = failure;
        if (!silent) {
          _isLoading = false;
        }
      },
      (response) {
        _comments = response.data;
        _pagination = response.pagination;
        if (!silent) {
          _isLoading = false;
        }
      },
    );

    notifyListeners();
  }

  Future<void> loadMoreComments() async {
    if (_isLoadingMore ||
        _pagination == null ||
        !_pagination!.hasNextPage ||
        _currentRealPostId == null) {
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    final nextPage = (_pagination!.currentPage) + 1;

    final params = GetAllReelCommentsParams(
      realPostId: _currentRealPostId,
      page: nextPage,
      limit: 20,
      search: '',
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
    );

    final result = await _getAllReelComments(params);

    result.fold(
      (failure) {
        _error = failure;
        _isLoadingMore = false;
      },
      (response) {
        _comments.addAll(response.data);
        _pagination = response.pagination;
        _isLoadingMore = false;
      },
    );

    notifyListeners();
  }

  Future<void> createComment({
    required int realPostId,
    required String commentBy,
    required String commentText,
    bool status = true,
    int? commentId, // For replies
    String url = '',
    String emozi = '',
    String? optimisticId, // Temp id to remove on failure
    int? optimisticReplyParentId, // For replies: parent comment id
  }) async {
    _error = null;

    final params = CreateReelCommentParams(
      realPostId: realPostId,
      commentBy: commentBy,
      commentText: commentText,
      status: status,
      commentId: commentId,
      url: url,
      emozi: emozi,
    );

    final result = await _createReelComment(params);

    result.fold(
      (failure) {
        _createError = failure.message;
        if (optimisticId != null) {
          if (optimisticReplyParentId != null) {
            removeOptimisticReply(optimisticReplyParentId, optimisticId);
          } else {
            removeOptimisticComment(optimisticId);
          }
        }
        notifyListeners();
      },
      (_) async {
        // If this is a reply, clear and reload the parent comment's replies
        if (commentId != null) {
          await reloadReplies(commentId);
        }
        // Reload comments silently after successful creation (keep list visible)
        await loadComments(
          realPostId: realPostId,
          page: 1,
          limit: 20,
          status: true,
          sortBy: 'created_at',
          sortOrder: 'desc',
          silent: true, // Silent reload - don't show loading state
        );
      },
    );
  }

  /// Create a reply to a comment
  Future<void> createReply({
    required int realPostId,
    required int commentId, // Parent comment ID
    required String commentBy,
    required String commentText,
    bool status = true,
    String url = '',
    String emozi = '',
    String? optimisticId,
  }) async {
    return createComment(
      realPostId: realPostId,
      commentBy: commentBy,
      commentText: commentText,
      status: status,
      commentId: commentId,
      url: url,
      emozi: emozi,
      optimisticId: optimisticId,
      optimisticReplyParentId: optimisticId != null ? commentId : null,
    );
  }

  Future<void> likeComment(
    int realPostCommentId, {
    String? currentUserId,
  }) async {
    final result = await _likeReelComment(realPostCommentId);

    result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
      },
      (_) async {
        final parentCommentId = _replyToParentMap[realPostCommentId];
        if (parentCommentId != null) {
          await reloadReplies(parentCommentId);
        }
        if (_currentRealPostId != null) {
          loadComments(
            realPostId: _currentRealPostId,
            page: 1,
            limit: 20,
            status: true,
            sortBy: 'created_at',
            sortOrder: 'desc',
            silent: true,
          );
        }
      },
    );
  }

  Future<void> dislikeComment(
    int realPostCommentId, {
    String? currentUserId,
  }) async {
    final result = await _dislikeReelComment(realPostCommentId);

    result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
      },
      (_) async {
        final parentCommentId = _replyToParentMap[realPostCommentId];
        if (parentCommentId != null) {
          await reloadReplies(parentCommentId);
        }
        if (_currentRealPostId != null) {
          loadComments(
            realPostId: _currentRealPostId,
            page: 1,
            limit: 20,
            status: true,
            sortBy: 'created_at',
            sortOrder: 'desc',
            silent: true,
          );
        }
      },
    );
  }

  /// Get replies for a specific comment
  List<ReelComment> getReplies(int commentId) {
    return _repliesMap[commentId] ?? [];
  }

  /// Check if replies are being loaded for a comment
  bool isLoadingReplies(int commentId) {
    return _repliesLoadingMap[commentId] ?? false;
  }

  /// Load replies for a specific comment
  /// [forceReload] if true, will reload even if already cached
  Future<void> loadReplies(int commentId, {bool forceReload = false}) async {
    // If replies are already loaded and not forcing reload, don't reload
    if (!forceReload && _repliesMap.containsKey(commentId)) {
      return;
    }

    _repliesLoadingMap[commentId] = true;
    notifyListeners();

    final result = await _repository.getRepliesByCommentId(commentId);

    result.fold(
      (failure) {
        _error = failure;
        _repliesLoadingMap[commentId] = false;
        notifyListeners();
      },
      (response) {
        // Clear old reply mappings for this comment's replies before adding new ones
        final oldReplies = _repliesMap[commentId] ?? [];
        for (final reply in oldReplies) {
          if (reply.realPostCommentId != null) {
            _replyToParentMap.remove(reply.realPostCommentId);
          }
        }

        // Store fresh replies data
        _repliesMap[commentId] = response.data;
        _repliesLoadingMap[commentId] = false;

        // Track which comments are replies (store reply comment ID -> parent comment ID mapping)
        for (final reply in response.data) {
          if (reply.realPostCommentId != null && reply.commentId != null) {
            _replyToParentMap[reply.realPostCommentId!] = reply.commentId!;
          }
        }
        notifyListeners();
      },
    );
  }

  /// Force reload replies for a specific comment (clears cache first)
  Future<void> reloadReplies(int commentId) async {
    // Clear the cache for this comment's replies
    final oldReplies = _repliesMap[commentId] ?? [];
    _repliesMap.remove(commentId);
    _repliesLoadingMap.remove(commentId);

    // Clear reply-to-parent mappings for all replies of this comment
    for (final reply in oldReplies) {
      if (reply.realPostCommentId != null) {
        _replyToParentMap.remove(reply.realPostCommentId);
      }
    }

    // Load replies again with force reload (this will fetch fresh data and rebuild the mappings)
    await loadReplies(commentId, forceReload: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearCreateError() {
    _createError = null;
    notifyListeners();
  }

  /// Add comment optimistically to list for instant UI feedback.
  /// Returns tempId to pass to createComment for rollback on failure.
  String addOptimisticComment({
    required int realPostId,
    required String commentBy,
    required String commentText,
    int? commentId,
    String url = '',
  }) {
    final tempId = 'pending-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    final optimisticComment = ReelCommentModel(
      id: tempId,
      realPostId: realPostId,
      commentBy: commentBy,
      commentText: commentText,
      status: true,
      createdAt: now,
      updatedAt: now,
      commentId: commentId,
      url: url,
      commentByUser: const CommentUserModel(
        id: '',
        firstName: 'You',
        lastName: '',
      ),
    );
    _comments.insert(0, optimisticComment);
    notifyListeners();
    return tempId;
  }

  /// Remove optimistic comment on API failure.
  void removeOptimisticComment(String tempId) {
    _comments.removeWhere((c) => c.id == tempId);
    notifyListeners();
  }

  /// Add optimistic reply to parent's replies list for instant UI feedback.
  String addOptimisticReply({
    required int parentCommentId,
    required String commentBy,
    required String commentText,
    String url = '',
  }) {
    final tempId = 'pending-reply-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    final optimisticReply = ReelCommentModel(
      id: tempId,
      realPostId: _currentRealPostId ?? 0,
      commentBy: commentBy,
      commentText: commentText,
      status: true,
      createdAt: now,
      updatedAt: now,
      commentId: parentCommentId,
      url: url,
      commentByUser: const CommentUserModel(
        id: '',
        firstName: 'You',
        lastName: '',
      ),
    );
    final replies = _repliesMap[parentCommentId] ?? [];
    _repliesMap[parentCommentId] = [optimisticReply, ...replies];
    notifyListeners();
    return tempId;
  }

  /// Remove optimistic reply on API failure.
  void removeOptimisticReply(int parentCommentId, String tempId) {
    final replies = _repliesMap[parentCommentId];
    if (replies != null) {
      _repliesMap[parentCommentId] = replies
          .where((r) => r.id != tempId)
          .toList();
      notifyListeners();
    }
  }
}
