import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/ar_category_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/ar_object_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/get_ar_categories.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/get_ar_objects_by_category.dart';

/// AR Object item data model for the bottom sheet.
/// [objectUrl] is the URL to the .glb 3D model (from API GET /api/v2/Ar/getAll).
class ArObjectItem {
  const ArObjectItem({
    required this.id,
    required this.name,
    required this.image,
    required this.categoryId,
    required this.objectUrl,
  });

  final String id;
  final String name;
  final String image;
  final int categoryId;

  /// URL to the .glb 3D model for AR placement (e.g. from API image or model field).
  final String objectUrl;
}

/// Cache for AR categories and objects — loaded once per app open, reused when bottom sheet opens.
class _ArObjectsCache {
  _ArObjectsCache._();
  static final _ArObjectsCache instance = _ArObjectsCache._();

  List<ArCategoryModel>? categories;
  final Map<int, List<ArObjectModel>> objectsByCategoryId = {};
}

/// Bottom sheet for selecting AR objects
class ArObjectsBottomSheet extends StatefulWidget {
  const ArObjectsBottomSheet({super.key});

  static Future<ArObjectItem?> show(BuildContext context) {
    return showModalBottomSheet<ArObjectItem>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      builder: (context) => const ArObjectsBottomSheet(),
    );
  }

  @override
  State<ArObjectsBottomSheet> createState() => _ArObjectsBottomSheetState();
}

class _ArObjectsBottomSheetState extends State<ArObjectsBottomSheet> {
  int _selectedCategoryIndex = 0;
  bool _isLoadingCategories = true;
  bool _isLoadingObjects = false;
  List<ArCategoryModel> _categories = [];
  List<ArObjectModel> _objects = [];

  static _ArObjectsCache get _cache => _ArObjectsCache.instance;

  @override
  void initState() {
    super.initState();
    if (_cache.categories != null && _cache.categories!.isNotEmpty) {
      _categories = List.from(_cache.categories!);
      _isLoadingCategories = false;
      final firstCategoryId = _categories.first.arCategorysId;
      if (_cache.objectsByCategoryId.containsKey(firstCategoryId)) {
        _objects = List.from(_cache.objectsByCategoryId[firstCategoryId]!);
        _isLoadingObjects = false;
      } else {
        _loadObjectsForCategory(firstCategoryId);
      }
    } else {
      _loadCategories();
    }
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _isLoadingObjects = false;
    });

    final getArCategories = sl<GetArCategories>();
    final result = await getArCategories(const GetArCategoriesParams());

    result.fold(
      (failure) {
        debugPrint('Failed to load AR categories: $failure');
        if (mounted) {
          setState(() {
            _isLoadingCategories = false;
            _isLoadingObjects = false;
          });
        }
      },
      (response) {
        if (mounted) {
          _cache.categories = List.from(response.data);
          setState(() {
            _categories = response.data;
            _isLoadingCategories = false;
          });
          if (_categories.isNotEmpty) {
            _loadObjectsForCategory(_categories.first.arCategorysId);
          } else {
            setState(() => _isLoadingObjects = false);
          }
        }
      },
    );

    if (mounted && _categories.isEmpty) {
      setState(() {
        _isLoadingCategories = false;
        _isLoadingObjects = false;
      });
    }
  }

  Future<void> _loadObjectsForCategory(int categoryId) async {
    if (_cache.objectsByCategoryId.containsKey(categoryId)) {
      setState(() {
        _objects = List.from(_cache.objectsByCategoryId[categoryId]!);
        _isLoadingObjects = false;
      });
      return;
    }

    setState(() {
      _isLoadingObjects = true;
      _objects = [];
    });

    final getArObjects = sl<GetArObjectsByCategory>();
    final result = await getArObjects(
      GetArObjectsByCategoryParams(categoryId: categoryId),
    );

    result.fold(
      (failure) {
        debugPrint('Failed to load AR objects: $failure');
        if (mounted) {
          setState(() {
            _objects = [];
            _isLoadingObjects = false;
          });
        }
      },
      (response) {
        if (mounted) {
          _cache.objectsByCategoryId[categoryId] = List.from(response.data);
          setState(() {
            _objects = response.data;
            _isLoadingObjects = false;
          });
        }
      },
    );
  }

  void _onCategoryTap(int index) {
    if (_selectedCategoryIndex != index) {
      setState(() => _selectedCategoryIndex = index);
      final categoryId = _categories[index].arCategorysId;
      _loadObjectsForCategory(categoryId);
    }
  }

  /// True when [url] points to a .glb 3D model (AR uses only .glb).
  static bool _isGlbUrl(String url) {
    if (url.isEmpty) return false;
    final lower = url.toLowerCase();
    return lower.endsWith('.glb') || lower.contains('.glb?');
  }

  /// Use full URL as-is; resolve only relative paths with base URL.
  static String _toAbsoluteGlbUrl(String url) {
    if (url.isEmpty) return url;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final base = AppConstants.baseUrl.endsWith('/')
        ? AppConstants.baseUrl.substring(0, AppConstants.baseUrl.length - 1)
        : AppConstants.baseUrl;
    final path = url.startsWith('/') ? url : '/$url';
    return '$base$path';
  }

  /// Build object rows with 4 items per row
  List<Widget> _buildObjectRows(List<ArObjectModel> objects) {
    final rows = <Widget>[];
    for (int i = 0; i < objects.length; i += 4) {
      final rowObjects = objects.sublist(
        i,
        (i + 4 > objects.length) ? objects.length : i + 4,
      );

      rows.add(
        Row(
          children: [
            for (int j = 0; j < rowObjects.length; j++) ...[
              Expanded(
                child: _ArObjectThumbnail(
                  object: rowObjects[j],
                  onTap: () {
                    final rawUrl = rowObjects[j].image;
                    if (!_isGlbUrl(rawUrl)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${rowObjects[j].name} is not a 3D model (.glb). '
                            'Please select an object with a .glb file.',
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }
                    final objectUrl = _toAbsoluteGlbUrl(rawUrl);
                    final arObjectItem = ArObjectItem(
                      id: rowObjects[j].id,
                      name: rowObjects[j].name,
                      image: rowObjects[j].image,
                      categoryId: rowObjects[j].arCategorysId.arCategorysId,
                      objectUrl: objectUrl,
                    );
                    Navigator.of(context).pop(arObjectItem);
                  },
                ),
              ),
              if (j < rowObjects.length - 1) SizedBox(width: 13.w),
            ],
            // Add empty spaces if row has less than 4 items
            if (rowObjects.length < 4)
              ...List.generate(
                4 - rowObjects.length,
                (index) => Expanded(child: SizedBox(width: 78.w)),
              ),
          ],
        ),
      );

      // Add spacing between rows
      if (i + 4 < objects.length) {
        rows.add(SizedBox(height: 8.h));
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.6.sh,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            height: 60.h,
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF696969).withOpacity(0.3),
                  offset: Offset(0, 1.h),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(width: 23.w),
                Text(
                  'Objects',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 24.w,
                    height: 24.h,
                    padding: EdgeInsets.all(4.w),
                    child: SvgPicture.asset(
                      'assets/icons/social/effects_close.svg',
                      width: 24.w,
                      height: 24.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.close, color: Colors.white, size: 24.w),
                    ),
                  ),
                ),
                SizedBox(width: 23.w),
              ],
            ),
          ),
          // Categories
          if (_isLoadingCategories)
            Container(
              height: 50.h,
              alignment: Alignment.center,
              child: const ThemedLoader(),
            )
          else if (_categories.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: 23.w, top: 14.h, right: 23.w),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 0; i < _categories.length; i++) ...[
                      GestureDetector(
                        onTap: () => _onCategoryTap(i),
                        child: Padding(
                          padding: EdgeInsets.only(right: 33.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _categories[i].name,
                                style: GoogleFonts.poppins(
                                  fontSize: 15.sp,
                                  fontWeight: _selectedCategoryIndex == i
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: _selectedCategoryIndex == i
                                      ? Colors.white
                                      : const Color(0xFF696969),
                                  letterSpacing: 0.2,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              if (_selectedCategoryIndex == i)
                                Container(
                                  width: 69.w,
                                  height: 2.h,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFFFF467E),
                                        Color(0xFFFF9557),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          SizedBox(height: 25.h),
          // Objects grid
          Expanded(
            child: _isLoadingCategories
                ? const Center(
                    child: const ThemedLoader(),
                  )
                : _categories.isEmpty
                ? Center(
                    child: Text(
                      'No categories found',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.white70,
                      ),
                    ),
                  )
                : _isLoadingObjects
                ? const Center(
                    child: const ThemedLoader(),
                  )
                : _objects.isEmpty
                ? Center(
                    child: Text(
                      'No objects found',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.white70,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [..._buildObjectRows(_objects)],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// AR object thumbnail widget
class _ArObjectThumbnail extends StatelessWidget {
  const _ArObjectThumbnail({required this.object, required this.onTap});

  final ArObjectModel object;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Prefer dedicated thumbnail image when available; otherwise fall back to main image URL.
    final String thumbnailUrl = (object.thumbnailUrl.isNotEmpty
        ? object.thumbnailUrl
        : object.image);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78.w,
            height: 78.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Image.network(
                thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.white,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: 78.w,
            child: Text(
              object.name,
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.2,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
