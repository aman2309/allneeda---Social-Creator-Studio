import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/radio_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'display_languages.dart';

/// Shared Cancel/title/Done language list picker, used for the App
/// language, Translate into, and Do not translate screens — single-select
/// or multi-select depending on [multiSelect].
class LanguagePickerPage extends StatefulWidget {
  const LanguagePickerPage({
    super.key,
    required this.title,
    required this.selectedCodes,
    required this.onDone,
    this.multiSelect = false,
    this.options = kDisplayLanguages,
  });

  final String title;
  final Set<String> selectedCodes;
  final ValueChanged<Set<String>> onDone;
  final bool multiSelect;
  final List<DisplayLanguage> options;

  @override
  State<LanguagePickerPage> createState() => _LanguagePickerPageState();
}

class _LanguagePickerPageState extends State<LanguagePickerPage> {
  late Set<String> _selected = {...widget.selectedCodes};

  void _toggle(String code) {
    setState(() {
      if (widget.multiSelect) {
        _selected.contains(code) ? _selected.remove(code) : _selected.add(code);
      } else {
        _selected = {code};
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBar(
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        'Cancel',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 16.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        widget.onDone(_selected);
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'Done',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          color: AppColors.socialPrimaryAction,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: widget.options.length,
                  itemBuilder: (context, index) {
                    final option = widget.options[index];
                    final isSelected = _selected.contains(option.code);
                    return InkWell(
                      onTap: () => _toggle(option.code),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.name,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 15.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            RadioIndicator(selected: isSelected),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
