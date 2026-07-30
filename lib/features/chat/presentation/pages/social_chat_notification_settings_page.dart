import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Social chat notification settings page matching Image 1
class SocialChatNotificationSettingsPage extends StatefulWidget {
  const SocialChatNotificationSettingsPage({super.key});

  @override
  State<SocialChatNotificationSettingsPage> createState() =>
      _SocialChatNotificationSettingsPageState();
}

class _SocialChatNotificationSettingsPageState
    extends State<SocialChatNotificationSettingsPage> {
  bool _pinToTop = false;
  bool _mute = false;
  bool _activities = false;
  bool _allneeda = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Column(
                  children: [
                    _buildSettingsCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          Expanded(
            child: Text(
              'Notification settings',
              textAlign: TextAlign.center,
              style: GoogleFonts.sora(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 48.w), // Balance the back button
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        children: [
          _buildToggleRow(
            icon: Icons.vertical_align_top_rounded,
            title: 'Pin to top',
            value: _pinToTop,
            onChanged: (v) => setState(() => _pinToTop = v),
          ),
          _buildToggleRow(
            icon: Icons.notifications_off_outlined,
            title: 'Mute',
            value: _mute,
            onChanged: (v) => setState(() => _mute = v),
          ),
          const Divider(color: Colors.white12, indent: 50, endIndent: 20),
          _buildToggleRow(
            icon: Icons.access_time_rounded,
            title: 'Activities',
            value: _activities,
            onChanged: (v) => setState(() => _activities = v),
          ),
          _buildToggleRow(
            icon: Icons.blur_on_rounded, // Closest to the logo icon in image
            title: 'Allneeda',
            value: _allneeda,
            onChanged: (v) => setState(() => _allneeda = v),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24.w),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.sora(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: Colors.white,
            activeColor: Colors.black,
            inactiveTrackColor: const Color(0xFF333333),
            inactiveThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
