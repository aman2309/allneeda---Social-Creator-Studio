import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/providers/social_create_provider.dart';

class LiveSettingsBottomSheet {
  /// Shows the Live Settings bottom sheet. Returns when dismissed.
  static Future<void> show(BuildContext context, {SocialCreateProvider? provider}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LiveSettingsContent(provider: provider),
    );
  }
}

class _LiveSettingsContent extends StatefulWidget {
  const _LiveSettingsContent({Key? key, this.provider}) : super(key: key);

  final SocialCreateProvider? provider;

  @override
  State<_LiveSettingsContent> createState() => _LiveSettingsContentState();
}

class _LiveSettingsContentState extends State<_LiveSettingsContent> {

  Widget _buildRow({
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 6.h),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: 12.w),
              trailing,
            ] else
              Icon(
                Icons.chevron_right,
                color: Colors.white24,
                size: 28.w,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, controller) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B1F),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              // handle
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Text(
                      'Settings',
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 20.w),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Divider(color: Colors.white12, height: 1),

              Expanded(
                child: ListView(
                  controller: controller,
                  padding: EdgeInsets.zero,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      child: Text(
                        'These settings apply to all LIVE videos',
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                    Divider(color: Colors.white12),

                    _buildRow(title: 'Moderators', subtitle: null, onTap: () {}),
                    Divider(color: Colors.white12),

                    _buildRow(
                      title: 'About me',
                      subtitle: 'Introduce yourself and your LIVE.',
                      onTap: () {},
                    ),
                    Divider(color: Colors.white12),

                    _buildRow(title: 'Support nonprofit', onTap: () {}),
                    Divider(color: Colors.white12),

                    _buildRow(
                      title: 'Audience controls',
                      subtitle: 'This LIVE is limited to those aged 18 years and older.',
                    trailing: Switch(
                      value: (widget.provider ?? Provider.of<SocialCreateProvider>(context)).liveAudience18Plus,
                      onChanged: (v) {
                        (widget.provider ?? Provider.of<SocialCreateProvider>(context, listen: false)).setLiveAudience18Plus(v);
                      },
                      activeColor: const Color(0xFFFF467E),
                    ),
                    ),
                    Divider(color: Colors.white12),

                    _buildRow(
                      title: 'Captions',
                      subtitle:
                          'Allow auto-generated captions to be shown to your viewers during LIVE if available. It can only be turned on or off before going LIVE.',
                    trailing: Switch(
                      value: (widget.provider ?? Provider.of<SocialCreateProvider>(context)).liveCaptionsEnabled,
                      onChanged: (v) {
                        (widget.provider ?? Provider.of<SocialCreateProvider>(context, listen: false)).setLiveCaptionsEnabled(v);
                      },
                      activeColor: const Color(0xFFFF467E),
                    ),
                    ),
                    Divider(color: Colors.white12),

                    _buildRow(
                      title: 'LIVE Gifts',
                      subtitle: 'Allow viewers to send Gifts during your LIVE.',
                    trailing: Switch(
                      value: (widget.provider ?? Provider.of<SocialCreateProvider>(context)).liveGiftsEnabled,
                      onChanged: (v) {
                        (widget.provider ?? Provider.of<SocialCreateProvider>(context, listen: false)).setLiveGiftsEnabled(v);
                      },
                      activeColor: const Color(0xFFFF467E),
                    ),
                    ),
                    Divider(color: Colors.white12),

                    _buildRow(title: 'Rankings', onTap: () {}),
                    Divider(color: Colors.white12),

                    _buildRow(title: 'Comment settings', onTap: () {}),
                    Divider(color: Colors.white12),

                    _buildRow(
                      title: 'Content disclosure',
                      subtitle: 'Disclose the content promoted in this LIVE.',
                      onTap: () {},
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

