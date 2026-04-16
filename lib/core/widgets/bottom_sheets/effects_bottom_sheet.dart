import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/constants/deepar_effects.dart';

/// Effect item data model
class EffectItem {
  const EffectItem({
    required this.id,
    required this.name,
    required this.imagePath,
    this.backgroundColor,
  });

  final String id;
  final String name;
  final String imagePath;
  final Color? backgroundColor;
}

/// Bottom sheet for selecting effects
class EffectsBottomSheet extends StatefulWidget {
  const EffectsBottomSheet({super.key});

  static Future<EffectItem?> show(BuildContext context) {
    return showModalBottomSheet<EffectItem>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      builder: (context) => const EffectsBottomSheet(),
    );
  }

  @override
  State<EffectsBottomSheet> createState() => _EffectsBottomSheetState();
}

class _EffectsBottomSheetState extends State<EffectsBottomSheet> {
  int _selectedTabIndex = 0; // Trending is default
  String? _selectedEffectId;

  final List<String> _tabs = ['Trending', 'Premium', 'New', 'Favourite'];

  // Generate effects dynamically from DeepAR configuration
  List<EffectItem> get _trendingEffects {
    // Old effects (not DeepAR)
    final trendingIds = ['none', 'emotions', 'challenge', 'vote'];
    return trendingIds.map((id) => _createEffectItem(id)).toList();
  }

  List<EffectItem> get _premiumEffects {
    // DeepAR mask effects
    final premiumIds = ['vendetta', 'neon_horns', 'humanoid', 'stallone'];
    return premiumIds.map((id) => _createEffectItem(id)).toList();
  }

  List<EffectItem> get _newEffects {
    // DeepAR beauty and face effects
    final newIds = ['beauty', 'puppy', 'ar', 'flower', 'snail', 'splitview'];
    return newIds.map((id) => _createEffectItem(id)).toList();
  }

  List<EffectItem> get _favouriteEffects {
    // DeepAR fun effects
    final favouriteIds = [
      'hearts',
      'fire',
      'galaxy',
      'hope',
      'rainy',
      'pingpong',
    ];
    return favouriteIds.map((id) => _createEffectItem(id)).toList();
  }

  EffectItem _createEffectItem(String id) {
    if (id == 'none') {
      return const EffectItem(
        id: 'none',
        name: 'None',
        imagePath: '',
        backgroundColor: Color(0xFF2A2A2A),
      );
    }

    final name = DeepAREffects.getEffectName(id);
    String imagePath;

    // Old effects (emotions, challenge, vote) - keep original thumbnails
    if (id == 'emotions' || id == 'challenge' || id == 'vote') {
      imagePath = 'assets/images/social/effect_$id.png';
    } else {
      // DeepAR effects - use thumbnails from deepar_effects/image folder
      final thumbnailMap = {
        'beauty': 'flower_face.png',
        'puppy': 'Elephant_Trunk.png',
        'rainy': 'burning_effect.png',
        'ar': 'viking_helmet.png',
        'hearts': '8bitHearts.png',
        'fire': 'Fire_Effect.png',
        'flower': 'flower_face.png',
        'galaxy': 'Hope.png',
        'hope': 'Hope.png',
        'humanoid': 'Humanoid.png',
        'neon_horns': 'Neon_Devil_Horns.png',
        'pingpong': 'Ping_Pong.png',
        'snail': 'Snail.png',
        'splitview': 'Split_View_Look.jpg',
        'stallone': 'Stallone.png',
        'vendetta': 'Vendetta_Mask.png',
      };

      final thumbnailFile = thumbnailMap[id] ?? '8bitHearts.png';
      imagePath = 'assets/deepar_effects/image/$thumbnailFile';
    }

    return EffectItem(id: id, name: name, imagePath: imagePath);
  }

  /// Get effects for the currently selected tab
  List<EffectItem> _getCurrentEffects() {
    switch (_selectedTabIndex) {
      case 0: // Trending
        return _trendingEffects;
      case 1: // Premium
        return _premiumEffects;
      case 2: // New
        return _newEffects;
      case 3: // Favourite
        return _favouriteEffects;
      default:
        return _trendingEffects;
    }
  }

  /// Build effect rows with 4 items per row
  List<Widget> _buildEffectRows(List<EffectItem> effects) {
    final rows = <Widget>[];
    for (int i = 0; i < effects.length; i += 4) {
      final rowEffects = effects.sublist(
        i,
        (i + 4 > effects.length) ? effects.length : i + 4,
      );

      rows.add(
        Row(
          children: [
            for (int j = 0; j < rowEffects.length; j++) ...[
              Expanded(
                child: _EffectThumbnail(
                  effect: rowEffects[j],
                  isSelected: _selectedEffectId == rowEffects[j].id,
                  onTap: () {
                    setState(() {
                      _selectedEffectId = rowEffects[j].id;
                    });
                    Navigator.of(context).pop(rowEffects[j]);
                  },
                ),
              ),
              if (j < rowEffects.length - 1) SizedBox(width: 13.w),
            ],
            // Add empty spaces if row has less than 4 items
            if (rowEffects.length < 4)
              ...List.generate(
                4 - rowEffects.length,
                (index) => Expanded(child: SizedBox(width: 78.w)),
              ),
          ],
        ),
      );

      // Add spacing between rows
      if (i + 4 < effects.length) {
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
                  'Effects',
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
          // Tabs
          Padding(
            padding: EdgeInsets.only(left: 23.w, top: 14.h, right: 23.w),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < _tabs.length; i++) ...[
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTabIndex = i;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.only(right: 33.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _tabs[i],
                              style: GoogleFonts.poppins(
                                fontSize: 15.sp,
                                fontWeight: _selectedTabIndex == i
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: _selectedTabIndex == i
                                    ? Colors.white
                                    : const Color(0xFF696969),
                                letterSpacing: 0.2,
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            if (_selectedTabIndex == i)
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
          // Effects grid
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [..._buildEffectRows(_getCurrentEffects())],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Effect thumbnail widget
class _EffectThumbnail extends StatelessWidget {
  const _EffectThumbnail({
    required this.effect,
    required this.isSelected,
    required this.onTap,
  });

  final EffectItem effect;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNone = effect.id == 'none';
    final hasGradientBorder = isNone || isSelected;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78.w,
            height: 78.h,
            decoration: hasGradientBorder
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                  )
                : null,
            child: Padding(
              padding: EdgeInsets.all(hasGradientBorder ? 2.w : 0),
              child: Container(
                width: hasGradientBorder ? 74.w : 78.w,
                height: hasGradientBorder ? 74.h : 78.h,
                decoration: BoxDecoration(
                  color: effect.backgroundColor ?? Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: effect.imagePath.isEmpty
                      ? Center(
                          child: Text(
                            effect.name,
                            style: GoogleFonts.poppins(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF696969),
                              letterSpacing: 0.2,
                            ),
                          ),
                        )
                      : Image.asset(
                          effect.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: effect.backgroundColor ?? Colors.white,
                                child: Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                    size: 24.w,
                                  ),
                                ),
                              ),
                        ),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            effect.name,
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
