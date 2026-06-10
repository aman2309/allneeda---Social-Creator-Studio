import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/models/food_truck_models.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/food_truck_widgets.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

// Re-export models and widgets for convenience
export 'package:mr_amani_customer_app/core/presentation/pages/food/models/food_truck_models.dart';
export 'package:mr_amani_customer_app/core/presentation/pages/food/widgets/food_truck_widgets.dart';

class FoodTruckOccasionPage extends StatefulWidget {
  const FoodTruckOccasionPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckOccasionPage> createState() => _FoodTruckOccasionPageState();
}

class _FoodTruckOccasionPageState extends State<FoodTruckOccasionPage> {
  late FoodTruckOccasionType _selection = widget.data.occasion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Text(
                        l10n.foodTruckOccasionTitle,
                        style: AppTypography.h2.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    SelectableOption(
                      label: l10n.foodTruckOccasionOneTime,
                      isSelected: _selection == FoodTruckOccasionType.oneTime,
                      onTap: () => setState(
                        () => _selection = FoodTruckOccasionType.oneTime,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    SelectableOption(
                      label: l10n.foodTruckOccasionRecurring,
                      isSelected: _selection == FoodTruckOccasionType.recurring,
                      onTap: () => setState(
                        () => _selection = FoodTruckOccasionType.recurring,
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          occasion: _selection,
                        );
                        // If catering, go to guest count. If vending, go to event details.
                        if (widget.data.serviceType ==
                            FoodTruckServiceType.catering) {
                          context.push(
                            AppRoutes.foodTruckGuestCount,
                            extra: updated,
                          );
                        } else {
                          context.push(
                            AppRoutes.foodTruckEventDetails,
                            extra: updated,
                          );
                        }
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckWeddingPage extends StatefulWidget {
  const FoodTruckWeddingPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckWeddingPage> createState() => _FoodTruckWeddingPageState();
}

class _FoodTruckWeddingPageState extends State<FoodTruckWeddingPage> {
  late FoodTruckWeddingAnswer _answer = widget.data.weddingAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckWeddingTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.foodTruckWeddingQuestion,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF444444),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    SelectableOption(
                      label: l10n.foodTruckWeddingYes,
                      isSelected: _answer == FoodTruckWeddingAnswer.yes,
                      onTap: () =>
                          setState(() => _answer = FoodTruckWeddingAnswer.yes),
                    ),
                    SizedBox(height: 16.h),
                    SelectableOption(
                      label: l10n.foodTruckWeddingNo,
                      isSelected: _answer == FoodTruckWeddingAnswer.no,
                      onTap: () =>
                          setState(() => _answer = FoodTruckWeddingAnswer.no),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () => context.push(
                        AppRoutes.foodTruckCuisine,
                        extra: widget.data.copyWith(weddingAnswer: _answer),
                      ),
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckCuisinePage extends StatefulWidget {
  const FoodTruckCuisinePage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckCuisinePage> createState() => _FoodTruckCuisinePageState();
}

class _FoodTruckCuisinePageState extends State<FoodTruckCuisinePage> {
  late FoodTruckWizardData _wizardData = widget.data;

  bool _isCuisineSelected(FoodTruckCuisineCategory category) {
    if (category == FoodTruckCuisineCategory.selectAll) {
      return _wizardData.selectedCuisines.length ==
          FoodTruckCuisineCategory.values.length - 1;
    }
    return _wizardData.selectedCuisines.contains(category);
  }

  void _toggleCuisine(FoodTruckCuisineCategory category) {
    setState(() {
      if (category == FoodTruckCuisineCategory.selectAll) {
        final allSelected =
            _wizardData.selectedCuisines.length ==
            FoodTruckCuisineCategory.values.length - 1;
        if (allSelected) {
          _wizardData = _wizardData.copyWith(selectedCuisines: {});
        } else {
          _wizardData = _wizardData.copyWith(
            selectedCuisines: {
              for (final item in FoodTruckCuisineCategory.values)
                if (item != FoodTruckCuisineCategory.selectAll) item,
            },
          );
        }
      } else {
        final updated = Set<FoodTruckCuisineCategory>.from(
          _wizardData.selectedCuisines,
        );
        if (!updated.add(category)) {
          updated.remove(category);
        }
        _wizardData = _wizardData.copyWith(selectedCuisines: updated);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckCuisineTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.foodTruckCuisineSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Expanded(
                      child: ListView.builder(
                        itemCount: FoodTruckCuisineCategory.values.length,
                        itemBuilder: (context, index) {
                          final category =
                              FoodTruckCuisineCategory.values[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: WizardCheckboxTile(
                              label: labelForCuisine(l10n, category),
                              isSelected: _isCuisineSelected(category),
                              onTap: () => _toggleCuisine(category),
                            ),
                          );
                        },
                      ),
                    ),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        // For vending flow, go to guest count page
                        context.push(
                          AppRoutes.foodTruckVendingGuestCount,
                          extra: _wizardData,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckVendingGuestCountPage extends StatefulWidget {
  const FoodTruckVendingGuestCountPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckVendingGuestCountPage> createState() =>
      _FoodTruckVendingGuestCountPageState();
}

class _FoodTruckVendingGuestCountPageState
    extends State<FoodTruckVendingGuestCountPage> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.data.guestCount ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckGuestCountTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 34.h),
                          Text(
                            l10n.foodTruckGuestCountSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 36.h),
                    Center(
                      child: Container(
                        width: 346.w,
                        height: 52.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          border: Border(
                            bottom: BorderSide(
                              color: const Color(0xFF878787),
                              width: 2.w,
                            ),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 15.w,
                          vertical: 11.h,
                        ),
                        alignment: Alignment.centerLeft,
                        child: TextField(
                          controller: _controller,
                          keyboardType: TextInputType.number,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.lightBlack,
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.foodTruckGuestCountHint,
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF9C9C9C),
                            ),
                            border: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          guestCount: _controller.text.trim(),
                        );
                        context.push(
                          AppRoutes.foodTruckVendingDate,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckFoodsPage extends StatefulWidget {
  const FoodTruckFoodsPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckFoodsPage> createState() => _FoodTruckFoodsPageState();
}

class _FoodTruckFoodsPageState extends State<FoodTruckFoodsPage> {
  late FoodTruckWizardData _wizardData = widget.data;

  void _toggleMeal(FoodTruckMealType meal) {
    setState(() {
      final updated = Set<FoodTruckMealType>.from(_wizardData.selectedMeals);
      if (!updated.add(meal)) {
        updated.remove(meal);
      }
      _wizardData = _wizardData.copyWith(selectedMeals: updated);
    });
  }

  void _toggleDish(FoodTruckDishType dish) {
    setState(() {
      final updated = Set<FoodTruckDishType>.from(_wizardData.selectedDishes);
      if (!updated.add(dish)) {
        updated.remove(dish);
      }
      _wizardData = _wizardData.copyWith(selectedDishes: updated);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckFoodsTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.foodTruckFoodsSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      l10n.foodTruckFoodsMealLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF757575),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ...FoodTruckMealType.values.map(
                      (meal) => Padding(
                        padding: EdgeInsets.only(bottom: 14.h),
                        child: WizardCheckboxTile(
                          label: labelForMeal(l10n, meal),
                          isSelected: _wizardData.selectedMeals.contains(meal),
                          onTap: () => _toggleMeal(meal),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      l10n.foodTruckFoodsDishLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF757575),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ...FoodTruckDishType.values.map(
                      (dish) => Padding(
                        padding: EdgeInsets.only(bottom: 14.h),
                        child: WizardCheckboxTile(
                          label: labelForDish(l10n, dish),
                          isSelected: _wizardData.selectedDishes.contains(dish),
                          onTap: () => _toggleDish(dish),
                        ),
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () => context.push(
                        AppRoutes.foodTruckGuestCount,
                        extra: _wizardData,
                      ),
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckGuestCountPage extends StatefulWidget {
  const FoodTruckGuestCountPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckGuestCountPage> createState() =>
      _FoodTruckGuestCountPageState();
}

class _FoodTruckGuestCountPageState extends State<FoodTruckGuestCountPage> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.data.guestCount ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckGuestCountTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 34.h),
                          Text(
                            l10n.foodTruckGuestCountSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 36.h),
                    Center(
                      child: Container(
                        width: 346.w,
                        height: 52.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          border: Border(
                            bottom: BorderSide(
                              color: const Color(0xFF878787),
                              width: 2.w,
                            ),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 15.w,
                          vertical: 11.h,
                        ),
                        alignment: Alignment.centerLeft,
                        child: TextField(
                          controller: _controller,
                          keyboardType: TextInputType.number,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.lightBlack,
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.foodTruckGuestCountHint,
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF9C9C9C),
                            ),
                            border: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          guestCount: _controller.text.trim(),
                        );
                        // If catering, go to menu options. If vending, go to date.
                        if (widget.data.serviceType ==
                            FoodTruckServiceType.catering) {
                          context.push(
                            AppRoutes.foodTruckMenuOptions,
                            extra: updated,
                          );
                        } else {
                          context.push(AppRoutes.foodTruckDate, extra: updated);
                        }
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckEventDetailsPage extends StatefulWidget {
  const FoodTruckEventDetailsPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckEventDetailsPage> createState() =>
      _FoodTruckEventDetailsPageState();
}

class _FoodTruckEventDetailsPageState extends State<FoodTruckEventDetailsPage> {
  late final TextEditingController _eventNameController = TextEditingController(
    text: widget.data.eventName ?? '',
  );
  late final TextEditingController _websiteController = TextEditingController(
    text: widget.data.website ?? '',
  );

  @override
  void dispose() {
    _eventNameController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Text(
                        'Event Details',
                        style: AppTypography.h2.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Center(
                      child: Text(
                        'What are your Event Details?',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.lightBlack,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.781.w,
                                vertical: 9.563.h,
                              ),
                              child: Text(
                                'Event Name',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF686868),
                                ),
                              ),
                            ),
                            Container(
                              height: 52.595.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFE2E2E2),
                                  width: 0.956.w,
                                ),
                                borderRadius: BorderRadius.circular(5.738.r),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 5.w),
                              child: AppTextField(
                                controller: _eventNameController,
                                hintText: 'Enter Event Name',
                                fillColor: Colors.transparent,
                                showBorder: false,
                                textColor: const Color(0xFF9C9C9C),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.781.w,
                                vertical: 9.563.h,
                              ),
                              child: Text(
                                'Website',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF686868),
                                ),
                              ),
                            ),
                            Container(
                              height: 52.595.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFE2E2E2),
                                  width: 0.956.w,
                                ),
                                borderRadius: BorderRadius.circular(5.738.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 9.563.h,
                              ),
                              child: AppTextField(
                                controller: _websiteController,
                                hintText: 'Enter Webiste',
                                keyboardType: TextInputType.url,
                                fillColor: Colors.transparent,
                                showBorder: false,
                                textColor: const Color(0xFF9C9C9C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          eventName: _eventNameController.text.trim(),
                          website: _websiteController.text.trim(),
                        );
                        // Navigate to occasion type selection page
                        context.push(
                          AppRoutes.foodTruckOccasionTypeSelection,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckOccasionTypeSelectionPage extends StatefulWidget {
  const FoodTruckOccasionTypeSelectionPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckOccasionTypeSelectionPage> createState() =>
      _FoodTruckOccasionTypeSelectionPageState();
}

class _FoodTruckOccasionTypeSelectionPageState
    extends State<FoodTruckOccasionTypeSelectionPage> {
  late FoodTruckOccasionTypeSelection _selection =
      widget.data.occasionTypeSelection ??
      FoodTruckOccasionTypeSelection.universityOrCollege;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Text(
                        'Occasion',
                        style: AppTypography.h2.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            OccasionOption(
                              label: 'University or College',
                              isSelected:
                                  _selection ==
                                  FoodTruckOccasionTypeSelection
                                      .universityOrCollege,
                              onTap: () => setState(
                                () =>
                                    _selection = FoodTruckOccasionTypeSelection
                                        .universityOrCollege,
                              ),
                            ),
                            SizedBox(height: 13.h),
                            OccasionOption(
                              label: 'Healthcare Facility',
                              isSelected:
                                  _selection ==
                                  FoodTruckOccasionTypeSelection
                                      .healthcareFacility,
                              onTap: () => setState(
                                () =>
                                    _selection = FoodTruckOccasionTypeSelection
                                        .healthcareFacility,
                              ),
                            ),
                            SizedBox(height: 13.h),
                            OccasionOption(
                              label: 'Business Park or Center',
                              isSelected:
                                  _selection ==
                                  FoodTruckOccasionTypeSelection
                                      .businessParkOrCenter,
                              onTap: () => setState(
                                () =>
                                    _selection = FoodTruckOccasionTypeSelection
                                        .businessParkOrCenter,
                              ),
                            ),
                            SizedBox(height: 13.h),
                            OccasionOption(
                              label: 'An individual business',
                              isSelected:
                                  _selection ==
                                  FoodTruckOccasionTypeSelection
                                      .individualBusiness,
                              onTap: () => setState(
                                () =>
                                    _selection = FoodTruckOccasionTypeSelection
                                        .individualBusiness,
                              ),
                            ),
                            SizedBox(height: 13.h),
                            OccasionOption(
                              label: 'Other',
                              isSelected:
                                  _selection ==
                                  FoodTruckOccasionTypeSelection.other,
                              onTap: () => setState(
                                () => _selection =
                                    FoodTruckOccasionTypeSelection.other,
                              ),
                              isOther: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          occasionTypeSelection: _selection,
                        );
                        // Navigate to cuisine page
                        context.push(
                          AppRoutes.foodTruckCuisine,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckMenuOptionsPage extends StatefulWidget {
  const FoodTruckMenuOptionsPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckMenuOptionsPage> createState() =>
      _FoodTruckMenuOptionsPageState();
}

class _FoodTruckMenuOptionsPageState extends State<FoodTruckMenuOptionsPage> {
  late FoodTruckWizardData _wizardData = widget.data;

  void _toggleOption(FoodTruckMenuOption option) {
    setState(() {
      final updated = Set<FoodTruckMenuOption>.from(
        _wizardData.selectedMenuOptions,
      );
      if (!updated.add(option)) {
        updated.remove(option);
      }
      _wizardData = _wizardData.copyWith(selectedMenuOptions: updated);
    });
  }

  String _getLabelForOption(AppLocalizations l10n, FoodTruckMenuOption option) {
    switch (option) {
      case FoodTruckMenuOption.pizza:
        return l10n.foodTruckMenuOptionsFoodPizza;
      case FoodTruckMenuOption.burgers:
        return l10n.foodTruckMenuOptionsFoodBurgers;
      case FoodTruckMenuOption.sandwich:
        return l10n.foodTruckMenuOptionsFoodSandwich;
      case FoodTruckMenuOption.pasta:
        return l10n.foodTruckMenuOptionsFoodPasta;
      case FoodTruckMenuOption.bbq:
        return l10n.foodTruckMenuOptionsFoodBbq;
      case FoodTruckMenuOption.grilled:
        return l10n.foodTruckMenuOptionsFoodGrilled;
      case FoodTruckMenuOption.noodles:
        return l10n.foodTruckMenuOptionsFoodNoodles;
      case FoodTruckMenuOption.wraps:
        return l10n.foodTruckMenuOptionsFoodWraps;
      case FoodTruckMenuOption.tacos:
        return l10n.foodTruckMenuOptionsFoodTacos;
      case FoodTruckMenuOption.cakes:
        return l10n.foodTruckMenuOptionsDessertCakes;
      case FoodTruckMenuOption.pastries:
        return l10n.foodTruckMenuOptionsDessertPastries;
      case FoodTruckMenuOption.iceCream:
        return l10n.foodTruckMenuOptionsDessertIceCream;
      case FoodTruckMenuOption.cheesecake:
        return l10n.foodTruckMenuOptionsDessertCheesecake;
      case FoodTruckMenuOption.puddings:
        return l10n.foodTruckMenuOptionsDessertPuddings;
      case FoodTruckMenuOption.donuts:
        return l10n.foodTruckMenuOptionsDessertDonuts;
      case FoodTruckMenuOption.waffles:
        return l10n.foodTruckMenuOptionsDessertWaffles;
      case FoodTruckMenuOption.tiramisu:
        return l10n.foodTruckMenuOptionsDessertTiramisu;
      case FoodTruckMenuOption.cookies:
        return l10n.foodTruckMenuOptionsDessertCookies;
      case FoodTruckMenuOption.softDrink:
        return l10n.foodTruckMenuOptionsDrinkSoftDrink;
      case FoodTruckMenuOption.coffee:
        return l10n.foodTruckMenuOptionsDrinkCoffee;
      case FoodTruckMenuOption.tea:
        return l10n.foodTruckMenuOptionsDrinkTea;
      case FoodTruckMenuOption.cocktail:
        return l10n.foodTruckMenuOptionsDrinkCocktail;
      case FoodTruckMenuOption.lassi:
        return l10n.foodTruckMenuOptionsDrinkLassi;
      case FoodTruckMenuOption.icedTea:
        return l10n.foodTruckMenuOptionsDrinkIcedTea;
      case FoodTruckMenuOption.mocktails:
        return l10n.foodTruckMenuOptionsDrinkMocktails;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final foodOptions = [
      FoodTruckMenuOption.pizza,
      FoodTruckMenuOption.burgers,
      FoodTruckMenuOption.sandwich,
      FoodTruckMenuOption.pasta,
      FoodTruckMenuOption.bbq,
      FoodTruckMenuOption.grilled,
      FoodTruckMenuOption.noodles,
      FoodTruckMenuOption.wraps,
      FoodTruckMenuOption.tacos,
    ];
    final dessertOptions = [
      FoodTruckMenuOption.cakes,
      FoodTruckMenuOption.pastries,
      FoodTruckMenuOption.iceCream,
      FoodTruckMenuOption.cheesecake,
      FoodTruckMenuOption.puddings,
      FoodTruckMenuOption.donuts,
      FoodTruckMenuOption.waffles,
      FoodTruckMenuOption.tiramisu,
      FoodTruckMenuOption.cookies,
    ];
    final drinkOptions = [
      FoodTruckMenuOption.softDrink,
      FoodTruckMenuOption.coffee,
      FoodTruckMenuOption.tea,
      FoodTruckMenuOption.cocktail,
      FoodTruckMenuOption.lassi,
      FoodTruckMenuOption.icedTea,
      FoodTruckMenuOption.mocktails,
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 19.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckMenuOptionsTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.foodTruckMenuOptionsSubtitle,
                            style: AppTypography.h4.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.foodTruckMenuOptionsDescription,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 11.sp,
                              color: const Color(0xFF9C9C9C),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Food Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.foodTruckMenuOptionsCategoryFood,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.lightBlack,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              ...foodOptions.map(
                                (option) => Padding(
                                  padding: EdgeInsets.only(bottom: 10.h),
                                  child: MenuOptionCheckbox(
                                    label: _getLabelForOption(l10n, option),
                                    isSelected: _wizardData.selectedMenuOptions
                                        .contains(option),
                                    onTap: () => _toggleOption(option),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        // Dessert Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.foodTruckMenuOptionsCategoryDessert,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.lightBlack,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              ...dessertOptions.map(
                                (option) => Padding(
                                  padding: EdgeInsets.only(bottom: 10.h),
                                  child: MenuOptionCheckbox(
                                    label: _getLabelForOption(l10n, option),
                                    isSelected: _wizardData.selectedMenuOptions
                                        .contains(option),
                                    onTap: () => _toggleOption(option),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        // Drinks Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.foodTruckMenuOptionsCategoryDrinks,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.lightBlack,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 10.h),
                              ...drinkOptions.map(
                                (option) => Padding(
                                  padding: EdgeInsets.only(bottom: 10.h),
                                  child: MenuOptionCheckbox(
                                    label: _getLabelForOption(l10n, option),
                                    isSelected: _wizardData.selectedMenuOptions
                                        .contains(option),
                                    onTap: () => _toggleOption(option),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () => context.push(
                        AppRoutes.foodTruckDate,
                        extra: _wizardData,
                      ),
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckDatePage extends StatefulWidget {
  const FoodTruckDatePage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckDatePage> createState() => _FoodTruckDatePageState();
}

class _FoodTruckDatePageState extends State<FoodTruckDatePage> {
  late DateTime? _startDate = widget.data.startDate;
  late DateTime? _endDate = widget.data.endDate;
  late bool _isMultipleDays = !widget.data.isSingleDay;

  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncControllers();
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  void _syncControllers() {
    final material = MaterialLocalizations.of(context);
    _startDateController.text = _startDate != null
        ? material.formatMediumDate(_startDate!)
        : '';
    _endDateController.text = _endDate != null
        ? material.formatMediumDate(_endDate!)
        : '';
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
      _syncControllers();
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (_startDate ?? DateTime.now()),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
      _syncControllers();
    }
  }

  void _toggleMultipleDays() {
    setState(() {
      _isMultipleDays = !_isMultipleDays;
      if (!_isMultipleDays) {
        _endDate = null;
      }
    });
    _syncControllers();
  }

  Widget _buildOutlinedField({
    required String label,
    required String hint,
    required TextEditingController controller,
    VoidCallback? onTap,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    bool readOnly = false,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 4.h),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: controller,
                  hintText: hint,
                  fillColor: Colors.transparent,
                  readOnly: readOnly,
                  enabled: enabled,
                  onTap: onTap,
                  keyboardType: keyboardType,
                  showBorder: false,
                  textColor: const Color(0xFF9C9C9C),
                ),
              ),
              if (suffixIcon != null) suffixIcon,
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckDateTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.foodTruckDateSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.foodTruckDateDescription,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: const Color(0xFF9C9C9C),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    _buildOutlinedField(
                      label: l10n.foodTruckDateStartDateLabel,
                      hint: l10n.foodTruckDateStartDateHint,
                      controller: _startDateController,
                      readOnly: true,
                      onTap: _selectStartDate,
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 19.w,
                        color: const Color(0xFF9C9C9C),
                      ),
                    ),
                    if (_isMultipleDays) ...[
                      SizedBox(height: 20.h),
                      _buildOutlinedField(
                        label: l10n.foodTruckDateEndDateLabel,
                        hint: l10n.foodTruckDateEndDateHint,
                        controller: _endDateController,
                        readOnly: true,
                        onTap: _selectEndDate,
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 19.w,
                          color: const Color(0xFF9C9C9C),
                        ),
                      ),
                    ],
                    SizedBox(height: 20.h),
                    Center(
                      child: GestureDetector(
                        onTap: _toggleMultipleDays,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBEBEB),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            _isMultipleDays
                                ? l10n.foodTruckDateSingleDay
                                : l10n.foodTruckDateMultipleDays,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF676666),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          startDate: _startDate,
                          endDate: _isMultipleDays ? _endDate : null,
                          isSingleDay: !_isMultipleDays,
                        );
                        context.push(
                          AppRoutes.foodTruckContact,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckVendingDatePage extends StatefulWidget {
  const FoodTruckVendingDatePage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckVendingDatePage> createState() =>
      _FoodTruckVendingDatePageState();
}

class _FoodTruckVendingDatePageState extends State<FoodTruckVendingDatePage> {
  late DateTime? _startDate = widget.data.startDate;
  late DateTime? _endDate = widget.data.endDate;
  late TimeOfDay? _startTime = widget.data.startTime;
  late TimeOfDay? _endTime = widget.data.endTime;
  late bool _isSingleDay = widget.data.isSingleDay;

  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncControllers();
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  void _syncControllers() {
    final material = MaterialLocalizations.of(context);
    _startDateController.text = _startDate != null
        ? material.formatMediumDate(_startDate!)
        : '';
    _endDateController.text = _endDate != null
        ? material.formatMediumDate(_endDate!)
        : '';
    _startTimeController.text = _startTime != null
        ? material.formatTimeOfDay(_startTime!)
        : '';
    _endTimeController.text = _endTime != null
        ? material.formatTimeOfDay(_endTime!)
        : '';
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
      _syncControllers();
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (_startDate ?? DateTime.now()),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
      _syncControllers();
    }
  }

  Future<void> _selectStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
      _syncControllers();
    }
  }

  Future<void> _selectEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
      _syncControllers();
    }
  }

  void _toggleSingleDay() {
    setState(() {
      _isSingleDay = !_isSingleDay;
      if (_isSingleDay) {
        _endDate = null;
      }
    });
    _syncControllers();
  }

  Widget _buildDateField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 4.h),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: true,
                  onTap: onTap,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 11.475.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF9C9C9C),
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 11.475.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF9C9C9C),
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.calendar_today_outlined,
                size: 19.w,
                color: const Color(0xFF9C9C9C),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required VoidCallback onTap,
    double? width,
  }) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 4.h),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.388.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: true,
                  onTap: onTap,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 11.475.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF9C9C9C),
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 11.475.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF9C9C9C),
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.access_time,
                size: 19.w,
                color: const Color(0xFF9C9C9C),
              ),
            ],
          ),
        ),
      ],
    );

    if (width != null) {
      return SizedBox(width: width, child: content);
    }
    return content;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Date',
                            style: AppTypography.h2.copyWith(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 28.h),
                          Text(
                            "When's your event?",
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            "How often would you like food service at your location?",
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    _buildDateField(
                      label: 'Start Date',
                      hint: 'Select Start Date',
                      controller: _startDateController,
                      onTap: _selectStartDate,
                    ),
                    SizedBox(height: 33.h),
                    if (!_isSingleDay)
                      _buildDateField(
                        label: 'End Date',
                        hint: 'Select End Date',
                        controller: _endDateController,
                        onTap: _selectEndDate,
                      ),
                    if (!_isSingleDay) SizedBox(height: 33.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimeField(
                            label: 'Start Time',
                            hint: 'Start Time',
                            controller: _startTimeController,
                            onTap: _selectStartTime,
                          ),
                        ),
                        SizedBox(width: 11.w),
                        Expanded(
                          child: _buildTimeField(
                            label: 'End Time',
                            hint: 'End Time',
                            controller: _endTimeController,
                            onTap: _selectEndTime,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Center(
                      child: GestureDetector(
                        onTap: _toggleSingleDay,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBEBEB),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            'Single Day ?',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF676666),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          startDate: _startDate,
                          endDate: _isSingleDay ? null : _endDate,
                          startTime: _startTime,
                          endTime: _endTime,
                          isSingleDay: _isSingleDay,
                        );
                        context.push(
                          AppRoutes.foodTruckVendingLocation,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckLocationPage extends StatefulWidget {
  const FoodTruckLocationPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckLocationPage> createState() => _FoodTruckLocationPageState();
}

class _FoodTruckLocationPageState extends State<FoodTruckLocationPage> {
  late final TextEditingController _addressController = TextEditingController(
    text: widget.data.address ?? '',
  );
  late final TextEditingController _cityController = TextEditingController(
    text: widget.data.city ?? '',
  );
  late final TextEditingController _stateController = TextEditingController(
    text: widget.data.state ?? '',
  );
  late final TextEditingController _zipController = TextEditingController(
    text: widget.data.zipCode ?? '',
  );
  late final TextEditingController _countryController = TextEditingController(
    text: widget.data.country ?? '',
  );

  static const _states = <String>[
    'New York',
    'California',
    'Texas',
    'Florida',
    'Illinois',
  ];

  static const _countries = <String>[
    'United States',
    'Canada',
    'United Kingdom',
    'United Arab Emirates',
    'India',
  ];

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Widget _buildLocationField({
    required String label,
    required TextEditingController controller,
    required String hint,
    VoidCallback? onTap,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF686868),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 1.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: AppTextField(
            controller: controller,
            hintText: hint,
            fillColor: Colors.white,
            readOnly: readOnly,
            onTap: onTap,
            suffixIcon: suffixIcon,
            keyboardType: keyboardType,
          ),
        ),
      ],
    );
  }

  Future<void> _selectState(AppLocalizations l10n) async {
    final result = await showSelectionSheet(
      context,
      title: l10n.foodTruckLocationStateSheetTitle,
      options: _states,
    );
    if (result != null) {
      setState(() => _stateController.text = result);
    }
  }

  Future<void> _selectCountry(AppLocalizations l10n) async {
    final result = await showSelectionSheet(
      context,
      title: l10n.foodTruckLocationCountrySheetTitle,
      options: _countries,
    );
    if (result != null) {
      setState(() => _countryController.text = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckLocationTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.foodTruckLocationSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: const Color(0xFF6D6D6D),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 28.h),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: 24.h),
                        child: Column(
                          children: [
                            _buildLocationField(
                              label: l10n.foodTruckLocationAddressLabel,
                              controller: _addressController,
                              hint: l10n.foodTruckLocationAddressHint,
                            ),
                            SizedBox(height: 16.h),
                            _buildLocationField(
                              label: l10n.foodTruckLocationCityLabel,
                              controller: _cityController,
                              hint: l10n.foodTruckLocationCityHint,
                            ),
                            SizedBox(height: 16.h),
                            _buildLocationField(
                              label: l10n.foodTruckLocationStateLabel,
                              controller: _stateController,
                              hint: l10n.foodTruckLocationStateHint,
                              readOnly: true,
                              onTap: () => _selectState(l10n),
                              suffixIcon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20.w,
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 16.h),
                            _buildLocationField(
                              label: l10n.foodTruckLocationZipLabel,
                              controller: _zipController,
                              hint: l10n.foodTruckLocationZipHint,
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: 16.h),
                            _buildLocationField(
                              label: l10n.foodTruckLocationCountryLabel,
                              controller: _countryController,
                              hint: l10n.foodTruckLocationCountryHint,
                              readOnly: true,
                              onTap: () => _selectCountry(l10n),
                              suffixIcon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20.w,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          address: _addressController.text.trim(),
                          city: _cityController.text.trim(),
                          state: _stateController.text.trim(),
                          zipCode: _zipController.text.trim(),
                          country: _countryController.text.trim(),
                        );
                        context.push(AppRoutes.foodTruckBudget, extra: updated);
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.foodTruckLocationNextLabel,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckVendingLocationPage extends StatefulWidget {
  const FoodTruckVendingLocationPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckVendingLocationPage> createState() =>
      _FoodTruckVendingLocationPageState();
}

class _FoodTruckVendingLocationPageState
    extends State<FoodTruckVendingLocationPage> {
  late final TextEditingController _addressController = TextEditingController(
    text: widget.data.address ?? '',
  );
  late final TextEditingController _cityController = TextEditingController(
    text: widget.data.city ?? '',
  );
  late final TextEditingController _stateController = TextEditingController(
    text: widget.data.state ?? '',
  );
  late final TextEditingController _zipController = TextEditingController(
    text: widget.data.zipCode ?? '',
  );
  late final TextEditingController _countryController = TextEditingController(
    text: widget.data.country ?? '',
  );

  static const _states = <String>[
    'New York',
    'California',
    'Texas',
    'Florida',
    'Illinois',
  ];

  static const _countries = <String>[
    'United States',
    'Canada',
    'United Kingdom',
    'United Arab Emirates',
    'India',
  ];

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _selectState() async {
    final result = await showSelectionSheet(
      context,
      title: 'Select State',
      options: _states,
    );
    if (result != null) {
      setState(() => _stateController.text = result);
    }
  }

  Future<void> _selectCountry() async {
    final result = await showSelectionSheet(
      context,
      title: 'Select Country',
      options: _countries,
    );
    if (result != null) {
      setState(() => _countryController.text = result);
    }
  }

  Widget _buildLocationField({
    required String label,
    required TextEditingController controller,
    required String hint,
    VoidCallback? onTap,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF686868),
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.563.h),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: readOnly,
                  onTap: onTap,
                  keyboardType: keyboardType,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 11.475.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF9C9C9C),
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 11.475.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF9C9C9C),
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              if (suffixIcon != null) suffixIcon,
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Location',
                            style: AppTypography.h2.copyWith(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 28.h),
                          Text(
                            "Where is your event?",
                            style: AppTypography.h5.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Text(
                              "To find the perfect food truck, let us know where the event will take place. Not sure of the exact location? Just enter the city, state and zip code to get started.",
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF9C9C9C),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 33.h),
                    _buildLocationField(
                      label: 'Address',
                      controller: _addressController,
                      hint: 'Event Address',
                    ),
                    SizedBox(height: 10.h),
                    _buildLocationField(
                      label: 'City*',
                      controller: _cityController,
                      hint: 'Enter City',
                    ),
                    SizedBox(height: 10.h),
                    _buildLocationField(
                      label: 'State',
                      controller: _stateController,
                      hint: 'Select State',
                      readOnly: true,
                      onTap: _selectState,
                      suffixIcon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18.w,
                        color: const Color(0xFF9C9C9C),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    _buildLocationField(
                      label: 'Zip*',
                      controller: _zipController,
                      hint: 'Enter ZipCode',
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 10.h),
                    _buildLocationField(
                      label: 'Country*',
                      controller: _countryController,
                      hint: 'Select Country',
                      readOnly: true,
                      onTap: _selectCountry,
                      suffixIcon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18.w,
                        color: const Color(0xFF9C9C9C),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          address: _addressController.text.trim(),
                          city: _cityController.text.trim(),
                          state: _stateController.text.trim(),
                          zipCode: _zipController.text.trim(),
                          country: _countryController.text.trim(),
                        );
                        context.push(
                          AppRoutes.foodTruckVendingMinimumGuarantee,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: 'Submit',
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckVendingMinimumGuaranteePage extends StatefulWidget {
  const FoodTruckVendingMinimumGuaranteePage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckVendingMinimumGuaranteePage> createState() =>
      _FoodTruckVendingMinimumGuaranteePageState();
}

class _FoodTruckVendingMinimumGuaranteePageState
    extends State<FoodTruckVendingMinimumGuaranteePage> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.data.budgetAmount ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Minimum Guarantee',
                            style: AppTypography.h2.copyWith(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 28.h),
                          Text(
                            "What's your guaranteed sales minimum?",
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 33.h),
                    Center(
                      child: Container(
                        width: 346.w,
                        height: 52.595.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          border: Border(
                            bottom: BorderSide(
                              color: const Color(0xFF878787),
                              width: 2.w,
                            ),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 15.w,
                          vertical: 11.h,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.attach_money,
                              size: 24.w,
                              color: const Color(0xFF9C9C9C),
                            ),
                            SizedBox(width: 9.563.w),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                keyboardType: TextInputType.number,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.lightBlack,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Enter Amount Per Vendor',
                                  hintStyle: AppTypography.bodyMedium.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF9C9C9C),
                                  ),
                                  border: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 33.h),
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text(
                          "Minimum sales guarantees are standard for food trucks. Putting in a lower minimum will likely affect the quantity and quality of vendors who will want to participate in your event. So add more to your minimum to get the best range of food trucks who want to apply!",
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFABABAB),
                            height: 1.33,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: 260.h),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          budgetAmount: _controller.text.trim(),
                        );
                        context.push(
                          AppRoutes.foodTruckContact,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckBudgetPage extends StatefulWidget {
  const FoodTruckBudgetPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckBudgetPage> createState() => _FoodTruckBudgetPageState();
}

class _FoodTruckBudgetPageState extends State<FoodTruckBudgetPage> {
  late final TextEditingController _budgetController = TextEditingController(
    text: widget.data.budgetAmount ?? '',
  );

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckBudgetTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.foodTruckBudgetSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 28.h),
                    Text(
                      l10n.foodTruckBudgetAmountLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFF878787),
                            width: 1.w,
                          ),
                        ),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          Icon(
                            Icons.attach_money_rounded,
                            size: 24.w,
                            color: const Color(0xFF9C9C9C),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: TextField(
                              controller: _budgetController,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: l10n.foodTruckBudgetAmountHint,
                                hintStyle: AppTypography.bodyMedium.copyWith(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF9C9C9C),
                                ),
                              ),
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                color: AppColors.lightBlack,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          budgetAmount: _budgetController.text.trim(),
                        );
                        context.push(
                          AppRoutes.foodTruckContact,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.commonNext,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckContactPage extends StatefulWidget {
  const FoodTruckContactPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckContactPage> createState() => _FoodTruckContactPageState();
}

class _FoodTruckContactPageState extends State<FoodTruckContactPage> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.data.contactName ?? '',
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.data.contactEmail ?? '',
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.data.phoneNumber ?? '',
  );
  late bool _consentAccepted = widget.data.consentAccepted;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Widget _buildContactField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 0.w, bottom: 9.563.h),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF686868),
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: AppTextField(
            controller: controller,
            hintText: hint,
            fillColor: Colors.transparent,
            keyboardType: keyboardType,
            prefixIcon: prefixIcon,
            showBorder: false,
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.781.w, bottom: 9.563.h),
          child: Text(
            l10n.foodTruckContactPhoneLabel,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF686868),
            ),
          ),
        ),
        Container(
          height: 52.595.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.738.r),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 0.956.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: AppTextField(
            controller: _phoneController,
            hintText: l10n.foodTruckContactPhoneHint,
            fillColor: Colors.transparent,
            keyboardType: TextInputType.phone,
            showBorder: false,
            textColor: const Color(0xFF9C9C9C),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 19.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    // GestureDetector(
                    //   onTap: () => context.pop(),
                    //   child: Icon(
                    //     Icons.arrow_back_ios_new,
                    //     size: 18.w,
                    //     color: AppColors.lightBlack,
                    //   ),
                    // ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckContactTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 15.h),
                          Text(
                            l10n.foodTruckContactSubtitle,
                            style: AppTypography.h5.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.lightBlack,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildContactField(
                              label: l10n.foodTruckContactNameLabel,
                              controller: _nameController,
                              hint: l10n.foodTruckContactNameHint,
                            ),
                            SizedBox(height: 10.h),
                            _buildContactField(
                              label: l10n.foodTruckContactEmailLabel,
                              controller: _emailController,
                              hint: l10n.foodTruckContactEmailHint,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            SizedBox(height: 10.h),
                            _buildPhoneField(l10n),
                            SizedBox(height: 20.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _consentAccepted = !_consentAccepted,
                                  ),
                                  child: Container(
                                    width: 22.w,
                                    height: 22.w,
                                    decoration: BoxDecoration(
                                      color: _consentAccepted
                                          ? AppColors.brandRed
                                          : const Color(0xFFF0EFEF),
                                      border: Border.all(
                                        color: AppColors.brandRed,
                                        width: 1.w,
                                      ),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: _consentAccepted
                                        ? Icon(
                                            Icons.check,
                                            size: 16.w,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    l10n.foodTruckContactConsentText,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      fontStyle: FontStyle.italic,
                                      color: const Color(0xFFB2B2B2),
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () {
                        final updated = widget.data.copyWith(
                          contactName: _nameController.text.trim(),
                          contactEmail: _emailController.text.trim(),
                          phoneNumber: _phoneController.text.trim(),
                          consentAccepted: _consentAccepted,
                        );
                        context.push(
                          AppRoutes.foodTruckSuccess,
                          extra: updated,
                        );
                      },
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.foodTruckContactSubmitLabel,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckAddOnsPage extends StatefulWidget {
  const FoodTruckAddOnsPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  State<FoodTruckAddOnsPage> createState() => _FoodTruckAddOnsPageState();
}

class _FoodTruckAddOnsPageState extends State<FoodTruckAddOnsPage> {
  late FoodTruckAddOnSelection _selection =
      widget.data.selectedAddOn ?? FoodTruckAddOnSelection.hourlyStaff;
  late bool _includeInvoices = widget.data.includeInvoices;
  late bool _includeConsultation = widget.data.includeConsultation;

  void _handleNext(AppLocalizations l10n) {
    final updated = widget.data.copyWith(
      selectedAddOn: _selection,
      includeInvoices: _includeInvoices,
      includeConsultation: _includeConsultation,
    );
    context.push(AppRoutes.foodTruckSummary, extra: updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18.w,
                        color: AppColors.lightBlack,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.foodTruckAddOnsTitle,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightBlack,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.foodTruckAddOnsSubtitle,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15.sp,
                              color: const Color(0xFF6F6F6F),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 28.h),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: 24.h),
                        child: Column(
                          children: [
                            AddOnCard(
                              label: l10n.foodTruckAddOnsHourlyTitle,
                              description: l10n.foodTruckAddOnsHourlySubtitle,
                              isSelected:
                                  _selection ==
                                  FoodTruckAddOnSelection.hourlyStaff,
                              onTap: () => setState(
                                () => _selection =
                                    FoodTruckAddOnSelection.hourlyStaff,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            AddOnCard(
                              label: l10n.foodTruckAddOnsCustomTitle,
                              description: l10n.foodTruckAddOnsCustomSubtitle,
                              isSelected:
                                  _selection ==
                                  FoodTruckAddOnSelection.customPackage,
                              onTap: () => setState(
                                () => _selection =
                                    FoodTruckAddOnSelection.customPackage,
                              ),
                            ),
                            SizedBox(height: 32.h),
                            AddOnToggleTile(
                              title: l10n.foodTruckAddOnsInvoicesTitle,
                              subtitle: l10n.foodTruckAddOnsInvoicesSubtitle,
                              value: _includeInvoices,
                              onChanged: (value) {
                                setState(() => _includeInvoices = value);
                              },
                            ),
                            SizedBox(height: 16.h),
                            AddOnToggleTile(
                              title: l10n.foodTruckAddOnsConsultationTitle,
                              subtitle:
                                  l10n.foodTruckAddOnsConsultationSubtitle,
                              value: _includeConsultation,
                              onChanged: (value) {
                                setState(() => _includeConsultation = value);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    WizardNavigationButtons(
                      onBack: () => context.pop(),
                      onNext: () => _handleNext(l10n),
                      backLabel: l10n.commonBack,
                      nextLabel: l10n.foodTruckAddOnsContinue,
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTruckSummaryPage extends StatelessWidget {
  const FoodTruckSummaryPage({super.key, required this.data});

  final FoodTruckWizardData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    SizedBox(height: 48.h),
                    Container(
                      width: 120.w,
                      height: 120.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.brandRed.withOpacity(0.15),
                            AppColors.brandRed.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 68.w,
                          height: 68.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.brandRed,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 40.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Text(
                      l10n.foodTruckSummaryTitle,
                      style: AppTypography.h2.copyWith(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      l10n.foodTruckSummarySubtitle,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15.sp,
                        color: const Color(0xFF6F6F6F),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 32.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F3),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: const Color(0xFFFFD7DB),
                          width: 1.w,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SummaryRow(
                            label: l10n.foodTruckSummaryAddOnLabel,
                            value:
                                (data.selectedAddOn ??
                                        FoodTruckAddOnSelection.hourlyStaff) ==
                                    FoodTruckAddOnSelection.customPackage
                                ? l10n.foodTruckAddOnsCustomTitle
                                : l10n.foodTruckAddOnsHourlyTitle,
                          ),
                          SizedBox(height: 12.h),
                          SummaryRow(
                            label: l10n.foodTruckSummaryInvoicesLabel,
                            value: data.includeInvoices
                                ? l10n.commonYes
                                : l10n.commonNo,
                          ),
                          SizedBox(height: 12.h),
                          SummaryRow(
                            label: l10n.foodTruckSummaryConsultationLabel,
                            value: data.includeConsultation
                                ? l10n.commonYes
                                : l10n.commonNo,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandRed,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        onPressed: () {
                          context.go(AppRoutes.foodServices);
                        },
                        child: Text(
                          l10n.foodTruckSummaryPrimaryCta,
                          style: AppTypography.button.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
