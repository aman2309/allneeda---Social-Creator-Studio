import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/models/gift_card_model.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_gift.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_gift_model.dart';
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
    this.liveMongoId,
    this.userBalance = 0,
    this.onGiftSent,
  });

  /// Reel ID for reel gift (uses giveVirtualCoinToReel API)
  final int? reelId;

  /// SocialMedia_Live ID for live audience gift (uses giveVirtualCoin API)
  final int? socialMediaLiveId;

  /// SocialMedia_Live MongoDB ObjectId for new Send Gift API
  final String? liveMongoId;

  final int userBalance;
  final void Function(dynamic gift)? onGiftSent;

  static Future<void> show(
    BuildContext context, {
    int? reelId,
    int? socialMediaLiveId,
    String? liveMongoId,
    int userBalance = 0,
    void Function(dynamic gift)? onGiftSent,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LiveGiftBottomSheet(
        reelId: reelId,
        socialMediaLiveId: socialMediaLiveId,
        liveMongoId: liveMongoId,
        userBalance: userBalance,
        onGiftSent: onGiftSent,
      ),
    );
  }

  static void showGiftSentOverlay(BuildContext context, dynamic gift) {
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
  List<dynamic> _gifts =
      []; // Can be List<GiftCardModel> or List<LiveGiftModel>
  bool _isLoading = true;
  String? _error;
  bool _isSending = false;
  String? _selectedGiftId; // Track selected gift for live design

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
      final isLive =
          widget.socialMediaLiveId != null || widget.liveMongoId != null;
      final endpoint = isLive
          ? ApiEndpoints.getAllLiveGifts
          : ApiEndpoints.getAllGiftCardsVirtualCoin;

      final response = await ApiClient.instance.get(endpoint);

      if (response.statusCode == 200 &&
          response.data != null &&
          (response.data['success'] == true)) {
        final List<dynamic> data = response.data['data'] ?? [];

        if (isLive) {
          _gifts = data
              .map((e) => LiveGiftModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _gifts = data
              .map((e) => GiftCardModel.fromJson(e as Map<String, dynamic>))
              .where((g) => g.status)
              .toList();
        }

        if (mounted) {
          setState(() {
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

  Future<void> _sendGift(dynamic gift) async {
    if (_isSending) return;

    final int coinCost = (gift is LiveGiftModel)
        ? gift.coinCost
        : (gift as GiftCardModel).coin;

    if (widget.userBalance > 0 && coinCost > widget.userBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient balance. You need $coinCost coins.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isLive =
        widget.socialMediaLiveId != null || widget.liveMongoId != null;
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
        if (widget.liveMongoId != null && gift is LiveGiftModel) {
          await ApiClient.instance.post(
            ApiEndpoints.sendLiveGift(widget.liveMongoId!),
            data: {
              'giftId': gift.id,
              'quantity': 1,
            },
          );
        } else if (widget.socialMediaLiveId != null) {
          await ApiClient.instance.post(
            ApiEndpoints.giveVirtualCoinToSocialMediaLive(
              widget.socialMediaLiveId!,
            ),
            data: {'virtualCoin': coinCost},
          );
        }
      } else {
        await ApiClient.instance.put(
          ApiEndpoints.giveVirtualCoinToReel(widget.reelId!),
          data: {'virtualCoin': coinCost},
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
        final gap = 12.w;
        const cols = 4;
        final totalGaps = gap * (cols - 1);
        final contentWidth = screenWidth - (horizontalPadding * 2);
        final cardWidth = (contentWidth - totalGaps) / cols;
        // Adjust aspect ratio to match Figma tall cards
        final cardHeight = cardWidth * 1.9;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pull handle
                Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: Center(
                    child: Container(
                      width: 100.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                ),

                // Balance Header - Figma Style
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 18.h,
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
                              'Balance: ',
                              style: GoogleFonts.sora(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Icon(
                              Icons.stars_rounded,
                              color: const Color(0xFFF7B500),
                              size: 17.w,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              '${widget.userBalance}',
                              style: GoogleFonts.sora(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white70,
                          size: 14.w,
                        ),
                      ],
                    ),
                  ),
                ),

                Divider(color: Colors.white.withOpacity(0.08), height: 1),

                // Gifts Grid
                Flexible(
                  child: _isLoading
                      ? SizedBox(
                          height: 300.h,
                          child: ShimmerGridLoader(
                            itemCount: 12,
                            crossAxisCount: 4,
                            childAspectRatio: cardWidth / cardHeight,
                          ),
                        )
                      : _error != null
                      ? _buildErrorWidget()
                      : GridView.builder(
                          padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 30.h),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 16.h,
                                crossAxisSpacing: gap,
                                childAspectRatio: cardWidth / cardHeight,
                              ),
                          itemCount: _gifts.length,
                          itemBuilder: (context, index) {
                            final gift = _gifts[index];
                            final String id = (gift is LiveGiftModel)
                                ? gift.id
                                : (gift as GiftCardModel).id;
                            final String name = (gift is LiveGiftModel)
                                ? gift.name
                                : (gift as GiftCardModel).name;
                            final String? imageUrl = (gift is LiveGiftModel)
                                ? gift.imageUrl
                                : (gift as GiftCardModel).image;
                            final String? emoji = (gift is LiveGiftModel)
                                ? gift.emoji
                                : null;
                            final int coins = (gift is LiveGiftModel)
                                ? gift.coinCost
                                : (gift as GiftCardModel).coin;

                            final bool isSelected = _selectedGiftId == id;

                            return _GiftCard(
                              name: name,
                              imageUrl: imageUrl,
                              emoji: emoji,
                              coins: coins,
                              isSelected: isSelected,
                              isSending: _isSending && isSelected,
                              onTap: () {
                                setState(() {
                                  _selectedGiftId = id;
                                });
                              },
                              onSend: () => _sendGift(gift),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget() {
    return Padding(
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
            TextButton(onPressed: _fetchGifts, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

/// Figma-style gift card.
/// Default state: image, name, coin price.
/// Selected state: image, coin price, "Send" action button (replaces the name).
class _GiftCard extends StatelessWidget {
  const _GiftCard({
    required this.name,
    this.imageUrl,
    this.emoji,
    required this.coins,
    required this.onTap,
    required this.onSend,
    this.isSelected = false,
    this.isSending = false,
  });

  final String name;
  final String? imageUrl;
  final String? emoji;
  final int coins;
  final VoidCallback onTap;
  final VoidCallback onSend;
  final bool isSelected;
  final bool isSending;

  static const Color _accentPink = Color(0xFFFF4D79);

  @override
  Widget build(BuildContext context) {
    // Fixed-height slots below are identical whether the card is selected
    // or not (empty vs filled), so selecting a card never changes its
    // total height — that's what was causing the grid to overflow.
    const double nameSlotHeight = 14;
    const double priceSlotHeight = 15;
    const double buttonSlotHeight = 26;

    return GestureDetector(
      onTap: isSending ? null : (isSelected ? onSend : onTap),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: const Color(0xFF181818),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? _accentPink : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gift image / emoji — fixed size, shrinks only if the card
            // is too small to fit it.
            SizedBox(
              width: 40.w,
              height: 40.w,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _buildVisual(34.w),
                ),
              ),
            ),
            SizedBox(height: 6.h),

            // Name — reserved slot, only filled when not selected.
            SizedBox(
              height: nameSlotHeight.h,
              child: isSelected
                  ? null
                  : Center(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.sora(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFFB8B8B8),
                        ),
                      ),
                    ),
            ),
            SizedBox(height: 3.h),

            // Coin price row — same slot height in both states.
            SizedBox(
              height: priceSlotHeight.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.stars_rounded,
                    color: const Color(0xFFF7B500),
                    size: 12.w,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    coins.toString().padLeft(2, '0'),
                    style: GoogleFonts.sora(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 6.h),

            // Send button — reserved slot, only filled when selected.
            SizedBox(
              width: double.infinity,
              height: buttonSlotHeight.h,
              child: isSelected
                  ? ElevatedButton(
                      onPressed: isSending ? null : onSend,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentPink,
                        disabledBackgroundColor: _accentPink.withOpacity(0.7),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: isSending
                          ? SizedBox(
                              width: 14.w,
                              height: 14.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Send',
                              style: GoogleFonts.sora(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisual(double size) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholder: (_, __) =>
            Icon(Icons.card_giftcard, color: Colors.white24, size: size * 0.7),
        errorWidget: (_, __, ___) =>
            Icon(Icons.card_giftcard, color: Colors.white24, size: size * 0.7),
      );
    } else if (emoji != null && emoji!.isNotEmpty) {
      return Center(
        child: Text(emoji!, style: TextStyle(fontSize: size)),
      );
    }
    return Icon(Icons.card_giftcard, color: Colors.white24, size: size * 0.7);
  }
}

/// Celebration overlay - gift_animR.gif on left (normal) and right (flipped)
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
