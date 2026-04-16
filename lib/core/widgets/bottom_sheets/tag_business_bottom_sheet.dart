import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';

class TagBusinessBottomSheet extends StatefulWidget {
  const TagBusinessBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return const TagBusinessBottomSheet();
      },
    );
  }

  @override
  State<TagBusinessBottomSheet> createState() => _TagBusinessBottomSheetState();
}

class _TagBusinessBottomSheetState extends State<TagBusinessBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  static const List<_BusinessItem> _businesses = [
    _BusinessItem(
      name: 'Dominos',
      imagePath: 'assets/images/social/tag_business_pizza.png',
    ),
    _BusinessItem(
      name: 'Pizza Hut',
      imagePath: 'assets/images/social/tag_business_veggie_burger.png',
    ),
    _BusinessItem(
      name: 'Papa John’s',
      imagePath: 'assets/images/social/tag_business_sushi.png',
    ),
    _BusinessItem(
      name: 'Marco’s Pizza',
      imagePath: 'assets/images/social/tag_business_momos.png',
    ),
    _BusinessItem(
      name: 'Burger King',
      imagePath: 'assets/images/social/tag_business_pasta.png',
    ),
    _BusinessItem(
      name: 'McDonald’s',
      imagePath: 'assets/images/social/tag_business_ramen.png',
    ),
    _BusinessItem(
      name: 'Wendy’s',
      imagePath: 'assets/images/social/tag_business_dosa.png',
    ),
    _BusinessItem(
      name: 'Shake Shack',
      imagePath: 'assets/images/social/tag_business_pudding.png',
    ),
    _BusinessItem(
      name: 'Smashburger',
      imagePath: 'assets/images/social/tag_business_cake.png',
    ),
    _BusinessItem(
      name: 'Whataburger',
      imagePath: 'assets/images/social/tag_business_ice_cream.png',
    ),
    _BusinessItem(
      name: 'Johnny Rockets',
      imagePath: 'assets/images/social/tag_business_milk_shake.png',
    ),
  ];

  final Set<int> _selectedIndices = <int>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final List<int> visibleIndices =
        List<int>.generate(_businesses.length, (index) => index).where((index) {
          if (query.isEmpty) {
            return true;
          }
          return _businesses[index].name.toLowerCase().contains(query);
        }).toList();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 16.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF9B9B9B),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  SizedBox(width: 37.w),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Tag Business',
                        style: GoogleFonts.lato(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 37.w,
                      height: 37.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF353536),
                        borderRadius: BorderRadius.circular(1000.r),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/social/tag_business_close.svg',
                          width: 16.w,
                          height: 16.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              AppTextField(
                controller: _searchController,
                hintText: 'Search',
                prefix: Padding(
                  padding: EdgeInsets.only(left: 12.w, right: 4.w),
                  child: SvgPicture.asset(
                    'assets/icons/social/tag_business_search.svg',
                    width: 20.w,
                    height: 20.w,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                    fit: BoxFit.contain,
                  ),
                ),
                fillColor: const Color(0xFF353536),
                borderColor: Colors.transparent,
                focusedBorderColor: Colors.transparent,
                textColor: Colors.white,
                onChanged: (_) {
                  setState(() {});
                },
              ),
              SizedBox(height: 20.h),
              if (visibleIndices.isEmpty && query.isNotEmpty)
                _buildNoResultsView(query)
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 500.h),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      final originalIndex = visibleIndices[index];
                      final business = _businesses[originalIndex];
                      final name = business.name;
                      final isSelected = _selectedIndices.contains(
                        originalIndex,
                      );

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedIndices.remove(originalIndex);
                            } else {
                              _selectedIndices.add(originalIndex);
                            }
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 4.h,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44.w,
                                height: 44.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Image.asset(
                                    business.imagePath,
                                    width: 44.w,
                                    height: 44.w,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              width: 44.w,
                                              height: 44.w,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                gradient: const LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  colors: [
                                                    Color(0xFFFF6B6B),
                                                    Color(0xFFFF9557),
                                                  ],
                                                ),
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Text(
                                  name,
                                  style: GoogleFonts.roboto(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                    letterSpacing: 0.16,
                                  ),
                                ),
                              ),
                              SvgPicture.asset(
                                'assets/icons/social/tag_business_check.svg',
                                width: 24.w,
                                height: 24.w,
                                colorFilter: ColorFilter.mode(
                                  Colors.white.withOpacity(
                                    isSelected ? 1.0 : 0.4,
                                  ),
                                  BlendMode.srcIn,
                                ),
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: Colors.white.withOpacity(
                                        isSelected ? 1.0 : 0.4,
                                      ),
                                      size: 22.w,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemCount: visibleIndices.length,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoResultsView(String query) {
    final searchText = _searchController.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 8.h),
        SizedBox(
          width: 334.w,
          child: Text(
            "Sorry, but '$searchText' is not yet registered on the Allneeda app.",
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
              letterSpacing: 0.12,
              height: 1.4,
            ),
          ),
        ),
        SizedBox(height: 20.h),
        GestureDetector(
          onTap: () {
            // TODO: Implement Google Search functionality
          },
          child: Container(
            width: 181.w,
            height: 44.h,
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
              ),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/social/tag_business_google.png',
                  width: 26.w,
                  height: 26.w,
                  errorBuilder: (context, error, stackTrace) =>
                      SizedBox(width: 26.w, height: 26.w),
                ),
                SizedBox(width: 10.w),
                Text(
                  'Try Google Search',
                  style: GoogleFonts.roboto(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BusinessItem {
  const _BusinessItem({required this.name, required this.imagePath});

  final String name;
  final String imagePath;
}
