import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/ar_objects_bottom_sheet.dart'
    show ArObjectItem;

/// Filter item that can be either an effect or AR object
class FilterItem {
  const FilterItem({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.type,
    this.backgroundColor,
    this.arObjectUrl,
  });

  final String id;
  final String name;
  final String imagePath;
  final FilterType type;
  final Color? backgroundColor;
  final String? arObjectUrl; // For AR objects

  static FilterItem fromEffect(EffectItem effect) {
    return FilterItem(
      id: effect.id,
      name: effect.name,
      imagePath: effect.imagePath,
      type: FilterType.effect,
      backgroundColor: effect.backgroundColor,
    );
  }

  static FilterItem fromArObject(ArObjectItem arObject) {
    return FilterItem(
      id: arObject.id,
      name: arObject.name,
      imagePath: arObject.image,
      type: FilterType.arObject,
      arObjectUrl: arObject.objectUrl,
    );
  }
}

enum FilterType { effect, arObject }

/// Horizontal scrollable filter row showing all effects and AR objects
class SocialFilterRow extends StatelessWidget {
  const SocialFilterRow({
    super.key,
    required this.filters,
    required this.selectedFilterId,
    required this.onFilterTap,
  });

  final List<FilterItem> filters;
  final String? selectedFilterId;
  final ValueChanged<FilterItem> onFilterTap;

  @override
  Widget build(BuildContext context) {
    if (filters.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 80.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: filters.length,
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilterId == filter.id;

          return GestureDetector(
            onTap: () => onFilterTap(filter),
            child: Container(
              width: 70.w,
              height: 70.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFFF467E)
                      : Colors.white.withValues(alpha: 0.6),
                  width: 2.w,
                ),
              ),
              child: ClipOval(
                child: Builder(
                  builder: (context) {
                    if (filter.imagePath.isEmpty) {
                      return Container(
                        color:
                            filter.backgroundColor ?? const Color(0xFF2A2A2A),
                        child: Icon(
                          filter.type == FilterType.arObject
                              ? Icons.view_in_ar
                              : Icons.auto_awesome,
                          color: Colors.white,
                          size: 28.w,
                        ),
                      );
                    }

                    if (filter.imagePath.startsWith('http')) {
                      return Image.network(
                        filter.imagePath,
                        width: 70.w,
                        height: 70.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color:
                              filter.backgroundColor ?? const Color(0xFF2A2A2A),
                          child: Icon(
                            filter.type == FilterType.arObject
                                ? Icons.view_in_ar
                                : Icons.auto_awesome,
                            color: Colors.white,
                            size: 28.w,
                          ),
                        ),
                      );
                    }

                    return Image.asset(
                      filter.imagePath,
                      width: 70.w,
                      height: 70.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color:
                            filter.backgroundColor ?? const Color(0xFF2A2A2A),
                        child: Icon(
                          filter.type == FilterType.arObject
                              ? Icons.view_in_ar
                              : Icons.auto_awesome,
                          color: Colors.white,
                          size: 28.w,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
