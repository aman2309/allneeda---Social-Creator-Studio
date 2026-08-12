import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/models/linked_account_model.dart';
import 'package:provider/provider.dart';

class BankCardsPage extends StatefulWidget {
  const BankCardsPage({
    super.key,
  });

  @override
  State<BankCardsPage> createState() => _BankCardsPageState();
}

class _BankCardsPageState extends State<BankCardsPage> {
  // =========================================================
  // BANK CARD METHOD
  // =========================================================

  static const String _method = 'bank_card';

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<WalletController>().loadLinkedAccounts(
        method: _method,
      );
    });
  }

  // =========================================================
  // REFRESH
  // =========================================================

  Future<void> _refresh() async {
    await context.read<WalletController>().loadLinkedAccounts(
      method: _method,
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (
          context,
          controller,
          child,
          ) {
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
                    child: _buildBody(
                      context,
                      controller,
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

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(
      BuildContext context,
      ) {
    return SizedBox(
      height: 68.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                left: 20.w,
              ),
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
            'Bank cards',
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

  Widget _buildBody(
      BuildContext context,
      WalletController controller,
      ) {
    // =======================================================
    // INITIAL LOADING
    // =======================================================

    if (controller.isLinkedAccountsLoading &&
        controller.linkedAccounts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 260.h,
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xffFF1D73),
                strokeWidth: 2,
              ),
            ),
          ),
        ],
      );
    }

    // =======================================================
    // ERROR
    // =======================================================

    if (controller.linkedAccountsError != null &&
        controller.linkedAccounts.isEmpty) {
      return _buildErrorState(
        context,
        controller,
      );
    }

    // =======================================================
    // CONTENT
    // =======================================================

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20.w,
        8.h,
        20.w,
        30.h,
      ),
      children: [
        // =====================================================
        // TOP ILLUSTRATION
        // =====================================================

        _buildTopIllustration(),

        SizedBox(height: 18.h),

        // =====================================================
        // ADD CARD BUTTON
        // =====================================================

        _buildAddButton(
          context,
        ),

        SizedBox(height: 32.h),

        // =====================================================
        // CARD COUNT
        // =====================================================

        if (controller.linkedAccounts.isNotEmpty)
          Text(
            '${controller.linkedAccounts.length} '
                '${controller.linkedAccounts.length == 1 ? 'card' : 'cards'} added',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white70,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

        if (controller.linkedAccounts.isNotEmpty)
          SizedBox(height: 12.h),

        // =====================================================
        // EMPTY STATE
        // =====================================================

        if (controller.linkedAccounts.isEmpty)
          _buildEmptyState()
        else
          ...controller.linkedAccounts.map(
                (card) => Padding(
              padding: EdgeInsets.only(
                bottom: 10.h,
              ),
              child: _buildCard(
                context,
                controller,
                card,
              ),
            ),
          ),

        // =====================================================
        // BOTTOM LOADING
        // =====================================================

        if (controller.isLinkedAccountsLoading)
          Padding(
            padding: EdgeInsets.only(
              top: 12.h,
            ),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Color(0xffFF1D73),
                  strokeWidth: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // =========================================================
  // TOP CARD ILLUSTRATION
  // =========================================================

  Widget _buildTopIllustration() {
    return SizedBox(
      height: 145.h,
      child: Center(
        child: Image.asset(
          'assets/images/add_card.png',
          width: 250.w,
          height: 120.w,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // =========================================================
  // ADD CARD BUTTON
  // =========================================================

  Widget _buildAddButton(
      BuildContext context,
      ) {
    return Center(
      child: GestureDetector(
        onTap: _onAddCard,
        child: Container(
          height: 42.h,
          padding: EdgeInsets.symmetric(
            horizontal: 18.w,
          ),
          decoration: BoxDecoration(
            color: const Color(0xffFF1D73),
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add,
                color: Colors.white,
                size: 20.w,
              ),

              SizedBox(width: 7.w),

              Text(
                'Add new card',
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
  // CARD
  // =========================================================

  Widget _buildCard(
      BuildContext context,
      WalletController controller,
      LinkedAccountModel card,
      ) {
    final bool selected = card.isDefault;

    return GestureDetector(
      onTap: selected
          ? null
          : () => _setDefaultCard(
        controller,
        card,
      ),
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
              : Border.all(
            color: const Color(0xff2B2B2B),
            width: 1,
          ),
        ),
        padding: selected
            ? EdgeInsets.all(1.w)
            : EdgeInsets.zero,
        child: Container(
          constraints: BoxConstraints(
            minHeight: 80.h,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff101010),
            borderRadius: BorderRadius.circular(
              selected ? 15.r : 16.r,
            ),
          ),
          child: Row(
            children: [
              // =================================================
              // CARD ICON
              // =================================================

              _buildCardIcon(),

              SizedBox(width: 12.w),

              // =================================================
              // CARD INFORMATION
              // =================================================

              Expanded(
                child: _buildCardInfo(
                  card,
                ),
              ),

              SizedBox(width: 8.w),

              // =================================================
              // RADIO
              // =================================================

              _buildRadio(
                selected: selected,
                loading:
                controller.isSetDefaultLinkedAccountLoading &&
                    controller.selectedLinkedAccount?.id ==
                        card.id,
              ),

              SizedBox(width: 10.w),

              // =================================================
              // THREE DOT
              // =================================================

              _buildMoreButton(
                context,
                card,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // CARD ICON
  // =========================================================

  Widget _buildCardIcon() {
    return Container(
      width: 54.w,
      height: 54.w,
      decoration: BoxDecoration(
        color: const Color(0xff262626),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(
        Icons.credit_card_outlined,
        color: Colors.white,
        size: 27.w,
      ),
    );
  }

  // =========================================================
  // CARD INFORMATION
  // =========================================================

  Widget _buildCardInfo(
      LinkedAccountModel card,
      ) {
    final String name =
    card.accountHolderName.isNotEmpty
        ? card.accountHolderName
        : 'Bank card';

    final String masked =
    card.maskedNumber?.isNotEmpty == true
        ? card.maskedNumber!
        : '**** **** ****';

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

  Widget _buildRadio({
    required bool selected,
    required bool loading,
  }) {
    return AnimatedContainer(
      duration: const Duration(
        milliseconds: 180,
      ),
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: selected
            ? const LinearGradient(
          colors: [
            Color(0xffB000FF),
            Color(0xffFF1D73),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : null,
        border: selected
            ? null
            : Border.all(
          color: Colors.white38,
          width: 1.5,
        ),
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
          width: 10.w,
          height: 10.w,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xff101010),
          ),
        ),
      )
          : null,
    );
  }

  // =========================================================
  // THREE DOT
  // =========================================================

  Widget _buildMoreButton(
      BuildContext context,
      LinkedAccountModel card,
      ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _showCardOptions(
          card,
        );
      },
      child: SizedBox(
        width: 24.w,
        height: 40.h,
        child: Icon(
          Icons.more_vert,
          color: Colors.white,
          size: 23.w,
        ),
      ),
    );
  }

  // =========================================================
  // ADD CARD
  // =========================================================

  Future<void> _onAddCard() async {
    final result = await context.push(
      AppRoutes.addBankCard,
    );

    if (!mounted) return;

    if (result == true) {
      await context
          .read<WalletController>()
          .loadLinkedAccounts(
        method: 'bank_card',
      );
    }
  }
  // =========================================================
  // SET DEFAULT CARD
  // =========================================================

  Future<void> _setDefaultCard(
      WalletController controller,
      LinkedAccountModel card,
      ) async {
    if (controller.isSetDefaultLinkedAccountLoading) {
      return;
    }

    controller.selectLinkedAccount(
      card,
    );

    final bool success =
    await controller.setDefaultLinkedAccount(
      id: card.id,
      method: _method,
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to set default card.',
          ),
          backgroundColor: Color(0xffD32F2F),
        ),
      );
    }
  }

  // =========================================================
  // CARD OPTIONS
  // =========================================================

  void _showCardOptions(
      LinkedAccountModel card,
      ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30.r),
            ),
          ),
          padding: EdgeInsets.only(
            top: 14.h,
            left: 16.w,
            right: 16.w,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // =================================================
              // HANDLE
              // =================================================

              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius:
                  BorderRadius.circular(10.r),
                ),
              ),

              SizedBox(height: 22.h),

              // =================================================
              // HEADER
              // =================================================

              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Options',
                      style:
                      AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                    },
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 18.h),

              Divider(
                color: Colors.white12,
                height: 1,
              ),

              SizedBox(height: 16.h),

              // =================================================
              // EDIT
              // =================================================

              GestureDetector(

                onTap: () async {
                  Navigator.of(sheetContext).pop();

                  final result = await context.push(
                    AppRoutes.addBankCard,
                    extra: card,
                  );

                  if (!mounted) return;

                  if (result == true) {
                    await context
                        .read<WalletController>()
                        .loadLinkedAccounts(
                      method: 'bank_card',
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 56.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xff151515),
                    borderRadius:
                    BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 24.w,
                      ),

                      SizedBox(width: 14.w),

                      Text(
                        'Edit bank card details',
                        style:
                        AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              // =================================================
              // DELETE
              // =================================================

              GestureDetector(
                onTap: () {
                  Navigator.of(sheetContext).pop();

                  _showDeleteConfirmation(
                    card,
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 56.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xff151515),
                    borderRadius:
                    BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: const Color(0xffFF3B30),
                        size: 24.w,
                      ),

                      SizedBox(width: 14.w),

                      Text(
                        'Delete bank card',
                        style:
                        AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // DELETE CONFIRMATION
  // =========================================================

  void _showDeleteConfirmation(
      LinkedAccountModel card,
      ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(
            horizontal: 18.w,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              18.w,
              24.h,
              18.w,
              18.h,
            ),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius:
              BorderRadius.circular(20.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.delete_outline,
                  color: const Color(0xffFF3B30),
                  size: 48.w,
                ),

                SizedBox(height: 14.h),

                Text(
                  'Delete bank card?',
                  textAlign: TextAlign.center,
                  style:
                  AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 22.h),

                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(
                            dialogContext,
                          ).pop();
                        },
                        child: Container(
                          height: 46.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                            const Color(0xff151515),
                            borderRadius:
                            BorderRadius.circular(
                              12.r,
                            ),
                            border: Border.all(
                              color: Colors.white12,
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style:
                            AppTypography.bodyMedium
                                .copyWith(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10.w),

                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          Navigator.of(
                            dialogContext,
                          ).pop();

                          await _deleteCard(
                            card,
                          );
                        },
                        child: Container(
                          height: 46.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                            const Color(0xffFF3B30),
                            borderRadius:
                            BorderRadius.circular(
                              12.r,
                            ),
                          ),
                          child: Text(
                            'Delete',
                            style:
                            AppTypography.bodyMedium
                                .copyWith(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight:
                              FontWeight.w700,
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
  // DELETE CARD
  // =========================================================

  Future<void> _deleteCard(
      LinkedAccountModel card,
      ) async {
    final controller =
    context.read<WalletController>();

    final bool success =
    await controller.deleteLinkedAccount(
      id: card.id,
      method: _method,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Bank card deleted successfully.'
              : 'Unable to delete bank card.',
        ),
        backgroundColor: success
            ? const Color(0xff171717)
            : const Color(0xffD32F2F),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return Padding(
      padding: EdgeInsets.only(
        top: 18.h,
      ),
      child: Center(
        child: Text(
          'No bank cards added',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white54,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState(
      BuildContext context,
      WalletController controller,
      ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 260.h,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 30.w,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Unable to load bank cards.',
                    textAlign: TextAlign.center,
                    style:
                    AppTypography.bodyMedium.copyWith(
                      color: Colors.white54,
                      fontSize: 15.sp,
                    ),
                  ),

                  SizedBox(height: 18.h),

                  GestureDetector(
                    onTap: () {
                      controller.loadLinkedAccounts(
                        method: _method,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        color:
                        const Color(0xffFF1D73),
                        borderRadius:
                        BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Retry',
                        style:
                        AppTypography.bodyMedium
                            .copyWith(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}