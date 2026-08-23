import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class CheckoutBottomSheet extends StatefulWidget {
  const CheckoutBottomSheet({
    super.key,
    this.productImages = const [],
    this.price = '\$49.00',
    this.color = 'Yellow',
    this.selectedSize = 'XS. 34',
    this.availableSizes = const [
      'XS. 34',
      'S. 36',
      'M. 38',
      'L. 40',
      'XL. 42',
      'XXL. 44',
      '3XL. 46',
    ],
    this.description =
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.',
  });

  final List<String> productImages;
  final String price;
  final String color;
  final String selectedSize;
  final List<String> availableSizes;
  final String description;

  static Future<void> show(
    BuildContext context, {
    List<String>? productImages,
    String? price,
    String? color,
    String? selectedSize,
    List<String>? availableSizes,
    String? description,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => CheckoutBottomSheet(
        productImages: productImages ?? const [],
        price: price ?? '\$49.00',
        color: color ?? 'Yellow',
        selectedSize: selectedSize ?? 'XS. 34',
        availableSizes:
            availableSizes ??
            const [
              'XS. 34',
              'S. 36',
              'M. 38',
              'L. 40',
              'XL. 42',
              'XXL. 44',
              '3XL. 46',
            ],
        description:
            description ??
            'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.',
      ),
    );
  }

  @override
  State<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends State<CheckoutBottomSheet> {
  late String _selectedSize;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.selectedSize;
  }

  @override
  Widget build(BuildContext context) {
    final defaultImages = [
      'assets/images/social/product_image_1.webp',
      'assets/images/social/product_image_2.webp',
      'assets/images/social/product_image_3.webp',
    ];
    final images = widget.productImages.isEmpty
        ? defaultImages
        : widget.productImages;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProductImages(images: images),
              Padding(
                padding: EdgeInsets.fromLTRB(26.w, 27.5.h, 26.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PriceDisplay(price: widget.price),
                    SizedBox(height: 8.h),
                    _ColorDisplay(color: widget.color),
                    SizedBox(height: 8.h),
                    _SizeLabel(selectedSize: _selectedSize),
                    SizedBox(height: 8.h),
                    _SizeSelector(
                      availableSizes: widget.availableSizes,
                      selectedSize: _selectedSize,
                      onSizeSelected: (size) {
                        setState(() {
                          _selectedSize = size;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    _QuantitySelector(
                      quantity: _quantity,
                      onDecrement: () {
                        if (_quantity > 1) {
                          setState(() {
                            _quantity--;
                          });
                        }
                      },
                      onIncrement: () {
                        setState(() {
                          _quantity++;
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    _DescriptionText(text: widget.description),
                    SizedBox(height: 30.h),
                    _ActionButtons(
                      price: widget.price,
                      quantity: _quantity,
                      onCheckout: () {
                        Navigator.of(context).pop();
                        _navigateToPaymentSelection(
                          context,
                          widget.price,
                          _quantity,
                        );
                      },
                      onPay: () {
                        Navigator.of(context).pop();
                        _navigateToPaymentSelection(
                          context,
                          widget.price,
                          _quantity,
                        );
                      },
                    ),
                    SizedBox(height: 34.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToPaymentSelection(
    BuildContext context,
    String price,
    int quantity,
  ) {
    // Calculate total amount from price string (e.g., "$49.00")
    final priceStr = price.replaceAll('\$', '').replaceAll(',', '');
    final priceValue = double.tryParse(priceStr) ?? 0.0;
    final totalAmount = (priceValue * quantity).toInt();

    // Add tax (approximately 2.6%) to match the design
    final taxMultiplier = 78998 / 76998;
    final totalWithTax = (totalAmount * taxMultiplier).round();
    final formattedAmountToBePaid =
        '₹ ${totalWithTax.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';

    context.push(
      '${AppRoutes.socialPaymentSelection}?totalAmount=${Uri.encodeComponent(formattedAmountToBePaid)}',
    );
  }
}

class _ProductImages extends StatelessWidget {
  const _ProductImages({required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 89.h,
      child: Row(
        children: images.map((image) {
          return Expanded(
            child: SizedBox(
              height: 89.h,
              child: ClipRRect(
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 89.h,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PriceDisplay extends StatelessWidget {
  const _PriceDisplay({required this.price});

  final String price;

  @override
  Widget build(BuildContext context) {
    final parts = price.split('.');
    final dollarSign = parts[0].substring(0, 1);
    final wholeNumber = parts[0].substring(1);
    final decimal = parts.length > 1 ? '.${parts[1]}' : '';

    return RichText(
      text: TextSpan(
        style: AppTypography.h3.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
        children: [
          TextSpan(text: dollarSign),
          TextSpan(
            text: wholeNumber,
            style: AppTypography.h3.copyWith(
              fontSize: 32.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          if (decimal.isNotEmpty)
            TextSpan(
              text: decimal,
              style: AppTypography.h3.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
        ],
      ),
    );
  }
}

class _ColorDisplay extends StatelessWidget {
  const _ColorDisplay({required this.color});

  final String color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Colour: $color',
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 11.sp,
        fontWeight: FontWeight.w500,
        color: Colors.black,
        height: 1.4,
      ),
    );
  }
}

class _SizeLabel extends StatelessWidget {
  const _SizeLabel({required this.selectedSize});

  final String selectedSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: Colors.black,
          height: 1.4,
        ),
        children: [
          const TextSpan(text: 'Court set: '),
          TextSpan(
            text: selectedSize,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeSelector extends StatelessWidget {
  const _SizeSelector({
    required this.availableSizes,
    required this.selectedSize,
    required this.onSizeSelected,
  });

  final List<String> availableSizes;
  final String selectedSize;
  final ValueChanged<String> onSizeSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: availableSizes.map((size) {
        final isSelected = size == selectedSize;
        return GestureDetector(
          onTap: () => onSizeSelected(size),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? Colors.black : const Color(0xFF696969),
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              size,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? Colors.black
                    : Colors.black.withValues(alpha: 0.6),
                height: 1.4,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Quantity:',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            height: 1.4,
          ),
        ),
        const Spacer(),
        Container(
          width: 133.w,
          height: 34.h,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDADADA), width: 1.w),
            borderRadius: BorderRadius.circular(6.r),
            color: Colors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onDecrement,
                child: Container(
                  width: 34.w,
                  height: 34.h,
                  alignment: Alignment.center,
                  child: Text(
                    '-',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              Text(
                quantity.toString(),
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  height: 1.4,
                ),
              ),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 34.w,
                  height: 34.h,
                  alignment: Alignment.center,
                  child: Text(
                    '+',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DescriptionText extends StatelessWidget {
  const _DescriptionText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 11.sp,
        fontWeight: FontWeight.w500,
        color: Colors.black,
        height: 1.4,
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.price,
    required this.quantity,
    required this.onCheckout,
    required this.onPay,
  });

  final String price;
  final int quantity;
  final VoidCallback onCheckout;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onCheckout,
            child: Container(
              height: 55.h,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: Text(
                  'Checkout',
                  style: AppTypography.h3.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: GestureDetector(
            onTap: onPay,
            child: Container(
              height: 55.h,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/social/apple_pay_logo.svg',
                  width: 66.w,
                  height: 44.h,
                  fit: BoxFit.contain,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
