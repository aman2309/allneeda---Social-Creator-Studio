import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import '../widgets/common/settings_header.dart';
import '../widgets/common/settings_toggle_card.dart';
import '../widgets/common/shield_description_block.dart';

const _kSecurityNotificationsDescription =
    "Lorem Ipsum is simply dummy text of the printing and typesetting "
    "industry. Lorem Ipsum has been the industry's standard dummy text "
    "ever since the 1500s, when an unknown printer took a galley of type "
    "and scrambled it to make a type specimen book.";

/// Security notifications settings page
class SocialSecurityNotificationsPage extends StatefulWidget {
  const SocialSecurityNotificationsPage({super.key});

  @override
  State<SocialSecurityNotificationsPage> createState() =>
      _SocialSecurityNotificationsPageState();
}

class _SocialSecurityNotificationsPageState
    extends State<SocialSecurityNotificationsPage> {
  bool _showSecurityNotifications = false;

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.settingsPageBackgroundOpaque,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SettingsHeader(
                title: 'Security notifications',
                circleBackground: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),
                      const ShieldDescriptionBlock(
                        imageAsset:
                            'assets/icons/social/security_notifications_shield.webp',
                        description: _kSecurityNotificationsDescription,
                      ),
                      SizedBox(height: 20.h),
                      ToggleSettingCard(
                        title: 'Show security notification on this device',
                        description: _kSecurityNotificationsDescription,
                        titleFontSize: 15,
                        descriptionFontSize: 9,
                        value: _showSecurityNotifications,
                        onChanged: (value) =>
                            setState(() => _showSecurityNotifications = value),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
