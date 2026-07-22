
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/social_reel_comments/presentation/providers/social_reel_comment_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../../services/permission_helper.dart';
import 'package:record/record.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';

class SocialCommentsBottomSheet extends StatefulWidget {
   SocialCommentsBottomSheet({
    super.key,
    this.realPostId,
    this.onCommentAdded,
    this.creatorAvatar,
  });

  final int? realPostId;
  final VoidCallback? onCommentAdded;
  String ? creatorAvatar;


  @override
  State<SocialCommentsBottomSheet> createState() =>
      _SocialCommentsBottomSheetState();
}

class _SocialCommentsBottomSheetState extends State<SocialCommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _commentFocusNode = FocusNode();
  bool _hasLoadedComments = false;
  int? _replyingToCommentId; // Real_Post_Comment_id of comment being replied to
  String? _replyingToUserName; // Username of comment being replied to
  bool _showEmoji = false;
  bool _showGif = false;

  // Image state
  File? _selectedImage;
  bool _isUploadingImage = false;

  // Audio recording state
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _recordedFilePath;
  Duration _recordingDuration = Duration.zero;

  // Store reference to comment provider
  SocialReelCommentProvider? _commentProvider;

  bool _isSendingAudio = false;
  bool _hasSent = false; // prevent double tap

  void _toggleEmojiPicker() {
    setState(() {
      _showEmoji = !_showEmoji;
      if (_showEmoji) _showGif = false;
    });
    if (_showEmoji) {
      FocusScope.of(context).unfocus();
    } else {
      _commentFocusNode.requestFocus();
    }
  }

  void _toggleGifPicker() {
    setState(() {
      _showGif = !_showGif;
      if (_showGif) _showEmoji = false;
    });
    if (_showGif) {
      FocusScope.of(context).unfocus();
    } else {
      _commentFocusNode.requestFocus();
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() {
          _selectedImage = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _onGifSelected(String gifUrl) async {
    if (widget.realPostId == null) return;

    final userId = await _getUserIdFromToken();
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to comment'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final commentProvider = _commentProvider;
    if (commentProvider == null) return;

    setState(() {
      _showGif = false;
    });

    if (_replyingToCommentId != null) {
      await commentProvider.createReply(
        realPostId: widget.realPostId!,
        commentId: _replyingToCommentId!,
        commentBy: userId.toString(),
        commentText: 'GIF',
        status: true,
        emozi: gifUrl,
      );
      setState(() {
        _replyingToCommentId = null;
        _replyingToUserName = null;
      });
    } else {
      await commentProvider.createComment(
        realPostId: widget.realPostId!,
        commentBy: userId.toString(),
        commentText: 'GIF',
        status: true,
        emozi: gifUrl,
      );
    }

    widget.onCommentAdded?.call();
  }

  @override
  void initState() {
    super.initState();
    _commentFocusNode.addListener(() {
      if (_commentFocusNode.hasFocus) {
        setState(() {
          _showEmoji = false;
          _showGif = false;
        });
        // Scroll to bottom when text field gets focus
        Future.delayed(const Duration(milliseconds: 300), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  /// Extract user_id (integer) from JWT token
  Future<int?> _getUserIdFromToken() async {
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = parts[1];
          String normalizedPayload = payload;
          switch (payload.length % 4) {
            case 1:
              normalizedPayload += '===';
              break;
            case 2:
              normalizedPayload += '==';
              break;
            case 3:
              normalizedPayload += '=';
              break;
          }

          final base64Decoded = base64.decode(normalizedPayload);
          final decodedString = utf8.decode(base64Decoded);
          final payloadJson =
              json.decode(decodedString) as Map<String, dynamic>;

          final userIdFromToken = payloadJson['user_id'] as int?;
          if (userIdFromToken != null) {
            return userIdFromToken;
          }
        }
      }
    } catch (e) {
      debugPrint('Error decoding JWT token: $e');
    }

    // Fallback: try to parse stored user ID as integer
    final userIdString = await TokenStorage.getUserId();
    if (userIdString != null && userIdString.isNotEmpty) {
      return int.tryParse(userIdString);
    }

    return null;
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'min' : 'mins'} ago';
    } else {
      return 'Just now';
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    _commentFocusNode.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      // Check microphone permission (no request - use PermissionHelper)
      if (!mounted) return;
      final hasMic = await PermissionHelper.instance.checkForFeature(
        context,
        permission: Permission.microphone,
        featureName: 'recording audio',
      );
      if (!hasMic) return;

      // Get temporary directory for recording
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/audio_comment_$timestamp.m4a';

      // Start recording
      final config = const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 44100,
        bitRate: 128000,
      );
      await _audioRecorder.start(config, path: filePath);

      setState(() {
        _isRecording = true;
        _recordedFilePath = filePath;
        _recordingDuration = Duration.zero;
      });

      // Update duration while recording
      _updateRecordingDuration();
    } catch (e) {
      debugPrint('Error starting recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start recording: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _updateRecordingDuration() {
    if (!_isRecording) return;

    Future.delayed(const Duration(seconds: 1), () {
      if (_isRecording && mounted) {
        setState(() {
          _recordingDuration = _recordingDuration + const Duration(seconds: 1);
        });
        _updateRecordingDuration();
      }
    });
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      if (path != null && mounted) {
        setState(() {
          _isRecording = false;
          _recordedFilePath = path;
        });
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      if (mounted) {
        setState(() {
          _isRecording = false;
        });
      }
    }
  }

  Future<void> _cancelRecording() async {
    try {
      debugPrint("🛑 Cancel recording called");

      await _audioRecorder.stop();

      if (_recordedFilePath != null) {
        final file = File(_recordedFilePath!);
        if (await file.exists()) {
          await file.delete();
          debugPrint("🗑️ Audio file deleted");
        }
      }

      if (mounted) {
        setState(() {
          _isRecording = false;
          _recordedFilePath = null;
          _recordingDuration = Duration.zero;
        });
      }

      debugPrint("✅ Recording state reset");
    } catch (e) {
      debugPrint('❌ Error canceling recording: $e');
    }
  }

  Future<void> _uploadAndCreateAudioComment() async {
    try {
      if (_recordedFilePath == null) return;

      final userId = await _getUserIdFromToken();
      if (userId == null) return;

      final uploadFile = di.sl<UploadFile>();
      final uploadResult = await uploadFile(_recordedFilePath!);

      await uploadResult.fold(
        (failure) async {
          debugPrint("❌ Upload failed");
        },
        (uploadedFile) async {
          final commentProvider = _commentProvider;
          if (commentProvider == null) return;

          if (_replyingToCommentId != null) {
            await commentProvider.createReply(
              realPostId: widget.realPostId!,
              commentId: _replyingToCommentId!,
              commentBy: userId.toString(),
              commentText: 'Audio message',
              status: true,
              url: uploadedFile.url,
            );
          } else {
            await commentProvider.createComment(
              realPostId: widget.realPostId!,
              commentBy: userId.toString(),
              commentText: 'Audio message',
              status: true,
              url: uploadedFile.url,
            );
          }

          widget.onCommentAdded?.call();

          // cleanup
          if (_recordedFilePath != null) {
            final file = File(_recordedFilePath!);
            if (await file.exists()) {
              await file.delete();
            }
          }

          if (mounted) {
            setState(() {
              _recordedFilePath = null;
              _recordingDuration = Duration.zero;
            });
          }
        },
      );
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => di.sl<SocialReelCommentProvider>(),
      child: Consumer<SocialReelCommentProvider>(
        builder: (context, commentProvider, _) {
          // Store provider reference for use outside Consumer context
          _commentProvider = commentProvider;

          // Show SnackBar when comment creation fails (optimistic rollback)
          if (commentProvider.createError != null) {
            final msg = commentProvider.createError;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              commentProvider.clearCreateError();
              if (mounted && msg != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg), backgroundColor: Colors.red),
                );
              }
            });
          }

          // Load comments on first build
          if (!_hasLoadedComments && widget.realPostId != null) {
            _hasLoadedComments = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              commentProvider.loadComments(
                realPostId: widget.realPostId,
                page: 1,
                limit: 20,
                status: true,
                sortBy: 'created_at',
                sortOrder: 'desc',
              );
            });
          }

          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          final screenHeight = MediaQuery.of(context).size.height;
          final maxHeight = screenHeight * 0.65;
          // When keyboard is visible, expand bottom sheet to fill available space above keyboard
          final bottomSheetHeight = keyboardHeight > 0
              ? screenHeight - keyboardHeight
              : maxHeight;

          return AnimatedPadding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(36.r)),
              child: Container(
                height: bottomSheetHeight,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(36.r),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 100.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF5B5B5B),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                    ),
                    // _Header(onClose: () => Navigator.of(context).pop()),
                    _Header(
                      onClose: () => Navigator.pop(context),
                      totalComments: commentProvider.pagination?.totalItems ??
                          commentProvider.comments.length,
                    ),
                    Expanded(
                      child: commentProvider.isLoading
                          ? ShimmerCommentListLoader(
                              itemCount: 8,
                              padding: EdgeInsets.fromLTRB(
                                20.w,
                                34.h,
                                20.w,
                                20.h,
                              ),
                            )
                          : commentProvider.error != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                    size: 48.w,
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    'Failed to load comments',
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  TextButton(
                                    onPressed: () {
                                      commentProvider.clearError();
                                      if (widget.realPostId != null) {
                                        commentProvider.loadComments(
                                          realPostId: widget.realPostId,
                                          page: 1,
                                          limit: 20,
                                          status: true,
                                          sortBy: 'created_at',
                                          sortOrder: 'desc',
                                        );
                                      }
                                    },
                                    child: Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : commentProvider.comments.isEmpty
                          ? Center(
                              child: Text(
                                'No comments yet',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: (ScrollNotification scrollInfo) {
                                if (scrollInfo.metrics.pixels >=
                                        scrollInfo.metrics.maxScrollExtent -
                                            200 &&
                                    !commentProvider.isLoadingMore &&
                                    commentProvider.pagination?.hasNextPage ==
                                        true) {
                                  commentProvider.loadMoreComments();
                                }
                                return false;
                              },
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: EdgeInsets.fromLTRB(
                                  20.w,
                                  0.h,
                                  20.w,
                                  keyboardHeight > 0 ? 20.h : 0,
                                ),
                                itemCount:
                                    commentProvider.comments.length +
                                    (commentProvider.isLoadingMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index ==
                                      commentProvider.comments.length) {
                                    // Shimmer loading at the bottom
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16.h,
                                      ),
                                      child: Shimmer.fromColors(
                                        baseColor: const Color(0xFF6B6B6B),
                                        highlightColor: const Color(0xFFB5B5B5),
                                        child: const ShimmerCommentItem(),
                                      ),
                                    );
                                  }
                                  final comment =
                                      commentProvider.comments[index];
                                  return _CommentItem(
                                    comment: CommentData(
                                      id: comment.id,
                                      userName: comment.displayName,
                                      avatar:
                                          comment.commentByUser?.userImage ??
                                          '',
                                      timestamp: _formatTimestamp(
                                        comment.createdAt,
                                      ),
                                      text: comment.commentText,
                                      likes: comment.likeCount.toString(),
                                      dislikes: comment.disLikeCount.toString(),
                                      isReply: false,
                                      url: comment.url,
                                      emozi: comment.emozi,
                                    ),
                                    realPostCommentId:
                                        comment.realPostCommentId,
                                    commentProvider: commentProvider,
                                    realPostId: widget.realPostId,
                                    likeUser: comment.likeUser,
                                    disLikeUser: comment.disLikeUser,
                                    commentCount: comment.commentCount,
                                    formatTimestamp: _formatTimestamp,
                                    onReplyTap: () {
                                      setState(() {
                                        _replyingToCommentId =
                                            comment.realPostCommentId;
                                        _replyingToUserName =
                                            comment.displayName;
                                      });
                                    },
                                  );
                                },
                              ),
                            ),
                    ),
                    // Recording indicator
                    if (_isRecording ||
                        (_recordedFilePath != null && !_isRecording))
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  if (_isRecording)
                                    Container(
                                      width: 12.w,
                                      height: 12.w,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.red,
                                      ),
                                    ),
                                  if (_isRecording) SizedBox(width: 12.w),
                                  Text(
                                    _isRecording
                                        ? 'Recording: ${_formatDuration(_recordingDuration)}'
                                        : 'Audio recorded: ${_formatDuration(_recordingDuration)}',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 13.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [

                                  if (!_isRecording &&
                                      _recordedFilePath != null) ...[
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () async {
                                        debugPrint("🟡 Skip clicked");

                                        // Prevent any accidental send trigger
                                        FocusScope.of(context).unfocus();

                                        await _cancelRecording();

                                        debugPrint(
                                          "✅ Recording cancelled successfully",
                                        );
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 6.h,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: const Color(0xFFC2C2C2),
                                            width: 1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20.r,
                                          ),
                                        ),
                                        child: Text(
                                          'Skip',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                fontSize: 13.sp,
                                                color: const Color(0xFFC2C2C2),
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),

                                    GestureDetector(
                                      onTap: () async {
                                        if (_isSendingAudio || _hasSent)
                                          return; // ❌ block double click

                                        debugPrint("🔵 Send clicked");

                                        // 🟡 If recording → stop only
                                        if (_isRecording) {
                                          await _stopRecording();
                                          return;
                                        }

                                        // 🟢 If recorded → send
                                        if (_recordedFilePath != null) {
                                          _hasSent = true;
                                          _isSendingAudio = true;

                                          // 🔥 INSTANT UI FEEL (optimistic)
                                          final userId =
                                              await _getUserIdFromToken();
                                          if (userId != null &&
                                              _commentProvider != null) {
                                            _commentProvider!
                                                .addOptimisticComment(
                                                  realPostId:
                                                      widget.realPostId!,
                                                  commentBy: userId.toString(),
                                                  commentText:
                                                      "🎤 Audio message",
                                                );
                                          }

                                          // 🔥 call API in background (no wait)
                                          _uploadAndCreateAudioComment()
                                              .then((_) {
                                                _resetSendState();
                                              })
                                              .catchError((e) {
                                                _resetSendState();
                                              });
                                        }
                                      },
                                      child: Opacity(
                                        opacity: _isSendingAudio
                                            ? 0.6
                                            : 1, // UI feedback
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFF299FF1),
                                                Color(0xFFB33BC2),
                                                Color(0xFFF9246B),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              20.r,
                                            ),
                                          ),
                                          child: _isSendingAudio
                                              ? SizedBox(
                                                  width: 14.w,
                                                  height: 14.w,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                )
                                              : Text(
                                                  'Send',
                                                  style: AppTypography.bodySmall
                                                      .copyWith(
                                                        fontSize: 13.sp,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (!_isRecording &&
                                      _recordedFilePath != null)

                                    if (_isRecording) ...[
                                      SizedBox(width: 12.w),
                                      GestureDetector(
                                        onTap: _cancelRecording,
                                        child: Icon(
                                          Icons.close,
                                          size: 20.w,
                                          color: const Color(0xFFC2C2C2),
                                        ),
                                      ),
                                    ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Image preview
                    if (_selectedImage != null && !_isRecording)
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.file(
                                _selectedImage!,
                                height: 120.h,
                                width: 120.w,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: -8.h,
                              right: -8.w,
                              child: GestureDetector(
                                onTap: _removeImage,
                                child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF2A2A2A),
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: 16.w,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Replying to indicator
                    if (_replyingToCommentId != null &&
                        _replyingToUserName != null &&
                        !_isRecording)
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.reply,
                                    size: 16.w,
                                    color: const Color(0xFFC2C2C2),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Replying to $_replyingToUserName',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 13.sp,
                                      color: const Color(0xFFC2C2C2),
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _replyingToCommentId = null;
                                    _replyingToUserName = null;
                                  });
                                },
                                child: Icon(
                                  Icons.close,
                                  size: 16.w,
                                  color: const Color(0xFFC2C2C2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    _CommentInputField(
                      controller: _commentController,
                      focusNode: _commentFocusNode,
                      realPostId: widget.realPostId,
                      getUserIdFromToken: _getUserIdFromToken,
                      replyingToCommentId: _replyingToCommentId,
                      onEmojiTap: _toggleEmojiPicker,
                      showEmojiPicker: _showEmoji,
                      onGifTap: _toggleGifPicker,
                      showGifPicker: _showGif,
                      isRecording: _isRecording,
                      selectedImage: _selectedImage,
                      isUploadingImage: _isUploadingImage,
                      onPickImage: _pickImage,
                      onRemoveImage: _removeImage,
                      onStartRecording: _startRecording,
                      onStopRecording: _stopRecording,
                      onReplySent: () {
                        setState(() {
                          _replyingToCommentId = null;
                          _replyingToUserName = null;
                          _showEmoji = false;
                          _showGif = false;
                        });
                      },
                      onCommentAdded: () {
                        if (_scrollController.hasClients) {
                          _scrollController.animateTo(
                            0,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        }
                        if (context.mounted) {
                          // widget.onCommentAdded?.call();
                        }
                      },
                      onImageCommentSent: () {
                        setState(() {
                          _selectedImage = null;
                          _isUploadingImage = false;
                        });
                      },
                      onImageUploadStarted: () {
                        setState(() {
                          _isUploadingImage = true;
                        });
                      },
                      onImageUploadFailed: () {
                        setState(() {
                          _isUploadingImage = false;
                        });
                      },
                    ),
                    if (_showGif)
                      _GifPickerSection(onGifSelected: _onGifSelected),
                    if (_showEmoji)
                      SizedBox(
                        height: 250.h,
                        child: EmojiPicker(
                          textEditingController: _commentController,
                          config: Config(
                            height: 250.h,
                            checkPlatformCompatibility: true,
                            emojiViewConfig: EmojiViewConfig(
                              backgroundColor: const Color(0xFF111111),
                              columns: 7,
                              emojiSizeMax: 28 * (Platform.isIOS ? 1.30 : 1.0),
                            ),
                            categoryViewConfig: CategoryViewConfig(
                              initCategory: Category.SMILEYS,
                              backgroundColor: const Color(0xFF111111),
                              indicatorColor: const Color(0xFFFF467E),
                              iconColor: const Color(0xFFC2C2C2),
                              iconColorSelected: const Color(0xFFFF467E),
                              backspaceColor: const Color(0xFFC2C2C2),
                            ),
                            bottomActionBarConfig: BottomActionBarConfig(
                              backgroundColor: const Color(0xFF111111),
                              buttonColor: const Color(0xFF111111),
                              buttonIconColor: const Color(0xFFC2C2C2),
                            ),
                            searchViewConfig: SearchViewConfig(
                              backgroundColor: const Color(0xFF111111),
                              buttonIconColor: const Color(0xFFC2C2C2),
                            ),
                          ),
                        ),
                      ),
                    // if (keyboardHeight == 0 && !_showEmoji && !_showGif) ...[
                    //   SizedBox(height: 34.h),
                    //   Center(child: _BottomIndicator()),
                    //   SizedBox(height: 20.h),
                    // ],
                    if (keyboardHeight == 0 && !_showEmoji && !_showGif) ...[
                      SizedBox(height: 8.h), // 🔥 34 → 8
                      Center(child: _BottomIndicator()),
                      SizedBox(height: 8.h), // 🔥 20 → 8
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _resetSendState() {
    if (mounted) {
      setState(() {
        _isSendingAudio = false;
        _hasSent = false;
      });
    }
  }
}

/// Placeholder GIF URLs for demo - connect to Giphy/Tenor API later
const List<String> _placeholderGifUrls = [
  'https://media.giphy.com/media/3o7abKhOpu0NwenH3O/giphy.gif',
  'https://media.giphy.com/media/26BRv0ThflsHCqDrG/giphy.gif',
  'https://media.giphy.com/media/l0MYt5jPR6QX5pnqM/giphy.gif',
  'https://media.giphy.com/media/26u4cqiYI30juCOGY/giphy.gif',
  'https://media.giphy.com/media/cZ7rmKfFYOvYI/giphy.gif',
  'https://media.giphy.com/media/13CoXDiaCcCoyk/giphy.gif',
];

class _GifPickerSection extends StatefulWidget {
  const _GifPickerSection({required this.onGifSelected});

  final void Function(String gifUrl) onGifSelected;

  @override
  State<_GifPickerSection> createState() => _GifPickerSectionState();
}

class _GifPickerSectionState extends State<_GifPickerSection> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _gifUrls = _placeholderGifUrls;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250.h,
      decoration: const BoxDecoration(color: Color(0xFF111111)),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12.w),
            child: TextField(
              controller: _searchController,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                hintText: 'Search GIFs...',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: const Color(0xFF696969),
                ),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
              onChanged: (_) {
                setState(() {
                  _gifUrls = _placeholderGifUrls;
                });
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8.w,
                mainAxisSpacing: 8.h,
                childAspectRatio: 1,
              ),
              itemCount: _gifUrls.length,
              itemBuilder: (context, index) {
                final url = _gifUrls[index];
                return GestureDetector(
                  onTap: () => widget.onGifSelected(url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFF2A2A2A),
                        child: const Center(
                          child: ThemedLoader(useLightColor: true),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFF2A2A2A),
                        child: Icon(Icons.gif, size: 32.w, color: Colors.grey),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


class _Header extends StatelessWidget {
  const _Header({
    required this.onClose,
    required this.totalComments,
  });

  final VoidCallback onClose;
  final int totalComments;

  String _formatCount(int count) {
    if (count >= 1000000) {
      return "${(count / 1000000).toStringAsFixed(1)}M";
    } else if (count >= 1000) {
      return "${(count / 1000).toStringAsFixed(1)}k";
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 82.h,
        color: const Color(0xFF111111),
        child: Stack(
          children: [

            /// Close Button
            Positioned(
              top: 18.h,
              right: 20.w,
              child: InkWell(
                onTap: onClose,
                borderRadius: BorderRadius.circular(20.r),
                child: SizedBox(
                  width: 28.w,
                  height: 28.w,
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 24.sp,
                  ),
                ),
              ),
            ),

            /// Center Content
            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Text(
                    "${_formatCount(totalComments)} Comments",
                    style: AppTypography.bodyLarge.copyWith(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: 8.h),


                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _CommentItem extends StatefulWidget {
  const _CommentItem({
    required this.comment,
    this.realPostCommentId,
    this.commentProvider,
    this.realPostId,
    this.likeUser = const [],
    this.disLikeUser = const [],
    this.commentCount = 0,
    required this.formatTimestamp,
    this.onReplyTap,
    this.parentCommentId, // For replies: the parent comment's Real_Post_Comment_id
  });

  final CommentData comment;
  final int? realPostCommentId;
  final SocialReelCommentProvider? commentProvider;
  final int? realPostId;
  final List<String> likeUser;
  final List<String> disLikeUser;
  final int commentCount;
  final String Function(DateTime) formatTimestamp;
  final VoidCallback? onReplyTap;
  final int?
  parentCommentId; // For replies: the parent comment's Real_Post_Comment_id

  @override
  State<_CommentItem> createState() => _CommentItemState();
}

String _parseCommentNameFirst(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.isNotEmpty ? parts.first : '';
}

String _parseCommentNameLast(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.length > 1 ? parts.sublist(1).join(' ') : '';
}


class _CommentItemState extends State<_CommentItem> {
  bool _showReplies = false;

  @override
  Widget build(BuildContext context) {
    final commentProvider = widget.commentProvider;
    final realPostCommentId = widget.realPostCommentId;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserInitialsAvatar(
                size: widget.comment.isReply ? 32.w : 40.w,
                imageUrl:
                    widget.comment.avatar.isNotEmpty &&
                        (widget.comment.avatar.startsWith('http://') ||
                            widget.comment.avatar.startsWith('https://'))
                    ? widget.comment.avatar
                    : null,
                firstName: _parseCommentNameFirst(widget.comment.userName),
                lastName: _parseCommentNameLast(widget.comment.userName),
              ),

              SizedBox(width: 12.w), // 🔥 reduce spacing (16 → 12)

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔥 NAME
                    Text(
                      widget.comment.userName,
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(height: 2.h), // 🔥 MAIN FIX (space control)
                    /// 🔥 COMMENT TEXT (same column me)
                    if (widget.comment.text.isNotEmpty)
                      Text(
                        widget.comment.text,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          color: const Color(0xFFC2C2C2),
                          height: 1.3, // 🔥 reduce line height (1.5 → 1.3)
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(
              left: widget.comment.isReply ? 48.w : 56.w,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                if (widget.comment.url.isNotEmpty ||
                    widget.comment.emozi.isNotEmpty) ...[
                  if (widget.comment.text.isNotEmpty) SizedBox(height: 8.h),
                  _CommentMediaWidget(
                    url: widget.comment.url,
                    emozi: widget.comment.emozi,
                  ),
                ],
                SizedBox(height: 8.h),

                Row(
                  children: [
                    Text(
                      widget.comment.timestamp,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 13.sp,
                        color: const Color(0xFF8E8E8E),
                      ),
                    ),

                    SizedBox(width: 16.w),

                    Expanded(
                      child: _CommentActions(
                        likes: widget.comment.likes,
                        dislikes: widget.comment.dislikes,
                        realPostCommentId: realPostCommentId,
                        commentProvider: commentProvider,
                        realPostId: widget.realPostId,
                        likeUser: widget.likeUser,
                        disLikeUser: widget.disLikeUser,
                        onReplyTap: widget.onReplyTap,
                        parentCommentId: widget.parentCommentId,
                      ),
                    ),
                  ],
                ),
                // Show replies button
                if (widget.commentCount > 0) ...[
                  SizedBox(height: 8.h),
                  GestureDetector(
                    onTap: () async {
                      if (commentProvider != null &&
                          realPostCommentId != null) {
                        if (!_showReplies) {
                          // Load replies if not already loaded
                          await commentProvider.loadReplies(realPostCommentId);
                        }
                        setState(() {
                          _showReplies = !_showReplies;
                        });
                      }
                    },
                    child: Row(
                      children: [
                        Icon(
                          _showReplies ? Icons.expand_less : Icons.expand_more,
                          size: 16.w,
                          color: const Color(0xFFC2C2C2),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          _showReplies
                              ? 'Hide replies'
                              : 'Show ${widget.commentCount} ${widget.commentCount == 1 ? 'reply' : 'replies'}',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 13.sp,
                            color: const Color(0xFFC2C2C2),
                          ),
                        ),
                        if (commentProvider != null &&
                            commentProvider.isLoadingReplies(
                              realPostCommentId ?? 0,
                            ))
                          Padding(
                            padding: EdgeInsets.only(left: 8.w),
                            child: SizedBox(
                              width: 12.w,
                              height: 12.w,
                              child: ThemedLoader(
                                color: const Color(0xFFC2C2C2),
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                // Display replies
                if (_showReplies &&
                    commentProvider != null &&
                    realPostCommentId != null) ...[
                  SizedBox(height: 12.h),
                  ...commentProvider.getReplies(realPostCommentId).map((reply) {
                    return Padding(
                      padding: EdgeInsets.only(left: 0.w, bottom: 8.h),
                      child: _CommentItem(
                        comment: CommentData(
                          id: reply.id,
                          userName: reply.displayName,
                          avatar: reply.commentByUser?.userImage ?? '',
                          timestamp: widget.formatTimestamp(reply.createdAt),
                          text: reply.commentText,
                          likes: reply.likeCount.toString(),
                          dislikes: reply.disLikeCount.toString(),
                          isReply: true,
                          url: reply.url,
                          emozi: reply.emozi,
                        ),
                        realPostCommentId: reply.realPostCommentId,
                        commentProvider: commentProvider,
                        realPostId: widget.realPostId,
                        likeUser: reply.likeUser,
                        disLikeUser: reply.disLikeUser,
                        commentCount: reply.commentCount,
                        formatTimestamp: widget.formatTimestamp,
                        onReplyTap: widget.onReplyTap,
                        parentCommentId:
                            realPostCommentId, // Pass parent comment ID
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentActions extends StatefulWidget {
  const _CommentActions({
    required this.likes,
    required this.dislikes,
    this.realPostCommentId,
    this.commentProvider,
    this.realPostId,
    this.likeUser = const [],
    this.disLikeUser = const [],
    this.onReplyTap,
    this.parentCommentId, // For replies: the parent comment's Real_Post_Comment_id
  });

  final String likes;
  final String dislikes;
  final int? realPostCommentId;
  final SocialReelCommentProvider? commentProvider;
  final int? realPostId;
  final List<String> likeUser;
  final List<String> disLikeUser;
  final VoidCallback? onReplyTap;
  final int?
  parentCommentId; // For replies: the parent comment's Real_Post_Comment_id

  @override
  State<_CommentActions> createState() => _CommentActionsState();
}

class _CommentActionsState extends State<_CommentActions> {
  bool _isLiked = false;
  bool _isDisliked = false;
  int _likeCount = 0;
  int _dislikeCount = 0;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _likeCount = int.tryParse(widget.likes) ?? 0;
    _dislikeCount = int.tryParse(widget.dislikes) ?? 0;
    _loadCurrentUserId();
  }

  @override
  void didUpdateWidget(_CommentActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.likeUser != widget.likeUser ||
        oldWidget.disLikeUser != widget.disLikeUser ||
        oldWidget.likes != widget.likes ||
        oldWidget.dislikes != widget.dislikes) {
      _likeCount = int.tryParse(widget.likes) ?? 0;
      _dislikeCount = int.tryParse(widget.dislikes) ?? 0;
      _loadCurrentUserId();
    }
  }

  Future<void> _loadCurrentUserId() async {
    final userId = await TokenStorage.getUserId();
    if (userId != null && mounted) {
      _currentUserId = userId;
      setState(() {
        _isLiked = widget.likeUser.contains(userId);
        _isDisliked = widget.disLikeUser.contains(userId);
      });
    }
  }

  void _handleLike() {
    if (widget.realPostCommentId == null || widget.commentProvider == null)
      return;

    setState(() {
      if (_isLiked) {
        _isLiked = false;
        _likeCount = (_likeCount - 1).clamp(0, double.maxFinite.toInt());
      } else {
        _isLiked = true;
        _likeCount++;
        if (_isDisliked) {
          _isDisliked = false;
          _dislikeCount = (_dislikeCount - 1).clamp(
            0,
            double.maxFinite.toInt(),
          );
        }
      }
    });

    widget.commentProvider!.likeComment(
      widget.realPostCommentId!,
      currentUserId: _currentUserId,
    );
  }

  void _handleDislike() {
    if (widget.realPostCommentId == null || widget.commentProvider == null)
      return;

    setState(() {
      if (_isDisliked) {
        _isDisliked = false;
        _dislikeCount = (_dislikeCount - 1).clamp(0, double.maxFinite.toInt());
      } else {
        _isDisliked = true;
        _dislikeCount++;
        if (_isLiked) {
          _isLiked = false;
          _likeCount = (_likeCount - 1).clamp(0, double.maxFinite.toInt());
        }
      }
    });

    widget.commentProvider!.dislikeComment(
      widget.realPostCommentId!,
      currentUserId: _currentUserId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: widget.onReplyTap,
          child: Text(
            "Reply",
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFC2C2C2),
            ),
          ),
        ),

        const Spacer(),

        GestureDetector(
          onTap: _handleLike,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _isLiked
                  ? Icon(
                Icons.favorite,
                color: const Color(0xFFFF467E),
                size: 22.w,
              )
                  : Icon(
                Icons.favorite_border,
                color: Colors.white,
                size: 22.w,
              ),
              SizedBox(width: 4.w),
              Text(
                _likeCount.toString(),
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFB0B0B0),
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: 18.w),

        GestureDetector(
          onTap: _handleDislike,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.thumb_down_alt_outlined,
                size: 22.w,
                color: _isDisliked
                    ? const Color(0xFFFF467E)
                    : Colors.white,
              ),
              SizedBox(width: 4.w),
              Text(
                _dislikeCount.toString(),
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  color: const Color(0xFFB0B0B0),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        SizedBox(width: 4.w),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp, // Reduced from 14sp (Figma)
            color: const Color(0xFFC2C2C2),
          ),
        ),
      ],
    );
  }
}

class _CommentInputField extends StatelessWidget {
  const _CommentInputField({
    required this.controller,
    this.focusNode,
    this.realPostId,
    required this.getUserIdFromToken,
    this.replyingToCommentId,
    this.onEmojiTap,
    this.showEmojiPicker = false,
    this.onGifTap,
    this.showGifPicker = false,
    this.isRecording = false,
    this.selectedImage,
    this.isUploadingImage = false,
    this.onPickImage,
    this.onRemoveImage,
    this.onStartRecording,
    this.onStopRecording,
    this.onReplySent,
    this.onCommentAdded,
    this.onImageCommentSent,
    this.onImageUploadStarted,
    this.onImageUploadFailed,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final int? realPostId;
  final Future<int?> Function() getUserIdFromToken;
  final int?
  replyingToCommentId; // When replying, this is the parent comment's Real_Post_Comment_id
  final VoidCallback? onEmojiTap;
  final bool showEmojiPicker;
  final VoidCallback? onGifTap;
  final bool showGifPicker;
  final bool isRecording;
  final File? selectedImage;
  final bool isUploadingImage;
  final VoidCallback? onPickImage;
  final VoidCallback? onRemoveImage;
  final VoidCallback? onStartRecording;
  final VoidCallback? onStopRecording;
  final VoidCallback? onReplySent;
  final VoidCallback? onCommentAdded;
  final VoidCallback? onImageCommentSent;
  final VoidCallback? onImageUploadStarted;
  final VoidCallback? onImageUploadFailed;

  @override
  Widget build(BuildContext context) {

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {

        final profile = profileProvider.userProfile;

        final imageUrl = profile?.userImage ?? '';
        final firstName = profile?.firstName ?? '';
        final lastName = profile?.lastName ?? '';

        return Consumer<SocialReelCommentProvider>(
          builder: (context, commentProvider, _) {
            return Center(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: UserInitialsAvatar(
                          size: 50.w,
                          imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
                          firstName: firstName,
                          lastName: lastName,
                        ),
                      ),

                      SizedBox(width: 8.w),

                      Expanded(
                        child: Container(
                          height: 50.h,
                          padding: EdgeInsets.only(left: 22.w, right: 6.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF171717),
                            borderRadius: BorderRadius.circular(34.r),
                            border: Border.all(
                              color: const Color(0xFF3A3A3A),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [

                              /// TEXT FIELD
                              Expanded(
                                child: TextField(
                                  controller: controller,
                                  focusNode: focusNode,
                                  maxLines: 1,
                                  cursorColor: Colors.white,

                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                  ),

                                  decoration: InputDecoration(
                                    isDense: true,

                                    hintText: replyingToCommentId != null
                                        ? "Write a reply..."
                                        : "Add your comment",

                                    hintStyle: TextStyle(
                                      color: const Color(0xFFA6A6A6),
                                      fontSize: 14.sp,
                                    ),

                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    focusedErrorBorder: InputBorder.none,

                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),

                              SizedBox(width: 8.w),

                              GestureDetector(
                                onTap: onEmojiTap,
                                child: Icon(
                                  showEmojiPicker
                                      ? Icons.keyboard
                                      : Icons.sentiment_satisfied_alt_outlined,
                                  color: Colors.white,
                                  size: 30.sp,
                                ),
                              ),

                              SizedBox(width: 14.w),

                              GestureDetector(
                                onTap: () async {
                                  final hasText = controller.text.trim().isNotEmpty;
                                  final hasImage = selectedImage != null;

                                  if ((!hasText && !hasImage) ||
                                      realPostId == null ||
                                      isUploadingImage) {
                                    return;
                                  }

                                  final commentText = hasText
                                      ? controller.text.trim()
                                      : 'Image';
                                  if (hasText) controller.clear();

                                  final userId = await getUserIdFromToken();
                                  if (userId == null) {
                                    if (context.mounted) {
                                      if (hasText) controller.text = commentText;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please login to comment'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                    return;
                                  }

                                  if (hasImage && selectedImage != null) {
                                    onImageUploadStarted?.call();
                                    final uploadFile = di.sl<UploadFile>();
                                    final uploadResult = await uploadFile(
                                      selectedImage!.path,
                                    );
                                    uploadResult.fold(
                                          (failure) {
                                        onImageUploadFailed?.call();
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Failed to upload image: ${failure.message}',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                          (uploadedFile) async {
                                        if (replyingToCommentId != null) {
                                          await commentProvider.createReply(
                                            realPostId: realPostId!,
                                            commentId: replyingToCommentId!,
                                            commentBy: userId.toString(),
                                            commentText: commentText,
                                            status: true,
                                            url: uploadedFile.url,
                                          );
                                          onReplySent?.call();
                                        } else {
                                          await commentProvider.createComment(
                                            realPostId: realPostId!,
                                            commentBy: userId.toString(),
                                            commentText: commentText,
                                            status: true,
                                            url: uploadedFile.url,
                                          );
                                        }
                                        onImageCommentSent?.call();
                                        onCommentAdded?.call();
                                      },
                                    );
                                  } else {
                                    String? optimisticId;
                                    if (replyingToCommentId != null) {
                                      optimisticId = commentProvider.addOptimisticReply(
                                        parentCommentId: replyingToCommentId!,
                                        commentBy: userId.toString(),
                                        commentText: commentText,
                                      );
                                      onReplySent?.call();
                                    } else {
                                      optimisticId = commentProvider
                                          .addOptimisticComment(
                                        realPostId: realPostId ??0,
                                        commentBy: userId.toString(),
                                        commentText: commentText,
                                      );
                                    }
                                    // onCommentAdded?.call();
                                    if (replyingToCommentId != null) {
                                      commentProvider.createReply(
                                        realPostId: realPostId!,
                                        commentId: replyingToCommentId!,
                                        commentBy: userId.toString(),
                                        commentText: commentText,
                                        status: true,
                                        optimisticId: optimisticId,
                                      );
                                    } else {
                                      commentProvider.createComment(
                                        realPostId: realPostId!,
                                        commentBy: userId.toString(),
                                        commentText: commentText,
                                        status: true,
                                        optimisticId: optimisticId,
                                      );
                                    }
                                  }
                                },
                                child: Container(
                                  width: 44.w,
                                  height: 44.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF299FF1),
                                        Color(0xFFB33BC2),
                                        Color(0xFFF9246B),
                                      ],
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Colors.white,
                                    size: 28.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 6.h),
                  //icons
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Microphone icon - voice comment
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (onStartRecording == null ||
                                  onStopRecording == null)
                                return;
                              if (isRecording) {
                                onStopRecording!();
                              } else {
                                onStartRecording!();
                              }
                            },
                            child: SizedBox(
                              width: 36.5.w,
                              height: 36.5.w,
                              child: Icon(
                                isRecording ? Icons.stop : Icons.mic,
                                size: 20.w,
                                color: isRecording ? Colors.red : Colors.white,
                              ),
                            ),
                          ),
                          // Image picker icon
                          GestureDetector(
                            onTap: isUploadingImage ? null : onPickImage,
                            child: SizedBox(
                              width: 36.5.w,
                              height: 36.5.w,
                              child: Icon(
                                Icons.image_outlined,
                                size: 20.w,
                                color: isUploadingImage
                                    ? Colors.grey
                                    : Colors.white,
                              ),
                            ),
                          ),
                          // GIF icon
                          GestureDetector(
                            onTap: onGifTap,
                            child: SizedBox(
                              width: 36.5.w,
                              height: 36.5.w,
                              child: Text(
                                'GIF',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: showGifPicker
                                      ? const Color(0xFFFF467E)
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: onEmojiTap,
                            child: SizedBox(
                              width: 36.5.w,
                              height: 36.5.w,
                              child: Icon(
                                showEmojiPicker
                                    ? Icons.keyboard
                                    : Icons.emoji_emotions_outlined,
                                size: 20.w,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

  }
}

class _BottomIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 124.w,
      height: 6.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(100.r),
      ),
    );
  }
}

bool _isImageUrl(String url) {
  if (url.isEmpty) return false;
  final lower = url.toLowerCase();
  return lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.webp') ||
      lower.contains('.gif?') ||
      lower.contains('giphy.com') ||
      lower.contains('gif');
}

class _CommentMediaWidget extends StatelessWidget {
  const _CommentMediaWidget({required this.url, this.emozi = ''});

  final String url;
  final String emozi;

  @override
  Widget build(BuildContext context) {
    final displayUrl = url.isNotEmpty ? url : emozi;
    if (displayUrl.isEmpty) return const SizedBox.shrink();

    if (_isImageUrl(displayUrl)) {
      return _CommentImageWidget(imageUrl: displayUrl);
    }
    return _AudioPlayerWidget(audioUrl: displayUrl);
  }
}

class _CommentImageWidget extends StatelessWidget {
  const _CommentImageWidget({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                backgroundColor: Colors.black,
                iconTheme: const IconThemeData(color: Colors.white),
              ),
              body: Center(
                child: InteractiveViewer(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (_, __) =>
                        const ThemedLoader(useLightColor: true),
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          height: 120.h,
          width: 120.w,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            height: 120.h,
            width: 120.w,
            color: const Color(0xFF2A2A2A),
            child: const Center(child: ThemedLoader(useLightColor: true)),
          ),
          errorWidget: (_, __, ___) => Container(
            height: 120.h,
            width: 120.w,
            color: const Color(0xFF2A2A2A),
            child: Icon(Icons.broken_image, size: 32.w, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}

class _AudioPlayerWidget extends StatefulWidget {
  const _AudioPlayerWidget({required this.audioUrl});

  final String audioUrl;

  @override
  State<_AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}


class _AudioPlayerWidgetState extends State<_AudioPlayerWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isPlaying = false;
  bool _isLoading = false;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  double? _dragValue;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      await _audioPlayer.setUrl(widget.audioUrl);

      _audioPlayer.durationStream.listen((d) {
        if (mounted) setState(() => _duration = d ?? Duration.zero);
      });

      _audioPlayer.positionStream.listen((p) {
        if (mounted && !_isDragging) {
          setState(() => _position = p);
        }
      });

      _audioPlayer.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
            _isLoading =
                state.processingState == ProcessingState.loading ||
                state.processingState == ProcessingState.buffering;
          });
        }
      });
    } catch (e) {
      debugPrint('Error initializing audio player: $e');
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _seekTo(double value) async {
    final position = Duration(milliseconds: value.toInt());
    await _audioPlayer.seek(position);
  }

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inMinutes)}:${two(d.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final max = _duration.inMilliseconds.toDouble();

    final currentValue = _isDragging
        ? (_dragValue ?? 0)
        : _position.inMilliseconds.toDouble();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// ▶️ PLAY BUTTON
          GestureDetector(
            onTap: _isLoading ? null : _togglePlayPause,
            child: Container(
              width: 34.w,
              height: 34.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFF467E),
              ),
              child: Center(
                child: _isLoading
                    ? SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: ThemedLoader(
                          useLightColor: true,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 18.w,
                        color: Colors.white,
                      ),
              ),
            ),
          ),

          SizedBox(width: 12.w),

          /// 🎚 PROGRESS + TIME
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔥 PREMIUM SLIDER
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.h, // thin line
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 5.r),
                    overlayShape: SliderComponentShape.noOverlay,
                    activeTrackColor: const Color(0xFFFF467E),
                    inactiveTrackColor: const Color(0xFF696969),
                    thumbColor: const Color(0xFFFF467E),
                  ),
                  child: Slider(
                    value: currentValue.clamp(0, max > 0 ? max : 1),
                    max: max > 0 ? max : 1,

                    onChangeStart: (value) {
                      _isDragging = true;
                      _dragValue = value;
                    },

                    onChanged: (value) {
                      setState(() {
                        _dragValue = value;
                      });
                    },

                    onChangeEnd: (value) async {
                      _isDragging = false;
                      await _seekTo(value);
                    },
                  ),
                ),

                SizedBox(height: 4.h),

                /// TIME TEXT
                Text(
                  '${_format(Duration(milliseconds: currentValue.toInt()))} / ${_format(_duration)}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11.sp,
                    color: const Color(0xFFC2C2C2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CommentData {
  const CommentData({
    required this.id,
    required this.userName,
    required this.avatar,
    required this.timestamp,
    required this.text,
    required this.likes,
    required this.dislikes,
    this.isReply = false,
    this.url = '',
    this.emozi = '',
  });

  final String id;
  final String userName;
  final String avatar;
  final String timestamp;
  final String text;
  final String likes;
  final String dislikes;
  final bool isReply;
  final String url;
  final String emozi;
}

class _QuickEmojiRow extends StatelessWidget {
  const _QuickEmojiRow({required this.onEmojiSelected});

  final Function(String emoji) onEmojiSelected;

  static const List<String> emojis = [
    '❤️',
    '🙌',
    '🔥',
    '👏',
    '😢',
    '😍',
    '😮',
    '😂',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: emojis.length,
        separatorBuilder: (_, __) => SizedBox(width: 14.w),
        itemBuilder: (context, index) {
          final emoji = emojis[index];
          return GestureDetector(
            onTap: () => onEmojiSelected(emoji),
            child: Text(emoji, style: TextStyle(fontSize: 26.sp)),
          );
        },
      ),
    );
  }
}
