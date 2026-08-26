import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/models/linked_account_model.dart';
import 'package:mr_amani_customer_app/features/wallet/widgets/bank_account_shimmer.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class BankAccountsPage extends StatefulWidget {
  const BankAccountsPage({super.key});

  @override
  State<BankAccountsPage> createState() => _BankAccountsPageState();
}

class _BankAccountsPageState extends State<BankAccountsPage> {
  static const String _method = 'bank_transfer';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<WalletController>().loadLinkedAccounts(method: _method);
    });
  }

  Future<void> _refresh() async {
    await context.read<WalletController>().loadLinkedAccounts(method: _method);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),

                Expanded(
                  child: RefreshIndicator(
                    color: const Color(0xffFF1D73),
                    backgroundColor: const Color(0xff151515),
                    onRefresh: _refresh,
                    child: _buildBody(context, controller),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 68.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 20.w),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  context.pop();
                },
                child: SizedBox(
                  width: 36.w,
                  height: 36.w,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Bank accounts',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BODY
  // =========================================================

  bool _hasDefaultAccount(WalletController controller) {
    return controller.linkedAccounts.any((account) => account.isDefault);
  }

  Widget _buildBody(BuildContext context, WalletController controller) {
    if (controller.isLinkedAccountsLoading &&
        controller.linkedAccounts.isEmpty) {
      return const _BankAccountsShimmer();
    }

    if (controller.linkedAccountsError != null &&
        controller.linkedAccounts.isEmpty) {
      return _buildErrorState(context, controller);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 30.h),
      children: [
        _buildTopIllustration(),

        SizedBox(height: 18.h),

        _buildAddButton(context),

        SizedBox(height: 32.h),

        if (controller.linkedAccounts.isNotEmpty)
          Text(
            '${controller.linkedAccounts.length} '
            '${controller.linkedAccounts.length == 1 ? 'account' : 'accounts'} added',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white70,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

        if (controller.linkedAccounts.isNotEmpty) SizedBox(height: 12.h),

        if (controller.linkedAccounts.isEmpty)
          _buildEmptyState()
        else
          ...controller.linkedAccounts.map(
            (account) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: _buildAccountCard(context, controller, account),
            ),
          ),

        if (controller.isLinkedAccountsLoading)
          const BankAccountsPaginationShimmer(),
      ],
    );
  }

  // =========================================================
  // TOP BANK ILLUSTRATION
  // =========================================================
  Widget _buildTopIllustration() {
    return SizedBox(
      height: 145.h,
      child: Center(
        child: Image.asset(
          'assets/images/add_bank.png',
          width: 250.w,
          height: 120.w,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // =========================================================
  // ADD BUTTON
  // =========================================================

  Widget _buildAddButton(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: _onAddAccount,
        child: Container(
          height: 42.h,
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          decoration: BoxDecoration(
            color: const Color(0xffFF1D73),
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: Colors.white, size: 20.w),

              SizedBox(width: 7.w),

              Text(
                'Add new account',
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // ACCOUNT CARD
  // =========================================================

  Widget _buildAccountCard(
    BuildContext context,
    WalletController controller,
    LinkedAccountModel account,
  ) {
    final bool hasDefault = _hasDefaultAccount(controller);

    final bool selected =
        account.isDefault ||
        (!hasDefault && controller.selectedLinkedAccount?.id == account.id);

    return GestureDetector(
      onTap: selected ? null : () => _setDefaultAccount(controller, account),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: selected
              ? const LinearGradient(
                  colors: [
                    Color(0xff00AEEF),
                    Color(0xffB000FF),
                    Color(0xffff1d73),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          border: selected
              ? null
              : Border.all(color: const Color(0xff2B2B2B), width: 1),
        ),
        padding: selected ? EdgeInsets.all(1.w) : EdgeInsets.zero,
        child: Container(
          constraints: BoxConstraints(minHeight: 80.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: const Color(0xff101010),
            borderRadius: BorderRadius.circular(selected ? 15.r : 16.r),
          ),
          child: Row(
            children: [
              _buildBankIcon(),

              SizedBox(width: 12.w),

              Expanded(child: _buildAccountInfo(account)),

              SizedBox(width: 8.w),

              _buildRadio(
                selected: selected,
                loading:
                    controller.isSetDefaultLinkedAccountLoading &&
                    controller.selectedLinkedAccount?.id == account.id,
              ),

              SizedBox(width: 10.w),

              _buildMoreButton(context, account),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BANK ICON
  // =========================================================

  Widget _buildBankIcon() {
    return Container(
      width: 54.w,
      height: 54.w,
      decoration: BoxDecoration(
        color: const Color(0xff262626),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(
        Icons.account_balance_outlined,
        color: Colors.white,
        size: 27.w,
      ),
    );
  }

  // =========================================================
  // ACCOUNT INFORMATION
  // =========================================================

  Widget _buildAccountInfo(LinkedAccountModel account) {
    final String name = account.accountHolderName.isNotEmpty
        ? account.accountHolderName
        : 'Bank account';

    final String masked = account.maskedNumber?.isNotEmpty == true
        ? account.maskedNumber!
        : 'Bank transfer';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 5.h),

        Text(
          masked,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white60,
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // RADIO
  // =========================================================

  Widget _buildRadio({required bool selected, required bool loading}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: selected
            ? const LinearGradient(
                colors: [Color(0xffB000FF), Color(0xffFF1D73)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        border: selected ? null : Border.all(color: Colors.white38, width: 1.5),
      ),
      child: loading
          ? Padding(
              padding: EdgeInsets.all(4.w),
              child: const CircularProgressIndicator(
                strokeWidth: 1.5,
                color: Color(0xffFF1D73),
              ),
            )
          : selected
          ? Center(
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            )
          : null,
    );
  }

  // =========================================================
  // THREE DOT
  // =========================================================

  Widget _buildMoreButton(BuildContext context, LinkedAccountModel account) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _showAccountOptions(account);
      },
      child: SizedBox(
        width: 24.w,
        height: 40.h,
        child: Icon(Icons.more_vert, color: Colors.white, size: 23.w),
      ),
    );
  }

  // =========================================================
  // ADD ACCOUNT
  // =========================================================

  Future<void> _onAddAccount() async {
    final result = await context.push(AppRoutes.addBankAccount);

    if (result == true && mounted) {
      await context.read<WalletController>().loadLinkedAccounts(
        method: _method,
      );
    }
  }

  // =========================================================
  // ACCOUNT OPTIONS
  // =========================================================

  void _showAccountOptions(dynamic account) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
            border: Border.all(color: const Color(0xff202020)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(15.w, 14.h, 15.w, 18.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Options',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(sheetContext);
                        },
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 22.w,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 14.h),

                  Container(height: 1, color: const Color(0xff202020)),

                  SizedBox(height: 18.h),

                  // EDIT
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(sheetContext);

                      await _editAccount(account);
                    },
                    child: Container(
                      height: 52.h,
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xff111111),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                            size: 21.w,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Edit bank account details',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 10.h),

                  // DELETE
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(sheetContext);

                      await _deleteAccount(account);
                    },
                    child: Container(
                      height: 52.h,
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xff111111),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: const Color(0xffFF453A),
                            size: 21.w,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Delete bank account',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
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
    );
  }

  Future<void> _editAccount(dynamic account) async {
    final result = await context.push(AppRoutes.addBankAccount, extra: account);

    if (result == true && mounted) {
      await context.read<WalletController>().loadLinkedAccounts(
        method: 'bank_transfer',
      );
    }
  }

  Future<void> _deleteAccount(dynamic account) async {
    final confirmed = await _showDeleteConfirmation();

    if (confirmed != true || !mounted) {
      return;
    }

    final controller = context.read<WalletController>();

    final accountId = int.parse(account.id.toString());

    final success = await controller.deleteLinkedAccount(
      id: accountId,
      method: 'bank_transfer',
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bank account deleted successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete bank account.'),
          backgroundColor: Color(0xffD32F2F),
        ),
      );
    }
  }

  Future<bool?> _showDeleteConfirmation() {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 30.w),
          child: Container(
            padding: EdgeInsets.fromLTRB(16.w, 25.h, 16.w, 18.h),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xff202020)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.delete_outline,
                  color: const Color(0xffFF453A),
                  size: 48.w,
                ),

                SizedBox(height: 12.h),

                Text(
                  'Delete bank account?',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 22.h),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 47.h,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop(false);
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xff111111),
                            side: const BorderSide(color: Color(0xff292929)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10.w),

                    Expanded(
                      child: SizedBox(
                        height: 47.h,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop(true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffFF453A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'Delete',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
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
      },
    );
  }
  // =========================================================
  // SET DEFAULT
  // =========================================================

  Future<void> _setDefaultAccount(
    WalletController controller,
    LinkedAccountModel account,
  ) async {
    controller.selectLinkedAccount(account);

    final success = await controller.setDefaultLinkedAccount(
      id: account.id,
      method: _method,
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.linkedAccountsError ?? 'Unable to set default account',
          ),
          backgroundColor: const Color(0xffD32F2F),
        ),
      );
    }
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return Padding(
      padding: EdgeInsets.only(top: 70.h),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_outlined,
            color: Colors.white24,
            size: 55.w,
          ),

          SizedBox(height: 18.h),

          Text(
            'No bank accounts added',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white70,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 8.h),

          Text(
            'Add a bank account to continue.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white38,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState(BuildContext context, WalletController controller) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 220.h),

        Icon(Icons.error_outline, color: Colors.white38, size: 46.w),

        SizedBox(height: 14.h),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w),
          child: Text(
            controller.linkedAccountsError ?? 'Unable to load bank accounts.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white60,
              fontSize: 14.sp,
            ),
          ),
        ),

        SizedBox(height: 18.h),

        Center(
          child: GestureDetector(
            onTap: _refresh,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 11.h),
              decoration: BoxDecoration(
                color: const Color(0xffFF1D73),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Retry',
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BankAccountsShimmer extends StatefulWidget {
  const _BankAccountsShimmer();

  @override
  State<_BankAccountsShimmer> createState() => _BankAccountsShimmerState();
}

class _BankAccountsShimmerState extends State<_BankAccountsShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 30.h),
      children: [
        // Top illustration placeholder
        AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final value = (_controller.value * 3) - 1;

            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment(value - 1, 0),
                  end: Alignment(value, 0),
                  colors: const [
                    Color(0xff202020),
                    Color(0xff414141),
                    Color(0xff202020),
                  ],
                ).createShader(bounds);
              },
              child: Column(
                children: [
                  Container(
                    height: 145.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xff181818),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // Add account button placeholder
                  Container(
                    width: 175.w,
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: const Color(0xff292929),
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // Account cards
                  ...List.generate(
                    4,
                    (index) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _buildAccountShimmerCard(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAccountShimmerCard() {
    return Container(
      width: double.infinity,
      height: 102.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xff181818),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xff2B2B2B), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 54.w,
            height: 54.w,
            decoration: BoxDecoration(
              color: const Color(0xff292929),
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: const Color(0xff292929),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),

                SizedBox(height: 9.h),

                Container(
                  width: 145.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: const Color(0xff292929),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 10.w),

          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff292929),
              border: Border.all(color: const Color(0xff555555), width: 1.5),
            ),
          ),

          SizedBox(width: 10.w),

          Container(
            width: 8.w,
            height: 24.h,
            decoration: BoxDecoration(
              color: const Color(0xff292929),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ],
      ),
    );
  }
}
