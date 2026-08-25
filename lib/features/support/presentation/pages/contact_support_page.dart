import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/system/transparent_status_bar.dart';
import 'package:mr_amani_customer_app/features/support/presentation/providers/support_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// "Facing any issue?" support-ticket form — category + description,
/// submitted via the same [SupportProvider.submitReportIssue] usecase the
/// report-issue flow already uses.
class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  static const _categories = [
    'Account & login',
    'Billing & payments',
    'Technical support',
    'Bug reports',
    'Feature request',
    'General inquires',
    'Security and privacy',
    'Password reset',
    'Notification and emails',
  ];

  final _descriptionController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit(SupportProvider provider) async {
    if (_selectedCategory == null ||
        _descriptionController.text.trim().isEmpty) {
      AppSnackbar.showError(
        'Please select a category and describe your issue',
        context: context,
      );
      return;
    }

    await provider.submitReportIssue(
      branchId: 1,
      typeIssue: _selectedCategory!,
      description: _descriptionController.text.trim(),
    );

    if (!mounted) return;
    if (provider.reportIssueError != null) {
      AppSnackbar.showError(
        provider.reportIssueError!.message ?? 'Failed to submit your issue',
        context: context,
      );
      return;
    }

    AppSnackbar.showSuccess('Your issue has been submitted', context: context);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<ProfileProvider>().userProfile?.email;

    return ChangeNotifierProvider(
      create: (_) => di.sl<SupportProvider>(),
      child: Consumer<SupportProvider>(
        builder: (context, provider, _) {
          return TransparentStatusBar(
            child: Scaffold(
              backgroundColor: AppColors.settingsPageBackgroundOpaque,
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _Header(title: 'Customer support'),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Facing any issue ?',
                              style: AppTypography.h4.copyWith(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              "Contact the Allneeda support team. We'll review "
                              "your issue and let you know the feedback within "
                              "3 business days.",
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.sp,
                                color: Colors.white.withValues(alpha: 0.6),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            if (email != null && email.isNotEmpty)
                              Row(
                                children: [
                                  Container(
                                    width: 40.w,
                                    height: 40.w,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF2A2A2A),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.mail_outline,
                                      color: Colors.white,
                                      size: 18.w,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Text(
                                    email,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 15.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            SizedBox(height: 24.h),
                            _FieldLabel('Select category'),
                            SizedBox(height: 8.h),
                            _CategoryDropdown(
                              value: _selectedCategory,
                              options: _categories,
                              onChanged: (v) =>
                                  setState(() => _selectedCategory = v),
                            ),
                            SizedBox(height: 24.h),
                            _FieldLabel('Your issue'),
                            SizedBox(height: 8.h),
                            _IssueField(controller: _descriptionController),
                            SizedBox(height: 24.h),
                            _SubmitButton(
                              isLoading: provider.isSubmittingIssue,
                              onTap: provider.isSubmittingIssue
                                  ? null
                                  : () => _submit(provider),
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
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SizedBox(
            height: 32.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.pop(),
                      child: Padding(
                        padding: EdgeInsets.all(6.w),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20.w,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  title,
                  style: AppTypography.h5.copyWith(
                    fontSize: 18.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Divider(height: 1.h, color: Colors.white.withValues(alpha: 0.1)),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 15.sp,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(text: text),
          TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.cameraRecordGradientStart),
          ),
        ],
      ),
    );
  }
}

/// A tap-to-expand category picker: an inline flat list with dividers
/// opens directly below the field, rather than a floating native menu.
class _CategoryDropdown extends StatefulWidget {
  const _CategoryDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  State<_CategoryDropdown> createState() => _CategoryDropdownState();
}

class _CategoryDropdownState extends State<_CategoryDropdown> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: () => setState(() => _isOpen = !_isOpen),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.value ?? '-select the support category-',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: widget.value == null
                          ? Colors.white.withValues(alpha: 0.5)
                          : Colors.white,
                    ),
                  ),
                ),
                Icon(
                  _isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
        if (_isOpen)
          Container(
            margin: EdgeInsets.only(top: 8.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(14.r),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widget.options.length; i++) ...[
                  InkWell(
                    onTap: () {
                      widget.onChanged(widget.options[i]);
                      setState(() => _isOpen = false);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: Text(
                        widget.options[i],
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (i < widget.options.length - 1)
                    Divider(
                      height: 1.h,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _IssueField extends StatelessWidget {
  const _IssueField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: TextField(
        controller: controller,
        minLines: 8,
        maxLines: 8,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 14.sp,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.all(16.w),
          border: InputBorder.none,
          hintText: 'Describe your issue here...',
          hintStyle: AppTypography.bodyMedium.copyWith(
            fontSize: 14.sp,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.onTap, this.isLoading = false});

  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          color: AppColors.socialPrimaryAction,
          borderRadius: BorderRadius.circular(12.r),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
              )
            : Text(
                'Submit',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
