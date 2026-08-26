import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/system_notification.dart';

class SystemNotificationDetailPage extends StatelessWidget {
  const SystemNotificationDetailPage({super.key, required this.notification});

  final SystemNotification notification;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          notification.categoryLabel ?? _categoryTitle(),
          style: GoogleFonts.sora(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCategoryBadge(),
            SizedBox(height: 16.h),
            Text(
              notification.title,
              style: GoogleFonts.sora(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              _formatDate(notification.createdAt),
              style: GoogleFonts.sora(
                color: Colors.white38,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              notification.message,
              style: GoogleFonts.sora(
                color: Colors.white70,
                fontSize: 15.sp,
                height: 1.6,
              ),
            ),
            if (notification.actionLabel != null &&
                notification.actionRoute != null) ...[
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF1B6D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: Text(
                    notification.actionLabel!,
                    style: GoogleFonts.sora(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: _categoryColor().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        notification.categoryLabel ?? _categoryTitle(),
        style: GoogleFonts.sora(
          color: _categoryColor(),
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _categoryColor() {
    switch (notification.category.toLowerCase()) {
      case 'report':
        return Colors.amber;
      case 'promotional':
        return Colors.purple;
      case 'account_update':
        return Colors.white;
      case 'message':
        return Colors.blue;
      case 'follow':
        return Colors.purple;
      case 'live':
        return Colors.red;
      default:
        return Colors.teal;
    }
  }

  String _categoryTitle() {
    final cat = notification.category;
    if (cat.isEmpty) return 'Notification';
    return cat[0].toUpperCase() + cat.substring(1);
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${local.day}/${local.month}/${local.year}';
  }
}
