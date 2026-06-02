import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/models/gift_card_model.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Bottom sheet for sending virtual coin gifts (reels and live).
/// Matches Figma: https://www.figma.com/design/lvmX90hsofTniIFNR8sBfg/Social-Media-With-Changes?node-id=641-44878
class LiveGiftBottomSheet extends StatefulWidget {
  const LiveGiftBottomSheet({
    super.key,
    this.reelId,
    this.socialMediaLiveId,
    this.userBalance = 0,
    this.onGiftSent,
  });

  /// Reel ID for reel gift (uses giveVirtualCoinToReel API)
  final int? reelId;
  /// SocialMedia_Live ID for live audience gift (uses giveVirtualCoin API)
  final int? socialMediaLiveId;
  final int userBalance;
  final void Function(GiftCardModel gift)? onGiftSent;

  static Future<void> show(
    BuildContext context, {
    int? reelId,
    int? socialMediaLiveId,
    int userBalance = 0,
    void Function(GiftCardModel gift)? onGiftSent,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LiveGiftBottomSheet(
        reelId: reelId,
        socialMediaLiveId: socialMediaLiveId,
        userBalance: userBalance,
        onGiftSent: onGiftSent,
      ),
    );
  }

  static void showGiftSentOverlay(BuildContext context, GiftCardModel gift) {
    final navigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: true,
      builder: (ctx) => const _GiftSentOverlay(),
    );
    Future.delayed(const Duration(seconds: 2), () {
      try {
        navigator.pop();
      } catch (_) {}
    });
  }

  @override
  State<LiveGiftBottomSheet> createState() => _LiveGiftBottomSheetState();
}

class _LiveGiftBottomSheetState extends State<LiveGiftBottomSheet> {
  List<GiftCardModel> _gifts = [];
  bool _isLoading = true;
  String? _error;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _fetchGifts();
  }

  Future<void> _fetchGifts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.getAllGiftCardsVirtualCoin,
      );
      if (response.statusCode == 200 &&
          response.data != null &&
          (response.data['success'] == true)) {
        final List<dynamic> data = response.data['data'] ?? [];
        final gifts = data
            .map((e) => GiftCardModel.fromJson(e as Map<String, dynamic>))
            .where((g) => g.status)
            .toList();
        if (mounted) {
          setState(() {
            _gifts = gifts;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = 'Failed to load gifts';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _sendGift(GiftCardModel gift) async {
    if (_isSending) return;
    if (widget.userBalance > 0 && gift.coin > widget.userBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient balance. You need ${gift.coin} coins.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isLive = widget.socialMediaLiveId != null;
    if (!isLive && widget.reelId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to send gift: missing reel or live ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      if (isLive) {
        await ApiClient.instance.post(
          ApiEndpoints.giveVirtualCoinToSocialMediaLive(widget.socialMediaLiveId!),
          data: {'virtualCoin': gift.coin},
        );
      } else {
        await ApiClient.instance.put(
          ApiEndpoints.giveVirtualCoinToReel(widget.reelId!),
          data: {'virtualCoin': gift.coin},
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
        widget.onGiftSent?.call(gift);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send gift: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final horizontalPadding = 18.w;
        final gap = 7.w;
        // Always 4 columns; use raw pixels for precise layout
        const cols = 4;
        final totalGaps = gap * (cols - 1);
        final contentWidth = screenWidth - (horizontalPadding * 2);
        final cardWidth = (contentWidth - totalGaps) / cols;
        final cardHeight = cardWidth * (110 / 84); // Preserve 84:110 aspect

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
              left: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
              right: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pull handle - Figma: 120x4, white, rounded 4
                Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: Center(
                    child: Container(
                      width: 120.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                ),
                // Header row - Figma: 54px, Balance left + arrow right, border bottom
                Container(
                  height: 54.h,
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    border: Border(
                      bottom: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push(AppRoutes.virtualCoinRecharge);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Balance:',
                              style: GoogleFonts.roboto(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Icon(
                              Icons.star,
                              color: AppColors.dashboardHighlightYellow,
                              size: 12.w,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              '${widget.userBalance}',
                              style: GoogleFonts.roboto(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 10.w,
                        ),
                      ],
                    ),
                  ),
                ),
                // "Frequently used" section - Figma: left "Frequently used", right "Edit"
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Frequently used',
                        style: GoogleFonts.roboto(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'Edit',
                          style: GoogleFonts.roboto(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandRed,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Gifts grid - Figma: 4 cols, 7px gap, 84x110 cards, scrollable
                Flexible(
                  child: _isLoading
                      ? SizedBox(
                          height: 280.h,
                          child: const ShimmerGridLoader(
                            itemCount: 8,
                            crossAxisCount: 4,
                            childAspectRatio: 84 / 110,
                          ),
                        )
                      : _error != null
                          ? Padding(
                              padding: EdgeInsets.all(32.w),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _error!,
                                      style: const TextStyle(color: Colors.white70),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 16.h),
                                    TextButton(
                                      onPressed: _fetchGifts,
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Stack(
                              children: [
                                SingleChildScrollView(
                                  padding: EdgeInsets.only(
                                    left: 18.w,
                                    right: 18.w,
                                    bottom: 24.h,
                                  ),
                                  child: SizedBox(
                                    width: contentWidth,
                                    child: GridView.count(
                                    crossAxisCount: 4,
                                    mainAxisSpacing: 7.h,
                                    crossAxisSpacing: 7.w,
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    childAspectRatio: 84 / 110,
                                    children: _gifts.map((gift) {
                                      return _GiftCard(
                                        gift: gift,
                                        onSend: () => _sendGift(gift),
                                        isSending: _isSending,
                                        cardWidth: cardWidth,
                                        cardHeight: cardHeight,
                                      );
                                    }).toList(),
                                    ),
                                  ),
                                ),
                                // Bottom gradient fade - Figma: 110px height
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    height: 110.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          const Color(0xFF111111).withValues(alpha: 0),
                                          const Color(0xFF111111),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Single gift card - Figma: 84x110, rgba(255,255,255,0.1) bg, rounded 14
/// Layout: image 46x46 center-top, name at 66px (#cdcdcd), coin+star at 86px, Send button at bottom
class _GiftCard extends StatelessWidget {
  const _GiftCard({
    required this.gift,
    required this.onSend,
    this.isSending = false,
    this.cardWidth = 84,
    this.cardHeight = 110,
  });

  final GiftCardModel gift;
  final VoidCallback onSend;
  final bool isSending;
  final double cardWidth;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    final w = cardWidth;
    final h = cardHeight;
    final scale = w / 84; // Scale from Figma base 84
    // Scale to fit: reserve 44px for Text+Row; scale 86px of content
    final scaleV = ((h - 44) / 86).clamp(0.5, 1.0);
    final imgSize = 46.0 * scale * scaleV;
    final borderRadius = 14.0 * scale;
    final sendHeight = 24.0 * scale * scaleV;
    final topPad = 10.0 * scale * scaleV;
    final midGap = 4.0 * scale * scaleV;
    final botGap = 2.0 * scale * scaleV;

    return GestureDetector(
      onTap: isSending ? null : onSend,
      child: SizedBox(
        width: w,
        height: h,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                // Gift image - Figma: 46x46, centered
                Padding(
                  padding: EdgeInsets.only(top: topPad),
                  child: SizedBox(
                    width: imgSize,
                    height: imgSize,
                    child: gift.image.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: gift.image,
                            fit: BoxFit.contain,
                            placeholder: (_, __) => Icon(
                              Icons.card_giftcard,
                              color: Colors.white70,
                              size: imgSize * 0.6,
                            ),
                            errorWidget: (_, __, ___) => Icon(
                              Icons.card_giftcard,
                              color: Colors.white70,
                              size: imgSize * 0.6,
                            ),
                          )
                        : Icon(
                            Icons.card_giftcard,
                            color: Colors.white70,
                            size: imgSize * 0.6,
                          ),
                  ),
                ),
                SizedBox(height: midGap),
                // Name - Figma: #cdcdcd, 10px
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4 * scale),
                  child: Text(
                    gift.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 10 * scaleV,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFFCDCDCD),
                    ),
                  ),
                ),
                const Spacer(),
                // Coin + Send button - Figma: star+coin, Send 24h
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.star,
                      color: AppColors.dashboardHighlightYellow,
                      size: 12 * scaleV,
                    ),
                    SizedBox(width: 2 * scale),
                    Text(
                      '${gift.coin}',
                      style: GoogleFonts.roboto(
                        fontSize: 10 * scaleV,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: botGap),
                // Send button - Figma: #ff467e, rounded bottom 14, 24h
                Container(
                  width: w,
                  height: sendHeight,
                  decoration: BoxDecoration(
                    color: AppColors.dashboardPink,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(borderRadius),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Send',
                    style: GoogleFonts.roboto(
                      fontSize: 12 * scaleV,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Celebration overlay - gift_animR.gif on left (normal) and right (flipped)
/// Used when gift is sent in both live and reel. Shows only the GIFs for 2 seconds.
class _GiftSentOverlay extends StatelessWidget {
  const _GiftSentOverlay();

  static const String _animGif = 'assets/animations/gift_animR.gif';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: Colors.transparent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Left: GIF normal
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  _animGif,
                  height: 200.h,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            // Right: same GIF flipped horizontally
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerRight,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..setEntry(0, 0, -1),
                  child: Image.asset(
                    _animGif,
                    height: 200.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
