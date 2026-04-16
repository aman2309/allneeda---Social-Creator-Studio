import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/food/domain/usecases/create_stripe_payment_intent.dart';
import 'package:mr_amani_customer_app/features/food/domain/usecases/process_payment.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

class EcommercePaymentSelectionPage extends StatefulWidget {
  const EcommercePaymentSelectionPage({
    super.key,
    this.totalAmount = '₹ 640',
    this.isGrocery = false,
    this.isProduct = false,
    this.orderId,
  });

  final String totalAmount;
  final bool isGrocery;
  final bool isProduct;
  final int? orderId;

  @override
  State<EcommercePaymentSelectionPage> createState() =>
      _EcommercePaymentSelectionPageState();
}

class _EcommercePaymentSelectionPageState
    extends State<EcommercePaymentSelectionPage> {
  String? _selectedPaymentMethod;
  String? _selectedCardId;
  bool _isProcessingPayment = false;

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
      imagePath: 'assets/images/social/apple_pay_logo.png',
    ),
    PaymentMethod(
      id: 'google_pay',
      name: 'Google Pay',
      icon: Icons.account_balance_wallet,
      type: PaymentMethodType.digitalWallet,
      imagePath: 'assets/images/social/google_pay_logo.png',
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
    PaymentMethod(
      id: 'stripe',
      name: 'Stripe',
      icon: Icons.payment,
      type: PaymentMethodType.card,
      iconPath: 'assets/icons/social/paypal_logo.svg', // TODO: Add Stripe icon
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

  Future<void> _handlePayNow() async {
    if (widget.orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order ID is missing. Please create an order first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Handle Stripe payment separately
    if (_selectedPaymentMethod == 'stripe') {
      await _handleStripePayment();
      return;
    }

    setState(() {
      _isProcessingPayment = true;
    });

    // Parse totalAmount to extract numeric value
    final amountString = widget.totalAmount.replaceAll(RegExp(r'[^0-9.]'), '');
    final amount = double.tryParse(amountString) ?? 0.0;

    // Get payment method ID based on selection
    final paymentMethodId = _getPaymentMethodId(_selectedPaymentMethod);

    // Generate reference number
    final referenceNumber = 'REF${DateTime.now().millisecondsSinceEpoch}';

    final processPayment = di.sl<ProcessPayment>();
    final result = await processPayment(
      ProcessPaymentParams(
        orderId: widget.orderId!,
        paymentMethodId: paymentMethodId,
        amount: amount,
        referenceNumber: referenceNumber,
        metadata: 'Payment via ${_selectedPaymentMethod ?? "card"}',
        transactionType: 'Order_Now_Payment',
        status: 'completed',
      ),
    );

    if (!mounted) return;

    setState(() {
      _isProcessingPayment = false;
    });

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message ?? 'Payment failed'),
            backgroundColor: Colors.red,
          ),
        );
      },
      (response) {
        // Payment successful - navigate to success page
        if (widget.isProduct) {
          context.push('${AppRoutes.ecommercePaymentSuccess}?isProduct=true');
        } else if (widget.isGrocery) {
          context.push('${AppRoutes.ecommercePaymentSuccess}?isGrocery=true');
        } else {
          context.push(AppRoutes.ecommercePaymentSuccess);
        }
      },
    );
  }

  Future<void> _handleStripePayment() async {
    setState(() {
      _isProcessingPayment = true;
    });

    try {
      // Parse totalAmount to extract numeric value
      final amountString = widget.totalAmount.replaceAll(
        RegExp(r'[^0-9.]'),
        '',
      );
      final amount = double.tryParse(amountString) ?? 0.0;

      // Get user email from profile provider
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      final userEmail =
          profileProvider.userProfile?.email ?? 'customer@example.com';

      // Step 1: Create payment intent
      final createPaymentIntent = di.sl<CreateStripePaymentIntent>();
      final createResult = await createPaymentIntent(
        CreateStripePaymentIntentParams(
          amount: amount,
          currency: 'USD',
          customerEmail: userEmail,
          metadata: {'orderId': widget.orderId.toString()},
        ),
      );

      if (!mounted) return;

      createResult.fold(
        (failure) {
          setState(() {
            _isProcessingPayment = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                failure.message ?? 'Failed to create payment intent',
              ),
              backgroundColor: Colors.red,
            ),
          );
        },
        (paymentIntentResponse) async {
          // Step 2: Show Stripe Payment Sheet
          final clientSecret = paymentIntentResponse.data.clientSecret;
          final paymentIntentId = paymentIntentResponse.data.paymentIntentId;

          // Show Stripe Payment Sheet and get payment method ID
          final paymentSuccess = await _showStripePaymentDialog(
            clientSecret: clientSecret,
            paymentIntentId: paymentIntentId,
          );

          if (!mounted) {
            setState(() {
              _isProcessingPayment = false;
            });
            return;
          }

          // If payment was cancelled or failed
          if (!paymentSuccess) {
            setState(() {
              _isProcessingPayment = false;
            });
            return;
          }

          setState(() {
            _isProcessingPayment = false;
          });

          // Payment successful - navigate to success page with main navigation
          if (widget.isProduct) {
            context.go('${AppRoutes.ecommercePaymentSuccess}?isProduct=true');
          } else if (widget.isGrocery) {
            context.go('${AppRoutes.ecommercePaymentSuccess}?isGrocery=true');
          } else {
            context.go(AppRoutes.ecommercePaymentSuccess);
          }
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessingPayment = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<bool> _showStripePaymentDialog({
    required String clientSecret,
    required String paymentIntentId,
  }) async {
    try {
      // Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Mr. Amani',
          style: ThemeMode.system,
        ),
      );

      // Present Payment Sheet - this will confirm the payment intent automatically
      await Stripe.instance.presentPaymentSheet();

      // Payment successful
      return true;
    } on StripeException catch (e) {
      // Handle Stripe-specific errors
      if (e.error.code == FailureCode.Canceled) {
        // User cancelled the payment
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment cancelled'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return false;
      } else {
        // Other Stripe errors
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Stripe error: ${e.error.message ?? 'Unknown error'}',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return false;
      }
    } catch (e) {
      // Handle other errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  int _getPaymentMethodId(String? paymentMethod) {
    // Map payment method to ID (you may need to adjust these IDs based on your API)
    switch (paymentMethod) {
      case 'cash':
        return 2; // Cash
      case 'mastercard':
      case 'visa':
        return 1; // Credit Card
      case 'apple_pay':
        return 3; // Apple Pay
      case 'google_pay':
        return 4; // Google Pay
      case 'paypal':
        return 5; // PayPal
      case 'stripe':
        return 6; // Stripe
      default:
        return 1; // Default to Credit Card
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(onBack: () => context.pop(), isDark: isDark),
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
                      isDark: isDark,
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
                        isDark: isDark,
                      ),
                    ),
                    SizedBox(height: 9.h),
                    _AddNewButton(
                      onTap: () {
                        context.push(AppRoutes.ecommerceAddCard);
                      },
                      isDark: isDark,
                    ),
                    SizedBox(height: 197.h),
                  ],
                ),
              ),
            ),
            _BottomSection(
              totalAmount: widget.totalAmount,
              onPayNow: _handlePayNow,
              isProcessing: _isProcessingPayment,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.isDark});

  final VoidCallback onBack;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 45.w,
              height: 45.w,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                borderRadius: BorderRadius.circular(1000.r),
                border: Border.all(color: AppColors.accentDark, width: 1.w),
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.accentDark,
                  size: 18.w,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Select Payment Mode',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.lightBlack,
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
    required this.isDark,
  });

  final List<PaymentMethod> paymentMethods;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final bool isDark;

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
            isDark: isDark,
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
    required this.isDark,
  });

  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 85.w,
        margin: EdgeInsets.only(right: 14.w),
        child: Column(
          children: [
            Container(
              width: 85.w,
              height: 72.h,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF353536)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
                border: isSelected
                    ? Border.all(color: AppColors.brandRed, width: 1.w)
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
                            : ColorFilter.mode(
                                isDark ? Colors.white : AppColors.lightBlack,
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
                            color: isDark ? Colors.white : AppColors.lightBlack,
                            size: 32.w,
                          );
                        },
                      )
                    : Icon(
                        method.icon,
                        color: isDark ? Colors.white : AppColors.lightBlack,
                        size: 32.w,
                      ),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              method.name,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: isSelected
                    ? AppColors.brandRed
                    : isDark
                    ? Colors.white.withOpacity(0.5)
                    : const Color(0xFF454545),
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
    required this.isDark,
  });

  final SavedCard card;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 82.h,
        margin: EdgeInsets.only(bottom: 13.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.promotionGreen
              : isDark
              ? const Color(0xFF767676)
              : const Color(0xFF767676).withOpacity(0.5),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    card.brand,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : isDark
                          ? const Color(0xFF32343E).withOpacity(0.5)
                          : const Color(0xFF32343E).withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 3.5.h),
                  Row(
                    children: [
                      Text(
                        '*************',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: isSelected
                              ? Colors.white.withOpacity(0.5)
                              : isDark
                              ? const Color(0xFF32343E).withOpacity(0.25)
                              : const Color(0xFF32343E).withOpacity(0.25),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        card.lastDigits,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : isDark
                              ? const Color(0xFF32343E).withOpacity(0.5)
                              : const Color(0xFF32343E).withOpacity(0.5),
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
                    : isDark
                    ? const Color(0xFF32343E).withOpacity(0.5)
                    : const Color(0xFF32343E).withOpacity(0.5),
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
  const _AddNewButton({required this.onTap, required this.isDark});

  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 350.w,
        height: 62.h,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.promotionGreen, width: 1.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.rotate(
              angle: 0.785398, // 45 degrees
              child: Icon(
                Icons.close,
                color: AppColors.promotionGreen,
                size: 20.w,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'ADD NEW',
              style: AppTypography.h2.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.promotionGreen,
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
    required this.onPayNow,
    required this.isDark,
    this.isProcessing = false,
  });

  final String totalAmount;
  final VoidCallback onPayNow;
  final bool isDark;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 34.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : Colors.white,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'TOTAL:',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.lightBlack,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                totalAmount,
                style: AppTypography.h3.copyWith(
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.lightBlack,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: isProcessing ? null : onPayNow,
            child: Opacity(
              opacity: isProcessing ? 0.6 : 1.0,
              child: Container(
                width: 350.w,
                height: 55.h,
                decoration: BoxDecoration(
                  color: AppColors.brandRed,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: isProcessing
                      ? const ThemedLoader(
                          useLightColor: true,
                          strokeWidth: 2,
                        )
                      : Text(
                          'PAY NOW',
                          style: AppTypography.h2.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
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
