import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_comment.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';

/// Overlay that shows heart and gift effects when viewers send reactions.
/// Listens to CommentManager and displays floating animations for new hearts/gifts.
class LiveReactionEffectsOverlay extends StatefulWidget {
  const LiveReactionEffectsOverlay({super.key, required this.commentManager});

  final CommentManager commentManager;

  @override
  State<LiveReactionEffectsOverlay> createState() =>
      _LiveReactionEffectsOverlayState();
}

class _LiveReactionEffectsOverlayState
    extends State<LiveReactionEffectsOverlay> {
  final Set<String> _seenReactionIds = {};
  final List<_FloatingEffect> _activeEffects = [];

  /// How much of `commentManager.comments` we've already scanned. New
  /// comments/hearts/gifts are (almost) always appended, so on the common
  /// path this lets us scan only the new tail instead of the whole list on
  /// every single event — the full list can grow into the thousands over a
  /// long, active session, and this callback fires on every one of those
  /// events. If the list ever shrinks (an optimistic-send rollback, or
  /// `clearComments()`), we fall back to a full rescan for that one call;
  /// `_seenReactionIds` already makes re-scanning already-seen items a safe
  /// no-op, so this fallback can't double-spawn an animation.
  int _lastScannedLength = 0;

  @override
  void initState() {
    super.initState();
    widget.commentManager.addListener(_onCommentsChanged);
    _onCommentsChanged();
  }

  @override
  void didUpdateWidget(LiveReactionEffectsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.commentManager != widget.commentManager) {
      oldWidget.commentManager.removeListener(_onCommentsChanged);
      widget.commentManager.addListener(_onCommentsChanged);
      _seenReactionIds.clear();
      _lastScannedLength = 0;
    }
  }

  @override
  void dispose() {
    widget.commentManager.removeListener(_onCommentsChanged);
    super.dispose();
  }

  void _onCommentsChanged() {
    if (!mounted) return;

    final comments = widget.commentManager.comments;
    final start = comments.length >= _lastScannedLength
        ? _lastScannedLength
        : 0;
    for (var i = start; i < comments.length; i++) {
      final c = comments[i];
      if (c.type == LiveInteractionType.heart ||
          c.type == LiveInteractionType.gift ||
          c.type == LiveInteractionType.sticker) {
        if (!_seenReactionIds.contains(c.id)) {
          _seenReactionIds.add(c.id);
          _addFloatingEffect(c.type, c.giftType, c.stickerUrl);
        }
      }
    }
    _lastScannedLength = comments.length;
  }

  void _addFloatingEffect(
    LiveInteractionType type,
    String? giftType,
    String? stickerUrl,
  ) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final effect = _FloatingEffect(
      id: id,
      type: type,
      giftType: giftType,
      stickerUrl: stickerUrl,
      offset: (_activeEffects.length % 3 - 1) * 40.0,
      onComplete: () {
        if (mounted) {
          setState(() {
            _activeEffects.removeWhere((e) => e.id == id);
          });
        }
      },
    );
    setState(() {
      _activeEffects.add(effect);
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: _activeEffects
            .map((e) => _FloatingEffectWidget(key: ValueKey(e.id), effect: e))
            .toList(),
      ),
    );
  }
}

class _FloatingEffect {
  _FloatingEffect({
    required this.id,
    required this.type,
    this.giftType,
    this.stickerUrl,
    this.offset = 0,
    required this.onComplete,
  });

  final String id;
  final LiveInteractionType type;
  final String? giftType;
  final String? stickerUrl;
  final double offset;
  final VoidCallback onComplete;
}

class _FloatingEffectWidget extends StatefulWidget {
  const _FloatingEffectWidget({super.key, required this.effect});

  final _FloatingEffect effect;

  @override
  State<_FloatingEffectWidget> createState() => _FloatingEffectWidgetState();
}

class _FloatingEffectWidgetState extends State<_FloatingEffectWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _yAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _opacityAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1, curve: Curves.easeOut),
      ),
    );

    _yAnimation = Tween<double>(
      begin: 0,
      end: -150,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward().then((_) {
      widget.effect.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned.fill(
          child: Center(
            child: Transform.translate(
              offset: Offset(widget.effect.offset, _yAnimation.value),
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: switch (widget.effect.type) {
                  LiveInteractionType.heart => _buildHeartEffect(),
                  LiveInteractionType.gift => _buildGiftEffect(),
                  LiveInteractionType.sticker => _buildStickerEffect(),
                  LiveInteractionType.comment => const SizedBox.shrink(),
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeartEffect() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Icon(Icons.favorite, color: Colors.red, size: 64.w),
    );
  }

  Widget _buildStickerEffect() {
    if (widget.effect.stickerUrl == null) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Image.network(
        widget.effect.stickerUrl!,
        width: 80.w,
        height: 80.w,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildGiftEffect() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Icon(
        Icons.card_giftcard,
        color: const Color(0xFFFFD700),
        size: 64.w,
      ),
    );
  }
}
