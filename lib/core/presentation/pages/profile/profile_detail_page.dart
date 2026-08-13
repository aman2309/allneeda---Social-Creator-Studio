import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class ProfileDetailViewData {
  const ProfileDetailViewData({
    required this.fullName,
    required this.email,
    required this.contactNumber,
    required this.address,
    required this.dateOfBirth,
    required this.gender,
    required this.preferredLanguage,
    this.avatarInitials,
    this.avatarPath,
  });

  static const ProfileDetailViewData fallback = ProfileDetailViewData(
    fullName: 'Abhishek Raj',
    email: 'abhiraj234@gmail.com',
    contactNumber: '+91 99802 88787',
    address: '#21/6 Dimeraraj House Near Kandoi, Noida',
    dateOfBirth: '19/04/1992',
    gender: 'Male',
    preferredLanguage: 'English',
    avatarInitials: 'AR',
    avatarPath: 'assets/images/profile/profile_abhishek_raj.webp',
  );

  final String fullName;
  final String email;
  final String contactNumber;
  final String address;
  final String dateOfBirth;
  final String gender;
  final String preferredLanguage;
  final String? avatarInitials;
  final String? avatarPath;

  ProfileDetailViewData copyWith({
    String? fullName,
    String? email,
    String? contactNumber,
    String? address,
    String? dateOfBirth,
    String? gender,
    String? preferredLanguage,
    String? avatarInitials,
    String? avatarPath,
  }) {
    return ProfileDetailViewData(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      contactNumber: contactNumber ?? this.contactNumber,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}

class ProfileDetailPage extends StatefulWidget {
  const ProfileDetailPage({super.key, this.profile});

  final ProfileDetailViewData? profile;

  @override
  State<ProfileDetailPage> createState() => _ProfileDetailPageState();
}

class _ProfileDetailPageState extends State<ProfileDetailPage> {
  late ProfileDetailViewData _profile;
  int _disappearingSelection = 3;
  int _muteSelection = 3;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile ?? ProfileDetailViewData.fallback;
  }

  Future<void> _onEditProfile() async {
    final updated = await context.push<ProfileDetailViewData>(
      AppRoutes.profileEdit,
      extra: _profile,
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
    }
  }

  void _handleBack() {
    context.pop(_profile);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _handleBack();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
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
                          onTap: _handleBack,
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
                          'Full Profile',
                          style: AppTypography.h4.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlack,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 40.w,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12.r),
                            onTap: _onEditProfile,
                            child: Icon(
                              Icons.edit_outlined,
                              size: 24.w,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 24.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brandRed.withValues(alpha: 0.1),
                            blurRadius: 18.r,
                            offset: Offset(0, 12.h),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _ProfileAvatar(
                            initials: _profile.avatarInitials,
                            avatarPath: _profile.avatarPath,
                          ),
                          SizedBox(height: 24.h),
                          _ProfileDetailItem(
                            label: 'Full Name:',
                            value: _profile.fullName,
                          ),
                          SizedBox(height: 16.h),
                          _ProfileDetailItem(
                            label: 'Email:',
                            value: _profile.email,
                          ),
                          SizedBox(height: 16.h),
                          _ProfileDetailItem(
                            label: 'Contact Number:',
                            value: _profile.contactNumber,
                          ),
                          SizedBox(height: 16.h),
                          _ProfileDetailItem(
                            label: 'Address:',
                            value: _profile.address,
                            isMultiline: true,
                          ),
                          SizedBox(height: 16.h),
                          _ProfileDetailItem(
                            label: 'Date of Birth :',
                            value: _profile.dateOfBirth,
                          ),
                          SizedBox(height: 16.h),
                          _ProfileDetailItem(
                            label: 'Gender :',
                            value: _profile.gender,
                          ),
                          SizedBox(height: 16.h),
                          _ProfileDetailItem(
                            label: 'Preferred Language :',
                            value: _profile.preferredLanguage,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // SizedBox(height: 24.h),
                // _ChatControlsSection(
                //   onDisappearingTap: () => _showDisappearingSheet(),
                //   onMuteTap: () => _showMuteSheet(),
                //   onBlockTap: () => _showBlockSheet(),
                //   onReportTap: () => _showReportSheet(),
                //   disappearingLabel: _disappearingLabel(context),
                //   muteLabel: _muteLabel(context),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String disappearingLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (_disappearingSelection) {
      case 0:
        return l10n.socialDisappear24Hours;
      case 1:
        return l10n.socialDisappear7Days;
      case 2:
        return l10n.socialDisappear90Days;
      case 3:
      default:
        return l10n.socialDisappearOff;
    }
  }

  String muteLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (_muteSelection) {
      case 0:
        return l10n.socialMute8Hours;
      case 1:
        return l10n.socialMute1Week;
      case 2:
        return l10n.socialMute4Weeks;
      case 3:
      default:
        return l10n.socialMuteRowLabelNo;
    }
  }

  void showDisappearingSheet() {
    final l10n = AppLocalizations.of(context)!;
    showSelectionSheet(
      title: l10n.socialDisappearTitle,
      description: l10n.socialDisappearDescription,
      options: [
        l10n.socialDisappear24Hours,
        l10n.socialDisappear7Days,
        l10n.socialDisappear90Days,
        l10n.socialDisappearOff,
      ],
      selectedIndex: _disappearingSelection,
      onSelected: (index) {
        setState(() => _disappearingSelection = index);
      },
    );
  }

  void showMuteSheet() {
    final l10n = AppLocalizations.of(context)!;
    showSelectionSheet(
      title: l10n.socialMuteTitle,
      description: l10n.socialMuteDescription,
      options: [
        l10n.socialMute8Hours,
        l10n.socialMute1Week,
        l10n.socialMute4Weeks,
        l10n.socialMuteAlways,
      ],
      selectedIndex: _muteSelection,
      onSelected: (index) {
        setState(() => _muteSelection = index);
      },
    );
  }

  void showBlockSheet() {
    final l10n = AppLocalizations.of(context)!;
    showConfirmationSheet(
      title: l10n.socialBlockTitle(_profile.fullName),
      descriptionLines: [
        l10n.socialBlockDescriptionOne,
        l10n.socialBlockDescriptionTwo,
      ],
      actionLabel: l10n.socialBlockConfirm,
    );
  }

  void showReportSheet() {
    final l10n = AppLocalizations.of(context)!;
    showConfirmationSheet(
      title: l10n.socialReportTitle(_profile.fullName),
      descriptionLines: [
        l10n.socialReportDescriptionOne,
        l10n.socialReportDescriptionTwo,
      ],
      actionLabel: l10n.socialReportConfirm,
    );
  }

  void showSelectionSheet({
    required String title,
    required String description,
    required List<String> options,
    required int selectedIndex,
    required ValueChanged<int> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _BottomSheetContainer(
          title: title,
          description: description,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int index = 0; index < options.length; index++) ...[
                if (index > 0)
                  Divider(
                    color: Colors.white.withValues(alpha: 0.08),
                    height: 1.h,
                    thickness: 1.h,
                  ),
                InkWell(
                  onTap: () {
                    onSelected(index);
                    Navigator.of(context).pop();
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 14.h,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          options[index],
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        if (index == selectedIndex)
                          Icon(
                            Icons.check,
                            color: AppColors.dashboardOrange,
                            size: 18.w,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void showConfirmationSheet({
    required String title,
    required List<String> descriptionLines,
    required String actionLabel,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _BottomSheetContainer(
          title: title,
          description: null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...descriptionLines.map(
                  (line) => Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Text(
                      line,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 13.sp,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      actionLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({this.initials, this.avatarPath});

  final String? initials;
  final String? avatarPath;

  @override
  Widget build(BuildContext context) {
    final hasImage = avatarPath != null && avatarPath!.isNotEmpty;
    DecorationImage? decorationImage;
    if (hasImage) {
      if (avatarPath!.startsWith('assets/')) {
        decorationImage = DecorationImage(
          image: AssetImage(avatarPath!),
          fit: BoxFit.cover,
        );
      } else if (avatarPath!.startsWith('http')) {
        decorationImage = DecorationImage(
          image: NetworkImage(avatarPath!),
          fit: BoxFit.cover,
        );
      } else {
        try {
          final file = File(avatarPath!);
          if (file.existsSync()) {
            decorationImage = DecorationImage(
              image: FileImage(file),
              fit: BoxFit.cover,
            );
          }
        } catch (_) {}
      }
    }
    return Container(
      width: 88.w,
      height: 88.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.brandRed.withValues(alpha: 0.65),
            AppColors.brandRed,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandRed.withValues(alpha: 0.35),
            blurRadius: 14.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Container(
        width: 78.w,
        height: 78.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          image: decorationImage,
        ),
        alignment: Alignment.center,
        child: decorationImage != null
            ? null
            : Text(
                (initials ?? 'AR').toUpperCase(),
                style: AppTypography.h4.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandRed,
                ),
              ),
      ),
    );
  }
}

class _ProfileDetailItem extends StatelessWidget {
  const _ProfileDetailItem({
    required this.label,
    required this.value,
    this.isMultiline = false,
  });

  final String label;
  final String value;
  final bool isMultiline;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              height: isMultiline ? 1.5 : 1.3,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class ChatControlsSection extends StatelessWidget {
  const ChatControlsSection({
    super.key,
    required this.onDisappearingTap,
    required this.onMuteTap,
    required this.onBlockTap,
    required this.onReportTap,
    required this.disappearingLabel,
    required this.muteLabel,
  });

  final VoidCallback onDisappearingTap;
  final VoidCallback onMuteTap;
  final VoidCallback onBlockTap;
  final VoidCallback onReportTap;
  final String disappearingLabel;
  final String muteLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SettingsCard(
          children: [
            _SettingsRow(
              title: l10n.socialContactDisappearing,
              value: disappearingLabel,
              onTap: onDisappearingTap,
            ),
            const _SettingsDivider(),
            _SettingsRow(
              title: l10n.socialContactMute,
              value: muteLabel,
              onTap: onMuteTap,
            ),
          ],
        ),
        SizedBox(height: 16.h),
        _SettingsCard(
          children: [
            _ActionRow(
              title: l10n.socialContactBlockAction,
              onTap: onBlockTap,
              icon: Icons.block,
            ),
            const _SettingsDivider(),
            _ActionRow(
              title: l10n.socialContactReportAction,
              onTap: onReportTap,
              icon: Icons.report_problem_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.sp,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(width: 8.w),
            Icon(Icons.arrow_forward_ios, size: 14.w, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.title, required this.onTap, this.icon});

  final String title;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: AppColors.brandRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              icon ?? Icons.report_problem_outlined,
              size: 20.w,
              color: AppColors.brandRed,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: Colors.white.withValues(alpha: 0.12),
      height: 1.h,
      thickness: 1.h,
    );
  }
}

class _BottomSheetContainer extends StatelessWidget {
  const _BottomSheetContainer({
    required this.title,
    required this.child,
    this.description,
  });

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        0,
        16.w,
        16.h + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: 20.h, bottom: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        title,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 30.w,
                          height: 30.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF38383A),
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16.w,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (description != null) ...[
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    description!,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
