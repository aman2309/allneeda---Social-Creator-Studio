import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';

class SocialTransactionDetailPage extends StatelessWidget {
  const SocialTransactionDetailPage({
    super.key,
    required this.transactionId,
    required this.brand,
    required this.brandHandle,
    required this.amount,
    required this.date,
    required this.time,
    required this.confirmationNumber,
  });

  final String transactionId;
  final String brand;
  final String brandHandle;
  final String amount;
  final String date;
  final String time;
  final String confirmationNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 80.h),
                    _buildSuccessIcon(),
                    SizedBox(height: 20.h),
                    _buildPaymentStatus(),
                    SizedBox(height: 20.h),
                    _buildBrandInfo(),
                    SizedBox(height: 20.h),
                    _buildTransactionDetails(),
                    SizedBox(height: 60.h),
                    _buildDoneButton(context),
                    SizedBox(height: 20.h),
                    _buildShareButton(context),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Transaction details',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessIcon() {
    return Container(
      width: 89.w,
      height: 89.w,
      decoration: BoxDecoration(
        color: const Color(0xFF2DC465),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.check, color: Colors.black, size: 50.w),
    );
  }

  Widget _buildPaymentStatus() {
    return Column(
      children: [
        Text(
          'Payment Received',
          style: AppTypography.bodyLarge.copyWith(
            fontSize: 25.sp,
            color: Colors.white,
            fontWeight: FontWeight.w700,
            height: 1.0,
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          '$brand sent',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
            height: 1.0,
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          amount,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 34.sp,
            color: Colors.white,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildBrandInfo() {
    return Container(
      width: 358.w,
      height: 80.h,
      margin: EdgeInsets.symmetric(horizontal: 15.34.w),
      padding: EdgeInsets.all(10.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/social/brand_nike_avatar.webp',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[300],
                    child: Icon(Icons.business, size: 30.w),
                  );
                },
              ),
            ),
          ),
          SizedBox(width: 14.3.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                brand,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                brandHandle,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetails() {
    return Column(
      children: [
        _buildDetailRow(label: 'Confirmation #', value: confirmationNumber),
        SizedBox(height: 19.5.h),
        _buildDetailRow(label: 'Date', value: date),
        SizedBox(height: 19.5.h),
        _buildDetailRow(label: 'Time', value: time),
      ],
    );
  }

  Widget _buildDetailRow({required String label, required String value}) {
    return SizedBox(
      width: 330.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: Colors.white,
              fontWeight: FontWeight.w400,
              height: 1.0,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoneButton(BuildContext context) {
    return Container(
      width: 322.w,
      height: 48.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.pop(),
          borderRadius: BorderRadius.circular(14.r),
          child: Center(
            child: Text(
              'Done',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 20.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                height: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final receiptText = _buildReceiptText();
        await Share.share(receiptText);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/icons/social/share_icon.webp',
            width: 24.w,
            height: 24.w,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.share,
                size: 24.w,
                color: AppColors.dashboardPink,
              );
            },
          ),
          SizedBox(width: 10.w),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
            ).createShader(bounds),
            child: Text(
              'Share Receipt',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w400,
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildReceiptText() {
    return '''
Payment Received

$brand sent
$amount

Transaction Details:
Confirmation #: $confirmationNumber
Date: $date
Time: $time
Brand: $brand ($brandHandle)

Thank you for your transaction!
''';
  }
}
