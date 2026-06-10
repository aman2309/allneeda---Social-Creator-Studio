import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/profile_settings/domain/entities/notification_setting.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/providers/profile_settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  late final List<_NotificationOption> _options;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _options = [
      _NotificationOption(
        title: 'Order Updates',
        defaultValue: true,
        apiType: 'Order Updates',
      ),
      _NotificationOption(
        title: 'Promotions',
        defaultValue: false,
        apiType: 'Promotions',
      ),
      _NotificationOption(
        title: 'Discounts',
        defaultValue: false,
        apiType: 'Discounts',
      ),
    ];
  }

  void _saveSettings(ProfileSettingsProvider provider) {
    final notifications = _options
        .where((opt) => opt.apiType != null)
        .map(
          (opt) => NotificationSetting(type: opt.apiType!, status: opt.value),
        )
        .toList();

    // Use existing values from profile setting if available, otherwise use defaults
    final existingSetting = provider.profileSetting;
    provider
        .saveSettings(
          smsAlerts: existingSetting?.smsAlerts ?? false,
          appTheme: existingSetting?.appTheme ?? 'Red & White',
          termsCondition: existingSetting?.termsCondition ?? false,
          privacyPolicy: existingSetting?.privacyPolicy ?? false,
          notifications: notifications,
        )
        .then((_) {
          if (provider.error == null) {
            AppSnackbar.showSuccess('Settings saved successfully');
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => di.sl<ProfileSettingsProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<ProfileSettingsProvider>(
            builder: (context, provider, _) {
              // Load profile settings on first build
              if (!_hasInitialized) {
                _hasInitialized = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.loadProfileSettings().then((_) {
                    if (provider.profileSetting != null) {
                      final savedSettings = provider.profileSetting!;
                      for (var i = 0; i < _options.length; i++) {
                        if (_options[i].apiType != null) {
                          // Find matching notification or use default
                          bool status = _options[i].defaultValue;
                          try {
                            final matchingNotification = savedSettings
                                .notifications
                                .firstWhere(
                                  (n) => n.type == _options[i].apiType,
                                );
                            status = matchingNotification.status;
                          } catch (e) {
                            // No matching notification found, use default
                            status = _options[i].defaultValue;
                          }

                          _options[i] = _options[i].copyWith(value: status);
                        }
                      }
                      setState(() {});
                    }
                  });
                });
              }

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        SizedBox(
                          width: 40.w,
                          height: 40.w,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12.r),
                              onTap: () => context.pop(),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                size: 20.w,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'Notification Settings',
                              style: AppTypography.h4.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 40.w),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.only(
                            left: 12.w,
                            right: 12.w,
                            top: 12.h,
                            bottom: 16.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0F0),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 10.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(11.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 16.r,
                                  offset: Offset(0, 4.h),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < _options.length; i++) ...[
                                  _NotificationSettingTile(
                                    title: _options[i].title,
                                    value: _options[i].value,
                                    isLoading:
                                        false, // Don't show loading on individual toggles
                                    onChanged: (value) {
                                      setState(() {
                                        _options[i] = _options[i].copyWith(
                                          value: value,
                                        );
                                      });
                                    },
                                  ),
                                  if (i != _options.length - 1)
                                    SizedBox(height: 12.h),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Save Settings Button
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                      child: _SaveSettingsButton(
                        isLoading: provider.isLoading,
                        onPressed: () => _saveSettings(provider),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NotificationOption {
  const _NotificationOption({
    required this.title,
    required this.defaultValue,
    this.apiType,
    bool? value,
  }) : value = value ?? defaultValue;

  final String title;
  final bool defaultValue;
  final String? apiType; // API type for mapping to backend
  final bool value;

  _NotificationOption copyWith({bool? value}) {
    return _NotificationOption(
      title: title,
      defaultValue: defaultValue,
      apiType: apiType,
      value: value ?? this.value,
    );
  }
}

class _NotificationSettingTile extends StatelessWidget {
  const _NotificationSettingTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.isLoading = false,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            offset: Offset(2.w, 4.h),
            blurRadius: 16.r,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: value,
              onChanged: isLoading ? null : onChanged,
              activeTrackColor: AppColors.brandRed,
              activeThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFD9D9D9),
              inactiveThumbColor: Colors.white,
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveSettingsButton extends StatelessWidget {
  const _SaveSettingsButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandRed,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.brandRed.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: ThemedLoader(useLightColor: true, strokeWidth: 2),
              )
            : Text(
                'Save Settings',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
