import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';

class RatingOverlay extends StatefulWidget {
  const RatingOverlay({
    super.key,
    required this.reel,
    required this.onStarTap,
  });

  final DashboardFeedItemData reel;

  final Future<void> Function(int rating) onStarTap;

  @override
  State<RatingOverlay> createState() => _RatingOverlayState();
}

class _RatingOverlayState extends State<RatingOverlay> {
  late int _selectedRating;

  late bool _alreadyRated;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _selectedRating = widget.reel.myStarRating ?? 0;

    _alreadyRated =
        widget.reel.votedByMe == true ||
            (widget.reel.myStarRating ?? 0) > 0;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.reel.captionKey.isEmpty
              ? "Rate this"
              : widget.reel.captionKey,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20.sp,
          ),
        ),

        SizedBox(height: 6.h),

        const Text(
          "Rate and earn points.",
          style: TextStyle(
            color: Colors.white70,
          ),
        ),

        SizedBox(height: 4.h),

        if ((widget.reel.expiresAt ?? "").isNotEmpty)
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: Colors.white70,
                size: 14,
              ),

              SizedBox(width: 6.w),

              Text(
                _timeLeft(widget.reel.expiresAt!),
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),

        SizedBox(height: 18.h),

        Row(
          children: List.generate(
            5,
                (index) {
              final rating = index + 1;

              final selected = rating <= _selectedRating;

              return GestureDetector(
                onTap: (_alreadyRated || _isSubmitting)
                    ? null
                    : () async {
                  setState(() {
                    _selectedRating = rating;
                    _isSubmitting = true;
                  });

                  try {
                    await widget.onStarTap(rating);

                    if (!mounted) return;

                    setState(() {
                      _alreadyRated = true;
                    });
                  } catch (_) {
                    if (!mounted) return;

                    setState(() {
                      _selectedRating =
                          widget.reel.myStarRating ?? 0;
                    });
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isSubmitting = false;
                      });
                    }
                  }
                },
                child: Padding(
                  padding: EdgeInsets.only(right: 10.w),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      selected
                          ? Icons.star
                          : Icons.star_border,
                      key: ValueKey(selected),
                      size: 32.sp,
                      color: selected
                          ? Colors.amber
                          : Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        SizedBox(height: 12.h),

        if ((widget.reel.totalRatings ?? 0) > 0)
          Text(
            "${widget.reel.averageRating ?? 0} ★  •  ${widget.reel.totalRatings} Ratings",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
            ),
          ),
      ],
    );
  }

  String _timeLeft(String expiry) {
    try {
      final end = DateTime.parse(expiry).toLocal();

      final diff = end.difference(DateTime.now());

      if (diff.isNegative) {
        return "Ended";
      }

      if (diff.inDays > 0) {
        return "Ends in ${diff.inDays}d";
      }

      if (diff.inHours > 0) {
        return "Ends in ${diff.inHours}h";
      }

      if (diff.inMinutes > 0) {
        return "Ends in ${diff.inMinutes}m";
      }

      return "Ending";
    } catch (_) {
      return "";
    }
  }
}