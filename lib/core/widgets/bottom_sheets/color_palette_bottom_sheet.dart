import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom sheet for selecting background colors
class ColorPaletteBottomSheet extends StatefulWidget {
  const ColorPaletteBottomSheet({
    super.key,
    this.initialColor,
  });

  final Color? initialColor;

  static Future<Color?> show(BuildContext context, {Color? initialColor}) {
    return showModalBottomSheet<Color>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      builder: (context) => ColorPaletteBottomSheet(initialColor: initialColor),
    );
  }

  @override
  State<ColorPaletteBottomSheet> createState() =>
      _ColorPaletteBottomSheetState();
}

class _ColorPaletteBottomSheetState extends State<ColorPaletteBottomSheet> {
  late Color? _selectedColor;

  // Color palette based on Figma design (14 colors)
  static const List<Color> _colors = [
    Color(0xFFFF7F7F), // Coral/light red (initially selected based on screenshot)
    Color(0xFFFF69B4), // Pink
    Color(0xFF00FF00), // Green
    Color(0xFFFFFF00), // Yellow
    Color(0xFF0000FF), // Blue
    Color(0xFF9CAF88), // Sage green
    Color(0xFFFF0000), // Red
    Color(0xFF000000), // Black
    Color(0xFFFF00FF), // Magenta
    Color(0xFFFF8383), // Light red/pink (current background)
    Color(0xFF8B00FF), // Purple
    Color(0xFFFFA500), // Orange
    Color(0xFF00CED1), // Turquoise
    Color(0xFF808080), // Gray
  ];

  @override
  void initState() {
    super.initState();
    // If initialColor is provided, try to find it in the list
    if (widget.initialColor != null) {
      final foundColor = _colors.firstWhere(
        (color) => color.value == widget.initialColor!.value,
        orElse: () => widget.initialColor!,
      );
      _selectedColor = foundColor;
    } else {
      _selectedColor = _colors[0]; // Default to coral
    }
  }

  void _onColorTap(Color color) {
    setState(() {
      _selectedColor = color;
    });
    Navigator.of(context).pop(color);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Color swatches - horizontal scrollable row
              SizedBox(
                height: 40.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  itemCount: _colors.length,
                  separatorBuilder: (_, __) => SizedBox(width: 3.w),
                  itemBuilder: (context, index) {
                    final color = _colors[index];
                    final isSelected = _selectedColor == color;

                    return GestureDetector(
                      onTap: () => _onColorTap(color),
                      child: Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: Colors.white,
                                  width: 2.w,
                                )
                              : null,
                        ),
                        child: isSelected
                            ? Center(
                                child: Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20.w,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

