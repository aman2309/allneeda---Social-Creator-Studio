import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/business_tag/domain/entities/business_tag.dart';
import 'package:mr_amani_customer_app/features/business_tag/domain/repositories/business_tag_repository.dart';
import 'package:mr_amani_customer_app/features/business_tag/domain/usecases/get_all_business_tags.dart';

/// Result returned when the user confirms business tag selection.
class TagBusinessSheetResult {
  const TagBusinessSheetResult({required this.selected});

  final List<BusinessTag> selected;

  String get displayLabel {
    if (selected.isEmpty) return '';
    final name = selected.first.name.trim();
    if (name.isEmpty) return '';
    return name.startsWith('@') ? name : '@$name';
  }
}

class TagBusinessBottomSheet extends StatefulWidget {
  const TagBusinessBottomSheet({
    super.key,
    this.initialSelectedIds = const <String>[],
  });
  final List<String> initialSelectedIds;

  static Future<TagBusinessSheetResult?> show(
    BuildContext context, {
    List<String> initialSelectedIds = const <String>[],
  }) {
    return showModalBottomSheet<TagBusinessSheetResult>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return TagBusinessBottomSheet(initialSelectedIds: initialSelectedIds);
      },
    );
  }

  @override
  State<TagBusinessBottomSheet> createState() => _TagBusinessBottomSheetState();
}

class _TagBusinessBottomSheetState extends State<TagBusinessBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final GetAllBusinessTags _getAllBusinessTags = sl<GetAllBusinessTags>();

  List<BusinessTag> _businesses = [];
  bool _isLoading = true;
  String? _errorMessage;

  final Set<String> _selectedPlaceIds = {};

  @override
  void initState() {
    super.initState();
    for (final id in widget.initialSelectedIds) {
      _selectedPlaceIds.add(id.toString());
    }
    // _selectedPlaceIds.addAll(widget.initialSelectedIds);

    _loadBusinessTags();
  }

  Future<void> _loadBusinessTags({String? search}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _getAllBusinessTags(
      GetAllBusinessTagsParams(
        page: 1,
        limit: 50,
        status: true,
        search: search,
      ),
    );

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.message ?? 'Failed to load businesses';
          _businesses = [];
        });
      },
      (response) {
        setState(() {
          _isLoading = false;
          _businesses = response.data;
        });
      },
    );
  }

  void _toggleSelection(BusinessTag tag) {
    final key = tag.googlePlaceId;

    if (key.trim().isEmpty) {
      AppSnackbar.showError('Unable to tag this business.', context: context);
      return;
    }

    final isAlreadySelected = _selectedPlaceIds.contains(key);

    if (isAlreadySelected) {
      _selectedPlaceIds.remove(key);

      Navigator.of(
        context,
      ).pop(const TagBusinessSheetResult(selected: <BusinessTag>[]));
    } else {
      _selectedPlaceIds
        ..clear()
        ..add(key);

      Navigator.of(
        context,
      ).pop(TagBusinessSheetResult(selected: <BusinessTag>[tag]));
    }
  }

  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) {
      return const Color(0xFFFF6B6B);
    }
    var value = hex.replaceFirst('#', '');
    if (value.length == 6) {
      value = 'FF$value';
    }
    final parsed = int.tryParse(value, radix: 16);
    if (parsed == null) return const Color(0xFFFF6B6B);
    return Color(parsed);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final query = _searchController.text.toLowerCase().trim();
    // final visibleTags = _businesses.where((tag) {
    //   if (query.isEmpty) return true;
    //   return tag.name.toLowerCase().contains(query) ||
    //       (tag.title?.toLowerCase().contains(query) ?? false) ||
    //       (tag.category?.toLowerCase().contains(query) ?? false);
    // }).toList();
    final visibleTags = _businesses;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    // Reserve space for header, search, and padding when keyboard is open.
    final maxListHeight = bottomInset > 0
        ? (screenHeight - bottomInset - 220.h).clamp(100.h, 500.h)
        : 500.h;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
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
                  onChanged: (value) {
                    _loadBusinessTags(search: value.trim());
                  },
                ),
                SizedBox(height: 20.h),
                if (_isLoading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.h),
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                else if (_errorMessage != null)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.h),
                    child: Column(
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.roboto(
                            fontSize: 14.sp,
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        TextButton(
                          onPressed: _loadBusinessTags,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (visibleTags.isEmpty)
                  // _buildNoResultsView()
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.h),
                    child: Text(
                      'No Data Found',
                      style: GoogleFonts.roboto(
                        fontSize: 14.sp,
                        color: Colors.white70,
                      ),
                    ),
                  )
                else if (visibleTags.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.h),
                    child: Text(
                      'No businesses available',
                      style: GoogleFonts.roboto(
                        fontSize: 14.sp,
                        color: Colors.white70,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxListHeight),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final tag = visibleTags[index];
                        final isSelected = _selectedPlaceIds.contains(
                          tag.googlePlaceId,
                        );
                        debugPrint(
                          "Index: $index | id: ${tag.id} | name: ${tag.name}",
                        );

                        debugPrint('--------------------------------------');
                        debugPrint('Index : $index');
                        debugPrint('Business : ${tag.name}');
                        debugPrint('id : ${tag.id}');
                        debugPrint('google_place_id : ${tag.googlePlaceId}');
                        debugPrint('Selected : $isSelected');
                        debugPrint('--------------------------------------');
                        return InkWell(
                          // onTap: () => _selectAndClose(tag),
                          onTap: () => _toggleSelection(tag),
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.green
                                    : Colors.transparent,
                              ),
                            ),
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
                                    color: _parseColor(tag.color),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12.r),
                                    child:
                                        tag.image != null &&
                                            tag.image!.isNotEmpty
                                        ? AppCachedNetworkImage(
                                            imageUrl: tag.image!,
                                            width: 44.w,
                                            height: 44.w,
                                            fit: BoxFit.cover,
                                          )
                                        : Center(
                                            child: Text(
                                              tag.name.isNotEmpty
                                                  ? tag.name[0].toUpperCase()
                                                  : '?',
                                              style: GoogleFonts.roboto(
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tag.name,
                                        style: GoogleFonts.roboto(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                          letterSpacing: 0.16,
                                        ),
                                      ),
                                      if ((tag.category ?? '')
                                          .trim()
                                          .isNotEmpty)
                                        Text(
                                          tag.category!,
                                          style: GoogleFonts.roboto(
                                            fontSize: 12.sp,
                                            color: Colors.white70,
                                            letterSpacing: 0.1,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                // Icon(
                                //   Icons.chevron_right,
                                //   color: Colors.white.withValues(alpha: 0.5),
                                //   size: 22.w,
                                // ),
                                isSelected
                                    ? Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 22.w,
                                      )
                                    : Icon(
                                        Icons.chevron_right,
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
                                        ),
                                        size: 22.w,
                                      ),
                              ],
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, __) => SizedBox(height: 10.h),
                      itemCount: visibleTags.length,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
