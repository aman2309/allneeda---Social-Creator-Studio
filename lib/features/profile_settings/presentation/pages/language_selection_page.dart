import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/containers/grouped_list_box.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/providers/locale_provider.dart';
import '../widgets/display_languages.dart';
import '../widgets/language_picker_page.dart';

/// "Language" settings hub: app display language + translate-posts
/// preferences (all persisted via [LocaleProvider]; only `en`/`ar` actually
/// switch the app's UI locale today — see [LocaleProvider.appLocale]).
class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key});

  String _nameFor(String code) => kDisplayLanguages
      .firstWhere(
        (l) => l.code == code,
        orElse: () => const DisplayLanguage('en-US', 'English (US)'),
      )
      .name;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();

    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(title: 'Language'),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(21.w, 24.h, 21.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GroupedListBox(
                        children: [
                          _NavRow(
                            title: 'App language',
                            value: _nameFor(locale.appLanguageCode),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LanguagePickerPage(
                                  title: 'App language',
                                  selectedCodes: {locale.appLanguageCode},
                                  onDone: (codes) =>
                                      locale.setAppLanguageCode(codes.first),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      GroupedListBox(
                        children: [
                          _ToggleRow(
                            title: 'Always translate posts',
                            subtitle:
                                'Descriptions and captions will be translated, '
                                'except for languages you have excluded.',
                            value: locale.alwaysTranslatePosts,
                            onChanged: locale.setAlwaysTranslatePosts,
                          ),
                          _NavRow(
                            title: 'Translate into',
                            subtitle:
                                'For features that support translation, we '
                                'will translate text into this language when '
                                'translations are turned on.',
                            value: _nameFor(locale.translateIntoCode),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LanguagePickerPage(
                                  title: 'Translate into',
                                  selectedCodes: {locale.translateIntoCode},
                                  onDone: (codes) =>
                                      locale.setTranslateIntoCode(codes.first),
                                ),
                              ),
                            ),
                          ),
                          _NavRow(
                            title: 'Do not translate',
                            subtitle:
                                'Select languages you don\'t want to translate '
                                'automatically.',
                            value: locale.doNotTranslateCodes
                                .map(_nameFor)
                                .join(', '),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LanguagePickerPage(
                                  title: 'Do not translate',
                                  multiSelect: true,
                                  selectedCodes: locale.doNotTranslateCodes,
                                  onDone: locale.setDoNotTranslateCodes,
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 22.w,
            ),
          ),
          SizedBox(width: 16.w),
          Text(
            title,
            style: AppTypography.h5.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.title,
    required this.value,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String value;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20.w,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ],
            ),
            if (subtitle != null) ...[
              SizedBox(height: 6.h),
              Text(
                subtitle!,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.white,
                activeTrackColor: const Color(0xFF34C759),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
