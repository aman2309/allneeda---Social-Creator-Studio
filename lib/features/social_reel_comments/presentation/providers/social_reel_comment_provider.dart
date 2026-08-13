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
  final bool _isCreating = false;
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
  int _optimisticTopLevelCount = 0;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isCreating => _isCreating;
  Failure? get error => _error;
  String? get createError => _createError;
  List<ReelComment> get comments => _comments;
  PaginationModel? get pagination => _pagination;
  int get totalCommentCount =>
      (_pagination?.totalItems ?? _comments.length) + _optimisticTopLevelCount;

  List<ReelComment> _topLevelNewestFirst(Iterable<ReelComment> comments) {
    final result = comments.where((comment) => !comment.isReply).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  bool _isServerVersionOf(ReelComment pending, ReelComment server) {
    if (pending.commentText != server.commentText ||
        pending.commentId != server.commentId ||
        (pending.url.isNotEmpty && pending.url != server.url) ||
        (pending.emozi.isNotEmpty && pending.emozi != server.emozi)) {
      return false;
    }
    return server.createdAt.difference(pending.createdAt).abs() <
        const Duration(minutes: 2);
  }

  List<ReelComment> _reconcilePending(
    List<ReelComment> current,
    List<ReelComment> server,
  ) {
    final pending = current
        .where((comment) => comment.id.startsWith('pending-'))
        .toList();
    final availableServerItems = [...server];
    final unmatchedPending = <ReelComment>[];
    var reconciledCount = 0;
    for (final candidate in pending) {
      final matchIndex = availableServerItems.indexWhere(
        (item) => _isServerVersionOf(candidate, item),
      );
      if (matchIndex < 0) {
        unmatchedPending.add(candidate);
        continue;
      }
      availableServerItems.removeAt(matchIndex);
      if (candidate.commentId == null) reconciledCount++;
    }
    if (reconciledCount > 0) {
      _optimisticTopLevelCount = (_optimisticTopLevelCount - reconciledCount)
          .clamp(0, 1 << 30);
    }
    return [...unmatchedPending, ...server];
  }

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
        final serverComments = _topLevelNewestFirst(response.data);
        _comments = _topLevelNewestFirst(
          _reconcilePending(_comments, serverComments),
        );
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
        final knownIds = _comments.map((comment) => comment.id).toSet();
        _comments.addAll(
          _topLevelNewestFirst(
            response.data.where((comment) => !knownIds.contains(comment.id)),
          ),
        );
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
        // Keep optimistic rows visible until the refreshed server response
        // contains their persisted counterpart.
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

  Future<bool> likeComment(
    int realPostCommentId, {
    String? currentUserId,
  }) async {
    final result = await _likeReelComment(realPostCommentId);

    return result.fold(
      (failure) async {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) async {
        return true;
      },
    );
  }

  Future<bool> dislikeComment(
    int realPostCommentId, {
    String? currentUserId,
  }) async {
    final result = await _dislikeReelComment(realPostCommentId);

    return result.fold(
      (failure) async {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) async {
        return true;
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

        // Keep optimistic replies in-place until their server version arrives.
        _repliesMap[commentId] = _reconcilePending(
          _repliesMap[commentId] ?? const [],
          response.data,
        );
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
    // Refresh in place so an expanded thread never flashes empty.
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
    _optimisticTopLevelCount++;
    notifyListeners();
    return tempId;
  }

  /// Remove optimistic comment on API failure.
  void removeOptimisticComment(String tempId) {
    final removed = _comments.where((comment) => comment.id == tempId).length;
    _comments.removeWhere((c) => c.id == tempId);
    if (removed > 0) {
      _optimisticTopLevelCount = (_optimisticTopLevelCount - removed).clamp(
        0,
        1 << 30,
      );
    }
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
