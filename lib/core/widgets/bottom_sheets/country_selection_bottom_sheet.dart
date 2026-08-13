import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ip_country_lookup/ip_country_lookup.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_typography.dart';

/// Country data model
class Country {
  const Country({
    required this.name,
    required this.code,
    required this.flagAsset,
  });

  final String name;
  final String code;
  final String flagAsset;
}

/// Sort mode for country list
enum CountrySortMode {
  alpha, // A-Z by country name
  number, // 1-9 by dial code
}

/// Bottom sheet for country selection
class CountrySelectionBottomSheet extends StatefulWidget {
  const CountrySelectionBottomSheet({
    super.key,
    required this.selectedCountryCode,
    this.useLightTheme = false,
  });

  final String selectedCountryCode;
  final bool useLightTheme;

  static Future<Country?> show(
    BuildContext context, {
    required String selectedCountryCode,
    bool useLightTheme = false,
  }) {
    return showModalBottomSheet<Country>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CountrySelectionBottomSheet(
        selectedCountryCode: selectedCountryCode,
        // useLightTheme: useLightTheme,
        useLightTheme: false,
      ),
    );
  }

  @override
  State<CountrySelectionBottomSheet> createState() =>
      _CountrySelectionBottomSheetState();

  static final List<Country> _countriesUnsorted = [
    const Country(
      name: 'United States',
      code: '+1',
      flagAsset: 'assets/icons/flag_us.svg',
    ),
    const Country(
      name: 'India',
      code: '+91',
      flagAsset: 'assets/icons/flag_india.svg',
    ),
    const Country(
      name: 'South Africa',
      code: '+27',
      flagAsset: 'assets/icons/flag_south_africa.svg',
    ),
    const Country(
      name: 'United Kingdom',
      code: '+44',
      flagAsset: 'assets/icons/flag_uk.svg',
    ),
    const Country(
      name: 'Afghanistan',
      code: '+93',
      flagAsset: 'assets/icons/flag_afghanistan.svg',
    ),
    const Country(
      name: 'Bangladesh',
      code: '+880',
      flagAsset: 'assets/icons/flag_bangladesh.svg',
    ),
    const Country(
      name: 'Japan',
      code: '+81',
      flagAsset: 'assets/icons/flag_japan.svg',
    ),
    const Country(
      name: 'Hong Kong',
      code: '+852',
      flagAsset: 'assets/icons/flag_hong_kong.svg',
    ),
    const Country(
      name: 'China',
      code: '+86',
      flagAsset: 'assets/icons/flag_china.svg',
    ),
    const Country(
      name: 'Sri Lanka',
      code: '+94',
      flagAsset: 'assets/icons/flag_sri_lanka.svg',
    ),
    const Country(
      name: 'Brazil',
      code: '+55',
      flagAsset: 'assets/icons/flag_brazil.svg',
    ),
    const Country(
      name: 'Malaysia',
      code: '+62',
      flagAsset: 'assets/icons/flag_malaysia.svg',
    ),
    const Country(
      name: 'Nepal',
      code: '+977',
      flagAsset: 'assets/icons/flag_nepal.svg',
    ),
  ];

  /// Countries sorted by mode (alpha = A-Z by name, number = by dial code)
  static List<Country> getCountries(CountrySortMode mode) {
    final list = List<Country>.from(_countriesUnsorted);
    if (mode == CountrySortMode.alpha) {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else {
      list.sort((a, b) {
        final numA =
            int.tryParse(a.code.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        final numB =
            int.tryParse(b.code.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return numA.compareTo(numB);
      });
    }
    return list;
  }

  /// ISO country code to phone code mapping (for IP-based default)
  static const Map<String, String> _isoToPhoneCode = {
    'US': '+1',
    'IN': '+91',
    'ZA': '+27',
    'GB': '+44',
    'UK': '+44',
    'AF': '+93',
    'BD': '+880',
    'JP': '+81',
    'HK': '+852',
    'CN': '+86',
    'LK': '+94',
    'BR': '+55',
    'MY': '+62',
    'ID': '+62',
    'NP': '+977',
  };

  /// Get default country phone code from user's IP location.
  /// Returns null if lookup fails or country not in our list.
  static Future<String?> getDefaultCountryCodeFromIp() async {
    try {
      final hasLocation = await PermissionHelper.instance
          .isLocationPermissionAllowed();
      if (!hasLocation) return null;

      final countryData = await IpCountryLookup().getIpLocationData();
      final isoCode = countryData.country_code?.toUpperCase();
      if (isoCode != null && _isoToPhoneCode.containsKey(isoCode)) {
        return _isoToPhoneCode[isoCode];
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Find a country by its code
  static Country? findCountryByCode(String countryCode) {
    try {
      return _countriesUnsorted.firstWhere(
        (country) => country.code == countryCode,
      );
    } catch (e) {
      return null;
    }
  }
}

class _CountrySelectionBottomSheetState
    extends State<CountrySelectionBottomSheet> {
  CountrySortMode _sortMode = CountrySortMode.alpha;

  @override
  Widget build(BuildContext context) {
    final useLightTheme = widget.useLightTheme;
    final selectedCountryCode = widget.selectedCountryCode;
    final countries = CountrySelectionBottomSheet.getCountries(_sortMode);

    return Container(
      decoration: BoxDecoration(
        color: useLightTheme ? Colors.white : const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 14.h),
            _HeaderSection(
              onClose: () => Navigator.of(context).pop(),
              useLightTheme: useLightTheme,
            ),
            SizedBox(height: 12.h),
            _SortToggle(
              sortMode: _sortMode,
              useLightTheme: useLightTheme,
              onChanged: (mode) => setState(() => _sortMode = mode),
            ),
            SizedBox(height: 12.h),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 595.h),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  final isSelected = country.code == selectedCountryCode;
                  return _CountryItem(
                    country: country,
                    isSelected: isSelected,
                    useLightTheme: useLightTheme,
                    onTap: () => Navigator.of(context).pop(country),
                  );
                },
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class _SortToggle extends StatelessWidget {
  const _SortToggle({
    required this.sortMode,
    required this.useLightTheme,
    required this.onChanged,
  });

  final CountrySortMode sortMode;
  final bool useLightTheme;
  final ValueChanged<CountrySortMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final textColor = useLightTheme ? Colors.black87 : Colors.white70;
    final selectedBg = useLightTheme
        ? AppColors.brandRed.withValues(alpha: 0.15)
        : AppColors.dashboardPink.withValues(alpha: 0.2);
    final selectedColor = useLightTheme
        ? AppColors.brandRed
        : AppColors.dashboardPink;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(CountrySortMode.alpha),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: sortMode == CountrySortMode.alpha ? selectedBg : null,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: sortMode == CountrySortMode.alpha
                        ? selectedColor
                        : (useLightTheme
                              ? Colors.grey.shade300
                              : Colors.white24),
                    width: 1,
                  ),
                ),
                child: Text(
                  'A-Z',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: sortMode == CountrySortMode.alpha
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: sortMode == CountrySortMode.alpha
                        ? selectedColor
                        : textColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(CountrySortMode.number),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: sortMode == CountrySortMode.number ? selectedBg : null,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: sortMode == CountrySortMode.number
                        ? selectedColor
                        : (useLightTheme
                              ? Colors.grey.shade300
                              : Colors.white24),
                    width: 1,
                  ),
                ),
                child: Text(
                  '1-9',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: sortMode == CountrySortMode.number
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: sortMode == CountrySortMode.number
                        ? selectedColor
                        : textColor,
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

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.onClose, required this.useLightTheme});

  final VoidCallback onClose;
  final bool useLightTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              'Choose a country',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w500,
                color: useLightTheme ? Colors.black : Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: useLightTheme
                    ? const Color(0xFFF5F5F5)
                    : const Color(0xFF38383A),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 14.w,
                color: useLightTheme ? Colors.black : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryItem extends StatelessWidget {
  const _CountryItem({
    required this.country,
    required this.isSelected,
    required this.useLightTheme,
    required this.onTap,
  });

  final Country country;
  final bool isSelected;
  final bool useLightTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _FlagWidget(flagAsset: country.flagAsset),
                SizedBox(width: 11.w),
                _CountryNameText(
                  name: country.name,
                  isSelected: isSelected,
                  useLightTheme: useLightTheme,
                ),
              ],
            ),
            Text(
              country.code,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: useLightTheme
                    ? Colors.black.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlagWidget extends StatelessWidget {
  const _FlagWidget({required this.flagAsset});

  final String flagAsset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24.w,
      height: 18.h,
      child: SvgPicture.asset(
        flagAsset,
        fit: BoxFit.cover,
        width: 24.w,
        height: 18.h,
      ),
    );
  }
}

class _CountryNameText extends StatelessWidget {
  const _CountryNameText({
    required this.name,
    required this.isSelected,
    required this.useLightTheme,
  });

  final String name;
  final bool isSelected;
  final bool useLightTheme;

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      if (useLightTheme) {
        return Text(
          name,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.brandRed,
          ),
        );
      } else {
        return ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ).createShader(bounds),
          child: Text(
            name,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        );
      }
    }

    return Text(
      name,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: useLightTheme ? Colors.black : Colors.white,
      ),
    );
  }
}
