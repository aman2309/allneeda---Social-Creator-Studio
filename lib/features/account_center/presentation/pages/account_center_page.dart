import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/services/logout_service.dart';
import '../../../../core/utils/app_session.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/loaders/themed_loader.dart';
import '../../../../core/widgets/user_initials_avatar.dart';
import '../../data/models/account_center_account_model.dart';
import '../providers/account_center_provider.dart';
import '../widgets/add_another_account_bottom_sheet.dart';
import '../widgets/switch_profiles_bottom_sheet.dart';

/// Meta-style "Account center" hub: view and switch between the personal,
/// creator, and partner accounts linked to this device, manage business
/// pages, and add another account.
class AccountCenterPage extends StatelessWidget {
  const AccountCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: di.sl<AccountCenterProvider>(),
      child: const _AccountCenterView(),
    );
  }
}

class _AccountCenterView extends StatefulWidget {
  const _AccountCenterView();

  @override
  State<_AccountCenterView> createState() => _AccountCenterViewState();
}

class _AccountCenterViewState extends State<_AccountCenterView> {
  bool _isSwitching = false;

  @override
  void initState() {
    super.initState();
    // Defer past the current build/mount: this provider is shared via
    // ChangeNotifierProvider.value, and calling notifyListeners()
    // synchronously here (before any `await` in loadAccountCenter) would
    // reenter that ancestor's element while it's still mid-mount.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AccountCenterProvider>().loadAccountCenter();
    });
  }

  Future<void> _switchTo(AccountCenterAccountModel account) async {
    if (account.isCurrent || _isSwitching) return;
    setState(() => _isSwitching = true);

    final provider = context.read<AccountCenterProvider>();
    final success = await provider.switchAccount(account.userId);

    if (!mounted) return;
    setState(() => _isSwitching = false);

    if (success) {
      AppSession.onLoginSuccess(context);
      context.go(AppRoutes.socialNavigation);
    } else {
      AppSnackbar.showError(
        provider.errorMessage ?? 'Failed to switch account',
        context: context,
      );
    }
  }

  void _openSwitchProfiles() {
    final provider = context.read<AccountCenterProvider>();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: SwitchProfilesBottomSheet(onSwitch: _switchTo),
      ),
    );
  }

  void _openAddAnotherAccount() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => const AddAnotherAccountBottomSheet(),
    );
  }

  void _showComingSoon(String feature) {
    AppSnackbar.showInfo('$feature is coming soon', context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        backgroundColor: const Color(0xFF050505),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Account center',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Switch profiles',
            icon: const Icon(Icons.sync_alt, color: Colors.white),
            onPressed: _openSwitchProfiles,
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<AccountCenterProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.data.personalAccounts.isEmpty) {
              return const Center(child: ThemedLoader());
            }

            if (provider.errorMessage != null &&
                provider.data.personalAccounts.isEmpty) {
              return _ErrorState(
                message: provider.errorMessage!,
                onRetry: () => provider.loadAccountCenter(),
              );
            }

            final data = provider.data;

            return RefreshIndicator(
              onRefresh: provider.loadAccountCenter,
              color: const Color(0xFFFF2D78),
              backgroundColor: Colors.black,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 32.h),
                children: [
                  if (data.personalAccounts.isNotEmpty)
                    _AccountSection(
                      title: 'Personal accounts',
                      accounts: data.personalAccounts,
                      onTap: _switchTo,
                      disabled: _isSwitching,
                    ),
                  if (data.creatorAccounts.isNotEmpty)
                    _AccountSection(
                      title: 'Creator accounts',
                      accounts: data.creatorAccounts,
                      onTap: (_) =>
                          _showComingSoon('Switching creator accounts'),
                      disabled: false,
                    ),
                  if (data.partnerAccounts.isNotEmpty)
                    _AccountSection(
                      title: 'Partner accounts',
                      accounts: data.partnerAccounts,
                      onTap: (_) =>
                          _showComingSoon('Switching partner accounts'),
                      disabled: false,
                    ),
                  _BusinessPagesSection(
                    hasPages: data.businessPages.isNotEmpty,
                    onCreateTap: () =>
                        _showComingSoon('Creating a business page'),
                  ),
                  SizedBox(height: 12.h),
                  _ActionRow(
                    icon: Icons.add,
                    label: 'Add another account',
                    onTap: _openAddAnotherAccount,
                  ),
                  SizedBox(height: 24.h),
                  _LogoutRow(onTap: () => _confirmLogout(context)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({
    required this.title,
    required this.accounts,
    required this.onTap,
    required this.disabled,
  });

  final String title;
  final List<AccountCenterAccountModel> accounts;
  final ValueChanged<AccountCenterAccountModel> onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            for (final account in accounts)
              _AccountRow(
                account: account,
                onTap: disabled ? null : () => onTap(account),
              ),
          ],
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, this.onTap});

  final AccountCenterAccountModel account;
  final VoidCallback? onTap;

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
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            UserInitialsAvatar(
              firstName: firstName,
              lastName: lastName,
              size: 44.w,
              imageUrl: account.userImage,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          account.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (account.partnerType != null) ...[
                        SizedBox(width: 8.w),
                        _Badge(text: account.partnerType!),
                      ],
                    ],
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
                width: 22.w,
                height: 22.w,
                decoration: const BoxDecoration(
                  color: Color(0xFF3BB54A),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: Colors.white, size: 14.sp),
              )
            else
              Icon(
                Icons.chevron_right,
                color: Colors.white.withValues(alpha: 0.35),
              ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: Colors.white.withValues(alpha: 0.8),
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _BusinessPagesSection extends StatelessWidget {
  const _BusinessPagesSection({
    required this.hasPages,
    required this.onCreateTap,
  });

  final bool hasPages;
  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E0E),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Business pages',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 16.h),
          if (!hasPages) ...[
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.business_center_outlined,
                    color: Colors.white.withValues(alpha: 0.3),
                    size: 36.sp,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'No business page found',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Create a page to manage it from here',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
          ],
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: OutlinedButton.icon(
              onPressed: onCreateTap,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: const Color(0xFFCF2027).withValues(alpha: 0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white, size: 18),
              label: Text(
                'Create business page',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3AA8FF), Color(0xFF8A4DFF), Color(0xFFFF2D78)],
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20.sp),
            SizedBox(width: 12.w),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutRow extends StatelessWidget {
  const _LogoutRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            const Icon(Icons.logout, color: Color(0xFFCF2027)),
            SizedBox(width: 12.w),
            Text(
              'Logout Allneeda',
              style: GoogleFonts.poppins(
                color: const Color(0xFFCF2027),
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: const Color(0xFFCF2027).withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _confirmLogout(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (dialogContext) => _LogoutConfirmDialog(pageContext: context),
  );
}

class _LogoutConfirmDialog extends StatelessWidget {
  const _LogoutConfirmDialog({required this.pageContext});

  /// The Account Center page's own context, used for the actual logout
  /// navigation — the dialog's own [BuildContext] is only valid for popping
  /// itself off the root navigator.
  final BuildContext pageContext;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0B0B0B),
      insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.r),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFCF2027).withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(Icons.logout, color: Color(0xFFCF2027)),
            ),
            SizedBox(height: 20.h),
            Text(
              'Logout ?',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              'You need to be login again with credentials for accessing your account.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48.h,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A1A),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        LogoutService.logoutAndNavigate(pageContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE05B4E),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white.withValues(alpha: 0.4),
              size: 40.sp,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: onRetry,
              child: Text(
                'Retry',
                style: GoogleFonts.poppins(
                  color: const Color(0xFFFF2D78),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
