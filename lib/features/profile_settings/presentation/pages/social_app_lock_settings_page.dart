import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import '../widgets/common/settings_header.dart';
import '../widgets/common/settings_toggle_card.dart';

/// App lock settings page for managing app-level lock preferences
class SocialAppLockSettingsPage extends StatefulWidget {
  const SocialAppLockSettingsPage({super.key});

  @override
  State<SocialAppLockSettingsPage> createState() =>
      _SocialAppLockSettingsPageState();
}

class _SocialAppLockSettingsPageState extends State<SocialAppLockSettingsPage> {
  bool _requireFaceId = false;

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SettingsHeader(title: 'App lock', circleBackground: true),
              SizedBox(height: 32.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: ToggleSettingCard(
                  title: 'Require Face ID',
                  description:
                      'Lorem Ipsum is simply dummy text of the printing and '
                      "typesetting industry. Lorem Ipsum has been the "
                      "industry's standard dummy text ever since the 1500s",
                  height: 86.h,
                  maxLines: 2,
                  value: _requireFaceId,
                  onChanged: (value) => setState(() => _requireFaceId = value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
