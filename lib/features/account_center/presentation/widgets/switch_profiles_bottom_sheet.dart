import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/widgets/loaders/themed_loader.dart';
import '../../../../core/widgets/user_initials_avatar.dart';
import '../../data/models/account_center_account_model.dart';
import '../providers/account_center_provider.dart';

/// The Account Center's own "Switch profiles" sheet — quick-switch between
/// linked personal accounts, with a footer link into the full Account
/// Center page. Deliberately separate from the existing business/professional
/// page switcher on the profile screen.
class SwitchProfilesBottomSheet extends StatelessWidget {
  const SwitchProfilesBottomSheet({super.key, required this.onSwitch});

  final ValueChanged<AccountCenterAccountModel> onSwitch;

  @override
  Widget build(BuildContext context) {
    return Consumer<AccountCenterProvider>(
      builder: (context, provider, _) {
        final accounts = provider.data.personalAccounts;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.65,
          ),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(top: Radius.circular(34.r)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 14.h),
              Container(
                width: 78.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF242424),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 24.h, 16.w, 22.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Switch profiles',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: Colors.white, size: 26.w),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.13),
              ),
              if (provider.isLoading && accounts.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child: const ThemedLoader(),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(24.w, 22.h, 24.w, 18.h),
                    itemCount: accounts.length,
                    separatorBuilder: (_, __) => SizedBox(height: 14.h),
                    itemBuilder: (context, index) {
                      final account = accounts[index];
                      return _SwitchProfileRow(
                        account: account,
                        onTap: () {
                          Navigator.of(context).pop();
                          if (!account.isCurrent) onSwitch(account);
                        },
                      );
                    },
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 28.h),
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.accountCenter);
                  },
                  child: Container(
                    height: 60.h,
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF5A0828), Color(0xFF150008)],
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: const Color(0xFFFF2D7A).withValues(alpha: 0.32),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person, color: Colors.white, size: 24.w),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'Account center',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 25.w,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SwitchProfileRow extends StatelessWidget {
  const _SwitchProfileRow({required this.account, required this.onTap});

  final AccountCenterAccountModel account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final handle =
        '@${account.displayName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '')}';
    final nameParts = account.displayName.trim().split(RegExp(r'\s+'));
    final firstName = nameParts.isNotEmpty ? nameParts.first : null;
    final lastName = nameParts.length > 1
        ? nameParts.sublist(1).join(' ')
        : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Row(
          children: [
            UserInitialsAvatar(
              firstName: firstName,
              lastName: lastName,
              size: 48.w,
              imageUrl: account.userImage,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.displayName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    handle,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13.sp,
                    ),
                  ),
                ],
              ),
            ),
            if (account.isCurrent)
              Container(
                width: 24.w,
                height: 24.w,
                decoration: const BoxDecoration(
                  color: Color(0xFF3BB54A),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: Colors.white, size: 15.sp),
              ),
          ],
        ),
      ),
    );
  }
}
