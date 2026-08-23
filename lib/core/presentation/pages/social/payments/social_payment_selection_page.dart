import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SocialPaymentSelectionPage extends StatefulWidget {
  const SocialPaymentSelectionPage({super.key, this.totalAmount = '₹ 78,998'});

  final String totalAmount;

  @override
  State<SocialPaymentSelectionPage> createState() =>
      _SocialPaymentSelectionPageState();
}

class _SocialPaymentSelectionPageState
    extends State<SocialPaymentSelectionPage> {
  String? _selectedPaymentMethod;
  String? _selectedCardId;

  final List<PaymentMethod> _paymentMethods = [
    PaymentMethod(
      id: 'cash',
      name: 'Cash',
      icon: Icons.money,
      type: PaymentMethodType.cash,
      iconPath: 'assets/icons/social/cash_icon.svg',
    ),
    PaymentMethod(
      id: 'apple_pay',
      name: 'Apple Pay',
      icon: Icons.apple,
      type: PaymentMethodType.digitalWallet,
      imagePath: 'assets/images/social/apple_pay_logo.webp',
    ),
    PaymentMethod(
      id: 'google_pay',
      name: 'Google Pay',
      icon: Icons.account_balance_wallet,
      type: PaymentMethodType.digitalWallet,
      imagePath: 'assets/images/social/google_pay_logo.webp',
    ),
    PaymentMethod(
      id: 'mastercard',
      name: 'Mastercard',
      icon: Icons.credit_card,
      type: PaymentMethodType.card,
      isSelected: true,
      iconPath: 'assets/icons/social/mastercard_logo.svg',
    ),
    PaymentMethod(
      id: 'visa',
      name: 'Visa',
      icon: Icons.credit_card,
      type: PaymentMethodType.card,
      iconPath: 'assets/icons/social/visa_logo.svg',
    ),
    PaymentMethod(
      id: 'paypal',
      name: 'PayPal',
      icon: Icons.payment,
      type: PaymentMethodType.digitalWallet,
      iconPath: 'assets/icons/social/paypal_logo.svg',
    ),
  ];

  final List<SavedCard> _savedCards = [
    SavedCard(
      id: '1',
      brand: 'Master Card',
      lastDigits: '436',
      isSelected: true,
    ),
    SavedCard(
      id: '2',
      brand: 'Master Card',
      lastDigits: '256',
      isSelected: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedPaymentMethod = 'mastercard';
    _selectedCardId = '1';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(onBack: () => context.pop()),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 29.h),
                    _PaymentMethodsList(
                      paymentMethods: _paymentMethods,
                      selectedId: _selectedPaymentMethod,
                      onSelect: (id) {
                        setState(() {
                          _selectedPaymentMethod = id;
                        });
                      },
                    ),
                    SizedBox(height: 23.h),
                    ..._savedCards.map(
                      (card) => _SavedCardWidget(
                        card: card,
                        isSelected: card.id == _selectedCardId,
                        onTap: () {
                          setState(() {
                            _selectedCardId = card.id;
                          });
                        },
                      ),
                    ),
                    SizedBox(height: 9.h),
                    _AddNewButton(
                      onTap: () {
                        context.push(AppRoutes.socialAddCard);
                      },
                    ),
                    SizedBox(height: 197.h),
                  ],
                ),
              ),
            ),
            _BottomSection(
              totalAmount: widget.totalAmount,
              onPayAndConfirm: () {
                context.push(AppRoutes.socialPaymentSuccess);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18.w,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Select Payment Mode',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodsList extends StatelessWidget {
  const _PaymentMethodsList({
    required this.paymentMethods,
    required this.selectedId,
    required this.onSelect,
  });

  final List<PaymentMethod> paymentMethods;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: paymentMethods.length,
        itemBuilder: (context, index) {
          final method = paymentMethods[index];
          final isSelected = method.id == selectedId;
          return _PaymentMethodCard(
            method: method,
            isSelected: isSelected,
            onTap: () => onSelect(method.id),
          );
        },
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 85.w,
        margin: EdgeInsets.only(right: 14.w),
        child: Column(
          children: [
            isSelected && method.id == 'mastercard'
                ? Container(
                    width: 85.w,
                    height: 72.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardOrange,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.all(1.w),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF353536),
                        borderRadius: BorderRadius.circular(7.r),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: method.iconPath != null
                                ? SvgPicture.asset(
                                    method.iconPath!,
                                    width: method.id == 'mastercard'
                                        ? 24.w
                                        : method.id == 'visa'
                                        ? 30.w
                                        : method.id == 'paypal'
                                        ? 40.w
                                        : 32.w,
                                    height: method.id == 'mastercard'
                                        ? 18.h
                                        : method.id == 'visa'
                                        ? 10.h
                                        : method.id == 'paypal'
                                        ? 34.h
                                        : 32.w,
                                    fit: BoxFit.contain,
                                    colorFilter:
                                        (method.id == 'paypal' ||
                                            method.id == 'cash' ||
                                            method.id == 'mastercard')
                                        ? null
                                        : const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                  )
                                : method.imagePath != null
                                ? Image.asset(
                                    method.imagePath!,
                                    width: method.id == 'apple_pay'
                                        ? 64.w
                                        : method.id == 'google_pay'
                                        ? 30.w
                                        : 24.w,
                                    height: method.id == 'apple_pay'
                                        ? 43.h
                                        : method.id == 'google_pay'
                                        ? 26.h
                                        : 18.h,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        method.icon,
                                        color: Colors.white,
                                        size: 32.w,
                                      );
                                    },
                                  )
                                : Icon(
                                    method.icon,
                                    color: Colors.white,
                                    size: 32.w,
                                  ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.dashboardPink,
                                    AppColors.dashboardOrange,
                                  ],
                                ),
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(7.r),
                                  bottomLeft: Radius.circular(7.r),
                                ),
                              ),
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    width: 85.w,
                    height: 72.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF353536),
                      borderRadius: BorderRadius.circular(8.r),
                      border: isSelected
                          ? Border.all(
                              color: AppColors.dashboardPink,
                              width: 1.w,
                            )
                          : null,
                    ),
                    child: Center(
                      child: method.iconPath != null
                          ? SvgPicture.asset(
                              method.iconPath!,
                              width: method.id == 'mastercard'
                                  ? 24.w
                                  : method.id == 'visa'
                                  ? 30.w
                                  : method.id == 'paypal'
                                  ? 40.w
                                  : 32.w,
                              height: method.id == 'mastercard'
                                  ? 18.h
                                  : method.id == 'visa'
                                  ? 10.h
                                  : method.id == 'paypal'
                                  ? 34.h
                                  : 32.w,
                              fit: BoxFit.contain,
                              colorFilter:
                                  (method.id == 'paypal' ||
                                      method.id == 'cash' ||
                                      method.id == 'mastercard')
                                  ? null
                                  : const ColorFilter.mode(
                                      Colors.white,
                                      BlendMode.srcIn,
                                    ),
                            )
                          : method.imagePath != null
                          ? Image.asset(
                              method.imagePath!,
                              width: method.id == 'apple_pay'
                                  ? 64.w
                                  : method.id == 'google_pay'
                                  ? 30.w
                                  : 24.w,
                              height: method.id == 'apple_pay'
                                  ? 43.h
                                  : method.id == 'google_pay'
                                  ? 26.h
                                  : 18.h,
                              fit: BoxFit.contain,
                            )
                          : Icon(method.icon, color: Colors.white, size: 32.w),
                    ),
                  ),
            SizedBox(height: 4.h),
            isSelected && method.id == 'mastercard'
                ? ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ).createShader(bounds),
                    child: Text(
                      method.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Text(
                    method.name,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                    textAlign: TextAlign.center,
                  ),
          ],
        ),
      ),
    );
  }
}

class _SavedCardWidget extends StatelessWidget {
  const _SavedCardWidget({
    required this.card,
    required this.isSelected,
    required this.onTap,
  });

  final SavedCard card;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 82.h,
        margin: EdgeInsets.only(bottom: 13.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00B545) : const Color(0xFF767676),
          borderRadius: BorderRadius.circular(8.r),
        ),
        padding: EdgeInsets.fromLTRB(24.w, 16.h, 20.w, 16.h),
        child: Row(
          children: [
            Opacity(
              opacity: isSelected ? 1.0 : 0.5,
              child: SvgPicture.asset(
                'assets/icons/social/mastercard_logo.svg',
                width: 28.w,
                height: 18.h,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    card.brand,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF32343E).withValues(alpha: 0.5),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        '*************',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w400,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.5)
                              : const Color(0xFF32343E).withValues(alpha: 0.25),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        card.lastDigits,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF32343E).withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Transform.rotate(
              angle: 3.14159,
              child: Icon(
                Icons.keyboard_arrow_down,
                color: isSelected
                    ? Colors.white
                    : const Color(0xFF32343E).withValues(alpha: 0.5),
                size: 12.w,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddNewButton extends StatelessWidget {
  const _AddNewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 62.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.dashboardPink, width: 1.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColors.dashboardPink, size: 20.w),
            SizedBox(width: 8.w),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
              ).createShader(bounds),
              child: Text(
                'ADD NEW',
                style: AppTypography.h2.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomSection extends StatelessWidget {
  const _BottomSection({
    required this.totalAmount,
    required this.onPayAndConfirm,
  });

  final String totalAmount;
  final VoidCallback onPayAndConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 34.h),
      decoration: BoxDecoration(color: Colors.black),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'TOTAL:',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                totalAmount,
                style: AppTypography.h3.copyWith(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: onPayAndConfirm,
            child: Container(
              width: 350.w,
              height: 55.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  'PAY & CONFIRM',
                  style: AppTypography.h2.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum PaymentMethodType { cash, digitalWallet, card }

class PaymentMethod {
  PaymentMethod({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    this.isSelected = false,
    this.imagePath,
    this.iconPath,
  });

  final String id;
  final String name;
  final IconData icon;
  final PaymentMethodType type;
  final bool isSelected;
  final String? imagePath;
  final String? iconPath;
}

class SavedCard {
  SavedCard({
    required this.id,
    required this.brand,
    required this.lastDigits,
    this.isSelected = false,
  });

  final String id;
  final String brand;
  final String lastDigits;
  final bool isSelected;
}
