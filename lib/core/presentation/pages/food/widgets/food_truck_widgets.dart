import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../models/food_truck_models.dart';

/// Shared widgets and utilities for food truck flow pages

class WizardNavigationButtons extends StatelessWidget {
  const WizardNavigationButtons({
    super.key,
    required this.onBack,
    required this.onNext,
    required this.backLabel,
    required this.nextLabel,
  });

  final VoidCallback onBack;
  final VoidCallback onNext;
  final String backLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
              side: BorderSide(color: const Color(0xFF303030), width: 1.w),
            ),
            onPressed: onBack,
            child: Text(
              backLabel,
              style: AppTypography.button.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF303030),
              ),
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              backgroundColor: AppColors.brandRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            onPressed: onNext,
            child: Text(
              nextLabel,
              style: AppTypography.button.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SelectableOption extends StatelessWidget {
  const SelectableOption({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          OutlinedRadio(isSelected: isSelected),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.lightBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OutlinedRadio extends StatelessWidget {
  const OutlinedRadio({super.key, required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.brandRed, width: 2.w),
      ),
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isSelected ? 12.w : 0,
        height: isSelected ? 12.w : 0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? AppColors.brandRed : Colors.transparent,
        ),
      ),
    );
  }
}

class OccasionOption extends StatelessWidget {
  const OccasionOption({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isOther = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isOther;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF6F6F6),
              border: Border.all(color: AppColors.brandRed, width: 1.w),
            ),
          ),
          SizedBox(width: 8.w),
          if (isOther)
            Expanded(
              child: Container(
                height: 46.h,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                decoration: BoxDecoration(color: const Color(0xFFECECEC)),
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF757575),
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: Container(
                height: 34.h,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF757575),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class WizardCheckboxTile extends StatelessWidget {
  const WizardCheckboxTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: AppColors.brandRed, width: 2.w),
              color: isSelected ? AppColors.brandRed.withOpacity(0.08) : null,
            ),
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 12.w : 0,
              height: isSelected ? 12.w : 0,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandRed : Colors.transparent,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? AppColors.lightBlack
                    : const Color(0xFF757575),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MenuOptionCheckbox extends StatelessWidget {
  const MenuOptionCheckbox({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.brandRed : const Color(0xFFF0EFEF),
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(
                color: isSelected
                    ? AppColors.brandRed
                    : const Color(0xFFCF2027),
                width: 1.w,
              ),
            ),
            child: isSelected
                ? Icon(Icons.check, size: 16.w, color: Colors.white)
                : null,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF757575),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddOnCard extends StatelessWidget {
  const AddOnCard({
    super.key,
    required this.label,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? AppColors.brandRed : const Color(0xFFE2E2E2),
            width: 1.2.w,
          ),
          color: isSelected ? const Color(0xFFFFF5F5) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              offset: Offset(0, 8.h),
              blurRadius: 24.r,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColors.brandRed
                    : const Color(0xFFF5F5F5),
              ),
              child: Icon(
                isSelected ? Icons.task_alt : Icons.timer_outlined,
                color: Colors.white,
                size: 28.w,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13.sp,
                      color: const Color(0xFF6F6F6F),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandRed
                      : const Color(0xFFC9C9C9),
                  width: 2.w,
                ),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.brandRed : Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddOnToggleTile extends StatelessWidget {
  const AddOnToggleTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1.w),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 13.sp,
                    color: const Color(0xFF6F6F6F),
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: AppColors.brandRed,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 14.sp,
              color: const Color(0xFF5E5E5E),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
      ],
    );
  }
}

/// Utility function to show a selection bottom sheet
Future<String?> showSelectionSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
}) {
  return showModalBottomSheet<String>(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.h3.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightBlack,
                ),
              ),
              SizedBox(height: 12.h),
              SizedBox(
                height: math.min(options.length * 56.0, 320.0).h,
                child: ListView.separated(
                  itemCount: options.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1.h, color: const Color(0xFFE1E1E1)),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        option,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          color: AppColors.lightBlack,
                        ),
                      ),
                      onTap: () => Navigator.of(context).pop(option),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Utility functions for label conversion
String labelForCuisine(
  AppLocalizations l10n,
  FoodTruckCuisineCategory category,
) {
  switch (category) {
    case FoodTruckCuisineCategory.selectAll:
      return l10n.foodTruckCuisineSelectAll;
    case FoodTruckCuisineCategory.asian:
      return l10n.foodTruckCuisineAsian;
    case FoodTruckCuisineCategory.bbq:
      return l10n.foodTruckCuisineBbq;
    case FoodTruckCuisineCategory.beverages:
      return l10n.foodTruckCuisineBeverages;
    case FoodTruckCuisineCategory.breakfast:
      return l10n.foodTruckCuisineBreakfast;
    case FoodTruckCuisineCategory.burgers:
      return l10n.foodTruckCuisineBurgers;
    case FoodTruckCuisineCategory.dessert:
      return l10n.foodTruckCuisineDessert;
    case FoodTruckCuisineCategory.healthy:
      return l10n.foodTruckCuisineHealthy;
    case FoodTruckCuisineCategory.mediterranean:
      return l10n.foodTruckCuisineMediterranean;
    case FoodTruckCuisineCategory.pizza:
      return l10n.foodTruckCuisinePizza;
    case FoodTruckCuisineCategory.sandwiches:
      return l10n.foodTruckCuisineSandwiches;
    case FoodTruckCuisineCategory.tacos:
      return l10n.foodTruckCuisineTacos;
    case FoodTruckCuisineCategory.other:
      return l10n.foodTruckCuisineOther;
  }
}

String labelForMeal(AppLocalizations l10n, FoodTruckMealType meal) {
  switch (meal) {
    case FoodTruckMealType.lunch:
      return l10n.foodTruckFoodsMealLunch;
    case FoodTruckMealType.breakfast:
      return l10n.foodTruckFoodsMealBreakfast;
    case FoodTruckMealType.dessert:
      return l10n.foodTruckFoodsMealDessert;
    case FoodTruckMealType.dinner:
      return l10n.foodTruckFoodsMealDinner;
  }
}

String labelForDish(AppLocalizations l10n, FoodTruckDishType dish) {
  switch (dish) {
    case FoodTruckDishType.main:
      return l10n.foodTruckFoodsDishMain;
    case FoodTruckDishType.side:
      return l10n.foodTruckFoodsDishSide;
    case FoodTruckDishType.drink:
      return l10n.foodTruckFoodsDishDrink;
    case FoodTruckDishType.dessert:
      return l10n.foodTruckFoodsDishDessert;
  }
}
