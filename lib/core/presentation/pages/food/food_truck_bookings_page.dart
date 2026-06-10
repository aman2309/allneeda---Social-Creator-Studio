import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class FoodTruckBookingsPage extends StatelessWidget {
  const FoodTruckBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bookings = _FoodTruckBooking.demoBookings(l10n);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Row(
                children: [
                  const _BackButton(),
                  SizedBox(width: 12.w),
                  Text(
                    l10n.foodTruckBookingsTitle,
                    style: AppTypography.h2.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                itemBuilder: (context, index) {
                  final booking = bookings[index];
                  return _BookingCard(
                    booking: booking,
                    onTrackDetails: () => _showTrackingDialog(context, booking),
                    onDownloadInvoice: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.proBizComingSoon)),
                      );
                    },
                  );
                },
                separatorBuilder: (_, __) => SizedBox(height: 16.h),
                itemCount: bookings.length,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTrackingDialog(
    BuildContext context,
    _FoodTruckBooking booking,
  ) async {
    final initialResult = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _BookingDetailsDialog(booking: booking),
    );

    if (initialResult == true && context.mounted) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _PaymentSummaryDialog(booking: booking),
      );
    }
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        child: Icon(Icons.arrow_back_ios, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _FoodTruckBooking {
  const _FoodTruckBooking({
    required this.id,
    required this.truckName,
    required this.cuisine,
    required this.bookingType,
    required this.eventDate,
    required this.timeSlot,
    required this.guestCount,
    required this.status,
    required this.eventType,
    required this.venueAddress,
    required this.specialNotes,
    required this.amountPaid,
    required this.costPerGuest,
    required this.setupFee,
    required this.taxes,
    required this.paymentStatus,
    required this.paymentMode,
    required this.paymentId,
    required this.paymentDate,
  });

  final String id;
  final String truckName;
  final String cuisine;
  final String bookingType;
  final String eventDate;
  final String timeSlot;
  final String guestCount;
  final String status;
  final String eventType;
  final String venueAddress;
  final String specialNotes;
  final String amountPaid;
  final String costPerGuest;
  final String setupFee;
  final String taxes;
  final String paymentStatus;
  final String paymentMode;
  final String paymentId;
  final String paymentDate;

  static List<_FoodTruckBooking> demoBookings(AppLocalizations l10n) {
    return [
      _FoodTruckBooking(
        id: '#TBOOK812345',
        truckName: 'Tandoori Trails',
        cuisine: 'North Indian, Grill',
        bookingType: 'Catering',
        eventDate: 'Aug 4, 2025',
        timeSlot: '6:30 PM – 10:00 PM',
        guestCount: '120 guests',
        status: l10n.foodTruckStatusInProgress,
        eventType: 'Wedding Celebration',
        venueAddress: 'Lush Garden Banquet, JP Nagar, Bangalore',
        specialNotes:
            '"Outdoor setup; truck must arrive by 5:45 PM. No power available onsite."',
        amountPaid: '₹39,375',
        costPerGuest: '₹300',
        setupFee: '₹1,500',
        taxes: '₹1,875',
        paymentStatus: '✓ Paid',
        paymentMode: 'Online – Razorpay',
        paymentId: 'PAY%6464',
        paymentDate: 'July 28, 2025',
      ),
    ];
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.onTrackDetails,
    required this.onDownloadInvoice,
  });

  final _FoodTruckBooking booking;
  final VoidCallback onTrackDetails;
  final VoidCallback onDownloadInvoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFDEDEDE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.id,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF8F8F8F),
                ),
              ),
              Text(
                booking.status,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF102AEC),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            '🚛 ${booking.truckName}',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 8.h),
          _InfoRow(text: '🍽️ ${booking.cuisine}'),
          _InfoRow(text: '🎯 ${booking.bookingType}'),
          _InfoRow(text: '📅 ${booking.eventDate}  |  ⏰ ${booking.timeSlot}'),
          _InfoRow(text: '📍 ${booking.venueAddress}'),
          _InfoRow(text: '👥 ${booking.guestCount}  🎉 ${booking.eventType}'),
          SizedBox(height: 8.h),
          Text(
            '${l10n.foodTruckAmountPaid} ${booking.amountPaid}',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF26ACB8),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF303030),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: onTrackDetails,
                  child: Text(
                    l10n.foodTruckTrackDetails,
                    style: AppTypography.button.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF00B545)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: onDownloadInvoice,
                  child: Text(
                    l10n.foodTruckDownloadInvoice,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF00B545),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF5B5B5B),
        ),
      ),
    );
  }
}

class _BookingDetailsDialog extends StatelessWidget {
  const _BookingDetailsDialog({required this.booking});

  final _FoodTruckBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: AppColors.brandRed, width: 1.w),
      ),
      child: Container(
        constraints: BoxConstraints(maxWidth: 335.w),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                l10n.foodTruckBookingDetailsTitle,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Divider(
              height: 1.h,
              thickness: 1.h,
              color: const Color(0xFFD9D9D9),
            ),
            SizedBox(height: 13.h),
            _DialogRow(
              label: '🆔 ${l10n.foodTruckBookingId}',
              value: booking.id,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '🚛 ${l10n.foodTruckTruckName}',
              value: booking.truckName,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '🍽️ ${l10n.foodTruckCuisineType}',
              value: booking.cuisine,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '🛠️ ${l10n.foodTruckBookingType}',
              value: booking.bookingType,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '📅 ${l10n.foodTruckEventDate}',
              value: booking.eventDate,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '🕒 ${l10n.foodTruckTimeSlot}',
              value: booking.timeSlot,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '👥 ${l10n.foodTruckGuestCount}',
              value: booking.guestCount,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '📌 ${l10n.foodTruckStatus}',
              value: '🟡 ${booking.status}',
              valueStyle: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF102AEC),
              ),
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '🎉 ${l10n.foodTruckEventType}',
              value: booking.eventType,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '📍 ${l10n.foodTruckVenueAddress}',
              value: booking.venueAddress,
              multiline: true,
              rightAligned: true,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '📝 ${l10n.foodTruckSpecialNotes}',
              value: booking.specialNotes,
              multiline: true,
              fullWidth: true,
            ),
            SizedBox(height: 24.h),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 121.w,
                height: 40.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF303030),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(
                    l10n.foodTruckDialogNext,
                    style: AppTypography.button.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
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

class _PaymentSummaryDialog extends StatelessWidget {
  const _PaymentSummaryDialog({required this.booking});

  final _FoodTruckBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: AppColors.brandRed, width: 1.w),
      ),
      child: Container(
        constraints: BoxConstraints(maxWidth: 500.w),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                l10n.foodTruckAmountSummaryTitle,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Divider(
              height: 1.h,
              thickness: 1.h,
              color: const Color(0xFFD9D9D9),
            ),
            SizedBox(height: 13.h),
            _DialogRow(
              label: '🍽️ ${l10n.foodTruckCostPerGuest}',
              value: booking.costPerGuest,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '👥 ${l10n.foodTruckGuestCount}',
              value: booking.guestCount.split(' ')[0],
            ),
            SizedBox(height: 14.h),
            _DialogRow(label: '🧾 ${l10n.foodTruckSubtotal}', value: '₹36,000'),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '🚛 ${l10n.foodTruckSetupFee}',
              value: booking.setupFee,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '💸 ${l10n.foodTruckTaxes}',
              value: booking.taxes,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '💳 ${l10n.foodTruckTotalAmount}',
              value: booking.amountPaid,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '💰 ${l10n.foodTruckPaymentStatus}',
              value: '✅ Paid',
              valueStyle: AppTypography.bodyMedium.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF00B545),
              ),
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: l10n.foodTruckPaymentMode,
              value: booking.paymentMode,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: l10n.foodTruckPaymentId,
              value: booking.paymentId,
            ),
            SizedBox(height: 14.h),
            _DialogRow(
              label: '📅 ${l10n.foodTruckPaymentDate}',
              value: booking.paymentDate,
              rightAligned: true,
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF303030),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        l10n.foodTruckDialogBack,
                        style: AppTypography.button.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.brandRed, width: 1.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.proBizComingSoon)),
                        );
                      },
                      child: Text(
                        l10n.foodTruckDialogCancel,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.brandRed,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogRow extends StatelessWidget {
  const _DialogRow({
    required this.label,
    required this.value,
    this.multiline = false,
    this.valueStyle,
    this.rightAligned = false,
    this.fullWidth = false,
  });

  final String label;
  final String value;
  final bool multiline;
  final TextStyle? valueStyle;
  final bool rightAligned;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = AppTypography.h6.copyWith(
      fontSize: 13.sp,
      fontWeight: FontWeight.w500,
      color: Colors.black,
    );

    if (fullWidth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF5B5B5B),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            value,
            style: valueStyle ?? defaultStyle,
            textAlign: TextAlign.left,
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF5B5B5B),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: valueStyle ?? defaultStyle,
          textAlign: rightAligned || multiline
              ? TextAlign.right
              : TextAlign.left,
          maxLines: multiline ? null : 1,
          overflow: multiline ? null : TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
