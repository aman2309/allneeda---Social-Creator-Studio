import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class LiveStreamCheckoutBottomSheet extends StatefulWidget {
  const LiveStreamCheckoutBottomSheet({
    super.key,
    this.productImages = const [],
    this.price = '\$1668.98',
    this.selectedColor = 'Blue',
    this.selectedSize = '128 GB',
    this.availableSizes = const ['128 GB', '256 GB', '512 GB'],
    this.description =
        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.',
  });

  final List<String> productImages;
  final String price;
  final String selectedColor;
  final String selectedSize;
  final List<String> availableSizes;
  final String description;

  static Future<void> show(
    BuildContext context, {
    List<String>? productImages,
    String? price,
    String? selectedColor,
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
      builder: (context) => LiveStreamCheckoutBottomSheet(
        productImages: productImages ?? const [],
        price: price ?? '\$1668.98',
        selectedColor: selectedColor ?? 'Blue',
        selectedSize: selectedSize ?? '128 GB',
        availableSizes: availableSizes ?? const ['128 GB', '256 GB', '512 GB'],
        description:
            description ??
            'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.',
      ),
    );
  }

  @override
  State<LiveStreamCheckoutBottomSheet> createState() =>
      _LiveStreamCheckoutBottomSheetState();
}

class _LiveStreamCheckoutBottomSheetState
    extends State<LiveStreamCheckoutBottomSheet> {
  late String _selectedSize;
  late String _selectedColor;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.selectedSize;
    _selectedColor = widget.selectedColor;
  }

  @override
  Widget build(BuildContext context) {
    final defaultImages = [
      'assets/images/social/checkout_product_image_1.webp',
      'assets/images/social/checkout_product_image_2.webp',
      'assets/images/social/checkout_product_image_3.webp',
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
                    SizedBox(height: 31.h),
                    _ColorLabel(color: _selectedColor),
                    SizedBox(height: 8.h),
                    _ColorSelector(
                      selectedColor: _selectedColor,
                      onColorSelected: (color) {
                        setState(() {
                          _selectedColor = color;
                        });
                      },
                    ),
                    SizedBox(height: 16.h),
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
                    SizedBox(height: 17.h),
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
                    SizedBox(height: 30.h),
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
    // Calculate total amount from price string (e.g., "$1668.98")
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
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: Center(
                        child: Icon(
                          Icons.image,
                          size: 30.w,
                          color: Colors.grey[600],
                        ),
                      ),
                    );
                  },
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

class _ColorLabel extends StatelessWidget {
  const _ColorLabel({required this.color});

  final String color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Colour: $color',
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        color: Colors.black,
        height: 1.4,
      ),
    );
  }
}

class _ColorSelector extends StatelessWidget {
  const _ColorSelector({
    required this.selectedColor,
    required this.onColorSelected,
  });

  final String selectedColor;
  final ValueChanged<String> onColorSelected;

  static const List<_ColorOption> _colors = [
    _ColorOption(name: 'Blue', color: Color(0xFFA7E0FF)),
    _ColorOption(name: 'Grey', color: Color(0xFF4A4A4A)),
    _ColorOption(name: 'Pink', color: Color(0xFFFFB7BA)),
    _ColorOption(name: 'Green', color: Color(0xFF94CEAA)),
    _ColorOption(name: 'Yellow', color: Color(0xFFF1DC94)),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _colors.map((colorOption) {
        final isSelected = colorOption.name == selectedColor;
        return GestureDetector(
          onTap: () => onColorSelected(colorOption.name),
          child: Container(
            margin: EdgeInsets.only(right: 7.w),
            width: 36.w,
            height: 36.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.black : Colors.transparent,
                width: 1.w,
              ),
              color: Colors.white,
            ),
            child: Center(
              child: Container(
                width: 30.w,
                height: 30.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorOption.color,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ColorOption {
  const _ColorOption({required this.name, required this.color});

  final String name;
  final Color color;
}

class _SizeLabel extends StatelessWidget {
  const _SizeLabel({required this.selectedSize});

  final String selectedSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Size: $selectedSize',
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        height: 1.4,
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
    return Row(
      children: availableSizes.map((size) {
        final isSelected = size == selectedSize;
        return GestureDetector(
          onTap: () => onSizeSelected(size),
          child: Container(
            margin: EdgeInsets.only(right: 10.w),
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
                fontSize: 13.sp,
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
            fontSize: 13.sp,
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
                      fontSize: 13.sp,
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
                  fontSize: 13.sp,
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
                      fontSize: 13.sp,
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
        fontSize: 12.sp,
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
                    fontSize: 18.sp,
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
                  errorBuilder: (context, error, stackTrace) {
                    return Text(
                      'Pay',
                      style: AppTypography.h3.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
