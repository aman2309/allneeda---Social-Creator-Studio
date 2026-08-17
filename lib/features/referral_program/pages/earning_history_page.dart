import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_earning_history_model.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../controller/referral_earning_history_controller.dart';

class EarningHistoryPage extends StatefulWidget {
  const EarningHistoryPage({
    super.key,
  });


  @override
  State<EarningHistoryPage> createState() =>
      _EarningHistoryPageState();
}

class _EarningHistoryPageState
    extends State<EarningHistoryPage> {
  late final ScrollController _scrollController;

  @override
  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();

    _scrollController.addListener(
      _onScroll,
    );

    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        if (!mounted) return;

        context
            .read<ReferralEarningHistoryController>()
            .loadHistory();
      },
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position =
        _scrollController.position;

    if (position.pixels >=
        position.maxScrollExtent - 180) {
      context
          .read<ReferralEarningHistoryController>().loadNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<
        ReferralEarningHistoryController>(
      builder: (
          context,
          controller,
          _,
          ) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),

                SizedBox(height: 18.h),

                _buildPeriodTabs(
                  controller,
                ),

                SizedBox(height: 14.h),

                Expanded(
                  child: RefreshIndicator(
                    color:
                    const Color(0xffFF1D73),
                    backgroundColor:
                    const Color(0xff111111),
                    onRefresh:
                    controller.refreshHistory,
                    child: _buildContent(
                      controller,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(
      BuildContext context,
      ) {
    return SizedBox(
      height: 42.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior:
              HitTestBehavior.opaque,
              onTap: () {
                context.pop();
              },
              child: SizedBox(
                width: 44.w,
                height: 42.h,
                child: Align(
                  alignment:
                  Alignment.centerLeft,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 22.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Earning history',
            style: AppTypography.bodyMedium
                .copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PERIOD TABS
  // =========================================================

  Widget _buildPeriodTabs(
      ReferralEarningHistoryController
      controller,
      ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPeriodTab(
              controller: controller,
              title: 'All time',
              period:
              ReferralEarningHistoryController
                  .allTime,
            ),
          ),

          SizedBox(width: 6.w),

          Expanded(
            child: _buildPeriodTab(
              controller: controller,
              title: 'Last 30 days',
              period:
              ReferralEarningHistoryController
                  .last30Days,
            ),
          ),

          SizedBox(width: 6.w),

          Expanded(
            child: _buildPeriodTab(
              controller: controller,
              title: 'Last 3 months',
              period:
              ReferralEarningHistoryController
                  .last3Months,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodTab({
    required ReferralEarningHistoryController
    controller,
    required String title,
    required String period,
  }) {
    final bool isSelected =
        controller.selectedPeriod ==
            period;

    return GestureDetector(
      behavior:
      HitTestBehavior.opaque,
      onTap: () {
        controller.changePeriod(
          period,
        );
      },
      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 160),
        height: 38.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xffFF1D73)
              : const Color(0xff111111),
          borderRadius:
          BorderRadius.circular(12.r),
        ),
        child: Text(
          title,
          maxLines: 1,
          overflow:
          TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium
              .copyWith(
            color: isSelected
                ? Colors.white
                : const Color(0xff9B9B9B),
            fontSize: 14.sp,
            fontWeight:
            isSelected
                ? FontWeight.w500
                : FontWeight.w400,
            height: 1.0,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // CONTENT
  // =========================================================

  Widget _buildContent(
      ReferralEarningHistoryController
      controller,
      ) {
    if (controller.isLoading &&
        !controller.hasData) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xffFF1D73),
          strokeWidth: 2,
        ),
      );
    }

    if (controller.errorMessage != null &&
        !controller.hasData) {
      return _buildErrorState(
        controller,
      );
    }

    if (controller.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      controller: _scrollController,
      physics:
      const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        left: 18.w,
        right: 18.w,
        bottom: 30.h,
      ),
      itemCount:
      controller.history.length +
          (controller.isLoadingMore
              ? 1
              : 0),
      separatorBuilder: (
          context,
          index,
          ) {
        return SizedBox(
          height: 6.h,
        );
      },
      itemBuilder: (
          context,
          index,
          ) {
        if (index >=
            controller.history.length) {
          return _buildPaginationLoader();
        }

        final item =
        controller.history[index];

        return ReferralEarningItem(
          item: item,
        );
      },
    );
  }

  // =========================================================
  // ERROR
  // =========================================================

  Widget _buildErrorState(
      ReferralEarningHistoryController
      controller,
      ) {
    return ListView(
      physics:
      const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: 30.w,
      ),
      children: [
        SizedBox(
          height: 160.h,
        ),

        Icon(
          Icons.error_outline_rounded,
          color: Colors.white54,
          size: 42.w,
        ),

        SizedBox(height: 14.h),

        Text(
          'Unable to load earning history.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium
              .copyWith(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 8.h),

        Text(
          controller.errorMessage ?? '',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium
              .copyWith(
            color: Colors.white54,
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
          ),
        ),

        SizedBox(height: 20.h),

        Center(
          child: GestureDetector(
            onTap: () {
              controller.loadHistory(
                forceRefresh: true,
              );
            },
            child: Container(
              padding:
              EdgeInsets.symmetric(
                horizontal: 24.w,
                vertical: 11.h,
              ),
              decoration: BoxDecoration(
                color:
                const Color(0xffFF1D73),
                borderRadius:
                BorderRadius.circular(
                  12.r,
                ),
              ),
              child: Text(
                'Retry',
                style: AppTypography
                    .bodyMedium
                    .copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // EMPTY
  // =========================================================

  Widget _buildEmptyState() {
    return ListView(
      physics:
      const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 190.h,
        ),

        Icon(
          Icons.receipt_long_outlined,
          color: Colors.white38,
          size: 42.w,
        ),

        SizedBox(height: 14.h),

        Text(
          'No earning history yet.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium
              .copyWith(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 6.h),

        Text(
          'Your referral earnings will appear here.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium
              .copyWith(
            color: const Color(0xff9B9B9B),
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // PAGINATION LOADER
  // =========================================================

  Widget _buildPaginationLoader() {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 16.h,
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            color: Color(0xffFF1D73),
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }
}


// ===========================================================
// EARNING HISTORY ITEM
// ===========================================================

class ReferralEarningItem
    extends StatelessWidget {
  const ReferralEarningItem({
    super.key,
    required this.item,
  });

  final ReferralEarningHistoryModel item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66.h,
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.center,
        children: [
          _buildLeadingIcon(),

          SizedBox(width: 12.w),

          Expanded(
            child: _buildTitleSection(),
          ),

          SizedBox(width: 8.w),

          _buildAmountSection(),
        ],
      ),
    );
  }

  // =========================================================
  // LEADING ICON
  // =========================================================

  Widget _buildLeadingIcon() {
    if (item.isReferral &&
        item.friend != null &&
        item.friend!.image
            .trim()
            .isNotEmpty) {
      return Container(
        width: 48.w,
        height: 48.w,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        clipBehavior:
        Clip.antiAlias,
        child: Image.network(
          item.friend!.image,
          fit: BoxFit.cover,
          errorBuilder: (
              context,
              error,
              stackTrace,
              ) {
            return _buildFallbackPerson();
          },
        ),
      );
    }

    return _buildDollarIcon();
  }

  Widget _buildFallbackPerson() {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xff303030),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_outline_rounded,
        color: Colors.white,
        size: 25.w,
      ),
    );
  }

  Widget _buildDollarIcon() {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xff303030),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '\$',
        style: AppTypography.bodyMedium
            .copyWith(
          color: Colors.white,
          fontSize: 22.sp,
          fontWeight: FontWeight.w400,
          height: 1,
        ),
      ),
    );
  }

  // =========================================================
  // TITLE + DATE
  // =========================================================

  Widget _buildTitleSection() {
    return Column(
      mainAxisAlignment:
      MainAxisAlignment.center,
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          item.displayTitle,
          maxLines: 1,
          overflow:
          TextOverflow.ellipsis,
          style: AppTypography.bodyMedium
              .copyWith(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            height: 1.0,
          ),
        ),

        SizedBox(height: 7.h),

        Text(
          _formatDate(
            item.createdAt,
          ),
          maxLines: 1,
          overflow:
          TextOverflow.ellipsis,
          style: AppTypography.bodyMedium
              .copyWith(
            color: const Color(0xff9B9B9B),
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // AMOUNT + STATUS
  // =========================================================

  Widget _buildAmountSection() {
    return SizedBox(
      width: 66.w,
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,
        crossAxisAlignment:
        CrossAxisAlignment.end,
        children: [
          Text(
            item.formattedAmount,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppTypography.bodyMedium
                .copyWith(
              color: const Color(0xff27C840),
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
          ),

          SizedBox(height: 7.h),

          Text(
            item.status.isEmpty
                ? 'Earned'
                : item.status,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppTypography.bodyMedium
                .copyWith(
              color: const Color(0xff9B9B9B),
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DATE FORMAT
  // =========================================================

  String _formatDate(
      DateTime? date,
      ) {
    if (date == null) {
      return '';
    }

    final localDate =
    date.toLocal();

    final day =
        localDate.day;

    final month =
    _monthName(
      localDate.month,
    );

    return '${_ordinal(day)} $month ${localDate.year}';
  }

  String _monthName(
      int month,
      ) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month < 1 ||
        month > 12) {
      return '';
    }

    return months[month - 1];
  }

  String _ordinal(
      int day,
      ) {
    if (day >= 11 &&
        day <= 13) {
      return '${day}th';
    }

    switch (day % 10) {
      case 1:
        return '${day}st';

      case 2:
        return '${day}nd';

      case 3:
        return '${day}rd';

      default:
        return '${day}th';
    }
  }
}