import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/food/data/models/create_catering_event_request.dart';
import 'package:mr_amani_customer_app/features/food/presentation/providers/catering_event_provider.dart';
import 'package:provider/provider.dart';

/// Page that gathers event details for catering requests.
class FoodEventDetailsPage extends StatefulWidget {
  const FoodEventDetailsPage({super.key});

  @override
  State<FoodEventDetailsPage> createState() => _FoodEventDetailsPageState();
}

class _FoodEventDetailsPageState extends State<FoodEventDetailsPage> {
  final TextEditingController _eventTypeController = TextEditingController();
  final TextEditingController _eventDateController = TextEditingController();
  final TextEditingController _deliveryDateController = TextEditingController();
  final TextEditingController _deliveryTimeController = TextEditingController();
  final TextEditingController _guestCountController = TextEditingController();
  final TextEditingController _cuisineController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  final GlobalKey _cuisineFieldKey = GlobalKey();
  final Set<String> _selectedCuisines = <String>{};
  OverlayEntry? _cuisineDropdownOverlay;

  static const List<String> _cuisineOptions = [
    'South Indian',
    'North Indian',
    'Chinese',
    'Jain / Veg Only',
    'Continental',
    'Custom',
  ];

  @override
  void dispose() {
    _closeCuisineDropdown();
    _eventTypeController.dispose();
    _eventDateController.dispose();
    _deliveryDateController.dispose();
    _deliveryTimeController.dispose();
    _guestCountController.dispose();
    _cuisineController.dispose();
    _budgetController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _closeCuisineDropdown() {
    _cuisineDropdownOverlay?.remove();
    _cuisineDropdownOverlay = null;
  }

  Future<void> _pickEventDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      final formatted = _formatDateTime(pickedDate, pickedTime);
      setState(() {
        _eventDateController.text = formatted;
      });
    }
  }

  Future<void> _pickDeliveryDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      setState(() {
        _deliveryDateController.text = _formatDate(pickedDate);
      });
    }
  }

  Future<void> _pickDeliveryTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      final now = DateTime.now();
      final dateTime = DateTime(
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      setState(() {
        _deliveryTimeController.text = _formatTime(dateTime);
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(DateTime dateTime) {
    final timeOfDay = TimeOfDay.fromDateTime(dateTime);
    final period = timeOfDay.period == DayPeriod.am ? 'AM' : 'PM';
    final hour = timeOfDay.hourOfPeriod == 0 ? 12 : timeOfDay.hourOfPeriod;
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  String _formatDateTime(DateTime date, TimeOfDay? time) {
    if (time == null) {
      return _formatDate(date);
    }
    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    return '${_formatDate(date)} · ${_formatTime(dateTime)}';
  }

  /// Parse date string (DD/MM/YYYY) to DateTime
  DateTime? _parseDate(String dateStr) {
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (e) {
      // Invalid date format
    }
    return null;
  }

  /// Parse time string (HH:mm AM/PM) to TimeOfDay
  TimeOfDay? _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(' ');
      if (parts.length == 2) {
        final timeParts = parts[0].split(':');
        if (timeParts.length == 2) {
          var hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          final period = parts[1].toUpperCase();
          if (period == 'PM' && hour != 12) {
            hour += 12;
          } else if (period == 'AM' && hour == 12) {
            hour = 0;
          }
          return TimeOfDay(hour: hour, minute: minute);
        }
      }
    } catch (e) {
      // Invalid time format
    }
    return null;
  }

  /// Convert DateTime to ISO 8601 string
  String _toIso8601(DateTime dateTime) {
    return dateTime.toUtc().toIso8601String();
  }

  /// Convert date to YYYY-MM-DD format
  String _toApiDateFormat(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Convert TimeOfDay to HH:mm format
  String _toApiTimeFormat(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  /// Validate and submit the form
  Future<void> _submitForm() async {
    // Validate required fields
    if (_eventTypeController.text.isEmpty) {
      _showError('Please select an event type');
      return;
    }
    if (_eventDateController.text.isEmpty) {
      _showError('Please select event date and time');
      return;
    }
    if (_deliveryDateController.text.isEmpty) {
      _showError('Please select delivery date');
      return;
    }
    if (_deliveryTimeController.text.isEmpty) {
      _showError('Please select delivery time');
      return;
    }
    if (_guestCountController.text.isEmpty) {
      _showError('Please enter number of guests');
      return;
    }
    if (_selectedCuisines.isEmpty) {
      _showError('Please select at least one cuisine preference');
      return;
    }
    if (_budgetController.text.isEmpty) {
      _showError('Please enter budget per person');
      return;
    }

    // Parse dates and times
    final eventDateStr = _eventDateController.text;
    final eventDateParts = eventDateStr.split(' · ');
    if (eventDateParts.length != 2) {
      _showError('Invalid event date format');
      return;
    }

    final eventDate = _parseDate(eventDateParts[0]);
    final eventTime = _parseTime(eventDateParts[1]);
    if (eventDate == null || eventTime == null) {
      _showError('Invalid event date or time format');
      return;
    }

    final deliveryDate = _parseDate(_deliveryDateController.text);
    final deliveryTime = _parseTime(_deliveryTimeController.text);
    if (deliveryDate == null || deliveryTime == null) {
      _showError('Invalid delivery date or time format');
      return;
    }

    // Build event DateTime
    final eventDateTime = DateTime(
      eventDate.year,
      eventDate.month,
      eventDate.day,
      eventTime.hour,
      eventTime.minute,
    );

    // Get user profile
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final userProfile = profileProvider.userProfile;
    if (userProfile == null) {
      _showError('User profile not available. Please try again.');
      return;
    }

    // Get catering event provider
    final cateringEventProvider = Provider.of<CateringEventProvider>(
      context,
      listen: false,
    );

    // Build cuisine selection list
    final cuisineSelection = _cuisineOptions.map((cuisine) {
      return {'type': cuisine, 'status': _selectedCuisines.contains(cuisine)};
    }).toList();

    // Build days array
    final days = [
      {
        'Day': _getDayName(eventDate.weekday),
        'StartDate': _toApiDateFormat(eventDate),
        'EndDate': _toApiDateFormat(eventDate),
        'StartTime': _toApiTimeFormat(eventTime),
        'EndTime': _toApiTimeFormat(
          TimeOfDay(hour: (eventTime.hour + 5) % 24, minute: eventTime.minute),
        ),
      },
    ];

    // Create request
    final request = CreateCateringEventRequest(
      cateringEventtypeId: 1, // Default to 1, can be made dynamic later
      eventName: _eventTypeController.text,
      userName: '${userProfile.firstName} ${userProfile.lastName}',
      address: userProfile.address ?? '',
      dateTime: _toIso8601(eventDateTime),
      deliveryDate: _toApiDateFormat(deliveryDate),
      deliveryTime: _toApiTimeFormat(deliveryTime),
      numberOfGuests: int.parse(_guestCountController.text),
      cuisinePreference: _selectedCuisines.join(', '),
      budgetPerPerson: double.parse(_budgetController.text),
      specialInstructions: _instructionsController.text.isEmpty
          ? null
          : _instructionsController.text,
      eventMode: 'Catering',
      receive: 'Delivery',
      cuisineSelection: cuisineSelection,
      days: days,
      mobile: userProfile.phoneNo,
      email: userProfile.email,
      isAgree: true,
    );

    // Show loading
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: ThemedLoader()),
    );

    // Submit
    final success = await cateringEventProvider.createCateringEvent(request);

    // Hide loading
    if (!mounted) return;
    Navigator.of(context).pop();

    if (success) {
      // Show success message and pop
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event created successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      // Error is already shown via snackbar by error interceptor
      // But we can show a fallback if needed
      final error = cateringEventProvider.error;
      if (error != null && error.isNotEmpty) {
        _showError(error);
      }
    }
  }

  String _getDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _updateCuisineText() {
    if (_selectedCuisines.isEmpty) {
      _cuisineController.clear();
    } else {
      _cuisineController.text = _selectedCuisines.join(', ');
    }
  }

  void _showCuisineDropdown() {
    if (_cuisineDropdownOverlay != null) {
      _closeCuisineDropdown();
      return;
    }

    final RenderBox? renderBox =
        _cuisineFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final Offset position = renderBox.localToGlobal(Offset.zero);
    final Size size = renderBox.size;
    final double dropdownWidth = size.width;
    final double leftPosition = position.dx;
    final double topPosition = position.dy + size.height + 4.h;

    _cuisineDropdownOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeCuisineDropdown,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            left: leftPosition,
            top: topPosition,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: dropdownWidth,
                constraints: BoxConstraints(maxHeight: 300.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _cuisineOptions.map((cuisine) {
                    final isSelected = _selectedCuisines.contains(cuisine);
                    return _CuisineDropdownItem(
                      cuisine: cuisine,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedCuisines.remove(cuisine);
                          } else {
                            _selectedCuisines.add(cuisine);
                          }
                          _updateCuisineText();
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_cuisineDropdownOverlay!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and title
            Padding(
              padding: EdgeInsets.fromLTRB(28.w, 24.h, 28.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.lightBlack,
                      size: 24.w,
                    ),
                  ),
                  SizedBox(width: 20.w),
                  Expanded(
                    child: Text(
                      l10n.foodEventDetailsTitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF303030),
                        height: 1.3,
                      ),
                    ),
                  ),
                  SizedBox(width: 44.w),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            // Subtitle
            Text(
              l10n.foodEventDetailsSubtitle,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontStyle: FontStyle.italic,
                color: const Color(0xFFA7A7A7),
                height: 1.86,
              ),
            ),
            SizedBox(height: 16.h),
            // Form fields
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 19.5.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10.h),
                    // Event Type
                    _SectionLabel(text: l10n.foodEventDetailsEventTypeLabel),
                    SizedBox(height: 3.h),
                    AppTextField(
                      controller: _eventTypeController,
                      hintText: l10n.foodEventDetailsEventTypeHint,
                      readOnly: true,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      suffixIcon: Icon(
                        Icons.unfold_more,
                        size: 20.w,
                        color: AppColors.lightBlack,
                      ),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 3.h),
                    _HintText(text: l10n.foodEventDetailsEventTypeHelp),
                    SizedBox(height: 10.h),
                    // Date & Time
                    _SectionLabel(text: l10n.foodEventDetailsDateTimeLabel),
                    SizedBox(height: 4.h),
                    AppTextField(
                      controller: _eventDateController,
                      hintText: l10n.foodEventDetailsDateTimeHint,
                      readOnly: true,
                      onTap: _pickEventDate,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      suffixIcon: Icon(
                        Icons.calendar_today,
                        size: 19.w,
                        color: AppColors.brandRed,
                      ),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 10.h),
                    // Delivery Date
                    _SectionLabel(text: l10n.foodEventDetailsDeliveryDateLabel),
                    SizedBox(height: 4.h),
                    AppTextField(
                      controller: _deliveryDateController,
                      hintText: l10n.foodEventDetailsDeliveryDateHint,
                      readOnly: true,
                      onTap: _pickDeliveryDate,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      suffixIcon: Icon(
                        Icons.calendar_today,
                        size: 19.w,
                        color: AppColors.brandRed,
                      ),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 10.h),
                    // Delivery Time
                    _SectionLabel(text: l10n.foodEventDetailsDeliveryTimeLabel),
                    SizedBox(height: 4.h),
                    AppTextField(
                      controller: _deliveryTimeController,
                      hintText: l10n.foodEventDetailsDeliveryTimeHint,
                      readOnly: true,
                      onTap: _pickDeliveryTime,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      suffixIcon: Icon(
                        Icons.access_time_filled,
                        size: 19.w,
                        color: AppColors.lightBlack,
                      ),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 10.h),
                    // Number of Guests
                    _SectionLabel(text: l10n.foodEventDetailsGuestLabel),
                    SizedBox(height: 9.5.h),
                    AppTextField(
                      controller: _guestCountController,
                      hintText: l10n.foodEventDetailsGuestHint,
                      keyboardType: TextInputType.number,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 3.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _HintText(text: l10n.foodEventDetailsGuestHelp),
                    ),
                    SizedBox(height: 10.h),
                    // Cuisine Preference
                    _SectionLabel(text: l10n.foodEventDetailsCuisineLabel),
                    SizedBox(height: 9.5.h),
                    AppTextField(
                      key: _cuisineFieldKey,
                      controller: _cuisineController,
                      hintText: l10n.foodEventDetailsCuisineHint,
                      readOnly: true,
                      onTap: _showCuisineDropdown,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      suffixIcon: Icon(
                        Icons.unfold_more,
                        size: 24.w,
                        color: AppColors.lightBlack,
                      ),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 10.h),
                    // Budget per Person
                    _SectionLabel(text: l10n.foodEventDetailsBudgetLabel),
                    SizedBox(height: 9.5.h),
                    AppTextField(
                      controller: _budgetController,
                      hintText: l10n.foodEventDetailsBudgetHint,
                      keyboardType: TextInputType.number,
                      height: 53.h,
                      borderColor: const Color(0xFFE2E2E2),
                      borderRadius: BorderRadius.circular(6.r),
                      textColor: const Color(0xFF9C9C9C),
                    ),
                    SizedBox(height: 10.h),
                    // Special Instructions
                    _SectionLabel(text: l10n.foodEventDetailsInstructionsLabel),
                    SizedBox(height: 9.5.h),
                    Container(
                      height: 98.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: const Color(0xFFE2E2E2),
                          width: 1.w,
                        ),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: TextField(
                        controller: _instructionsController,
                        maxLines: null,
                        expands: true,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF9C9C9C),
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.foodEventDetailsInstructionsHint,
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF9C9C9C),
                          ),
                          contentPadding: EdgeInsets.fromLTRB(
                            13.w,
                            9.h,
                            13.w,
                            9.h,
                          ),
                          border: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Note
                    Text(
                      l10n.foodEventDetailsNote,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF303030),
                        height: 1.47,
                      ),
                    ),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
            ),
            // Continue Button
            Padding(
              padding: EdgeInsets.fromLTRB(19.5.w, 10.h, 19.5.w, 20.h),
              child: SizedBox(
                height: 55.h,
                width: 345.w,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: () {
                    _submitForm();
                  },
                  child: Text(
                    l10n.foodEventDetailsContinue,
                    style: GoogleFonts.poppins(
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
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.8.w, vertical: 4.h),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF303030),
          height: 1.43,
        ),
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 0),
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: GoogleFonts.poppins(
          fontSize: 10.sp,
          fontWeight: FontWeight.w300,
          fontStyle: FontStyle.italic,
          color: const Color(0xFF5D5D5D),
          height: 1.91,
        ),
      ),
    );
  }
}

class _CuisineDropdownItem extends StatelessWidget {
  const _CuisineDropdownItem({
    required this.cuisine,
    required this.isSelected,
    required this.onTap,
  });

  final String cuisine;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        child: Row(
          children: [
            Container(
              width: 14.w,
              height: 14.w,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brandRed
                    : const Color(0xFFFFFBFB),
                border: Border.all(color: AppColors.brandRed, width: 1.w),
                borderRadius: BorderRadius.circular(2.r),
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 9.33.w, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 10.w),
            Text(
              cuisine,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black,
                height: 1.47,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
