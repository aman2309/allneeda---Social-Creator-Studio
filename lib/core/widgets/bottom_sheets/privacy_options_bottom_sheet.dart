import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// One selectable row in a [PrivacyOptionsBottomSheet].
class PrivacyOptionItem<T> {
  const PrivacyOptionItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final T value;
}

/// Shared "Privacy options" bottom sheet — a rounded dark sheet with a
/// back-arrow header and a list of selectable rows, each shown as a pill
/// with a blue-purple-pink gradient border when selected. This is the same
/// design already shipped for LIVE's privacy picker
/// (`LiveSettingsBottomSheet._showPrivacyOptionsBottomSheet`); pulled out
/// here so other privacy pickers (e.g. profile field visibility) reuse it
/// instead of maintaining a second, differently-styled sheet.
class PrivacyOptionsBottomSheet<T> extends StatefulWidget {
  const PrivacyOptionsBottomSheet({
    super.key,
    required this.title,
    required this.options,
    required this.current,
    this.onSelected,
    this.closeOnSelect = true,
    this.trailingBuilder,
  });

  final String title;
  final List<PrivacyOptionItem<T>> options;
  final T current;

  /// Called whenever a row is tapped, before the sheet closes (if it does).
  final ValueChanged<T>? onSelected;

  /// Whether picking an option immediately pops the sheet with that value.
  /// Set false when selecting a row should reveal more content in place
  /// (see [trailingBuilder]) instead of closing, matching LIVE's "Private"
  /// option revealing a "Select followers" card.
  final bool closeOnSelect;

  /// Optional extra content rendered below the option rows. Receives the
  /// currently selected value and a `refresh` callback the caller can
  /// invoke after any out-of-band state change (e.g. returning from a
  /// pushed page) to rebuild this trailing content.
  final Widget Function(BuildContext context, T selected, VoidCallback refresh)?
  trailingBuilder;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<PrivacyOptionItem<T>> options,
    required T current,
    ValueChanged<T>? onSelected,
    bool closeOnSelect = true,
    Widget Function(BuildContext context, T selected, VoidCallback refresh)?
    trailingBuilder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PrivacyOptionsBottomSheet<T>(
        title: title,
        options: options,
        current: current,
        onSelected: onSelected,
        closeOnSelect: closeOnSelect,
        trailingBuilder: trailingBuilder,
      ),
    );
  }

  @override
  State<PrivacyOptionsBottomSheet<T>> createState() =>
      _PrivacyOptionsBottomSheetState<T>();
}

class _PrivacyOptionsBottomSheetState<T>
    extends State<PrivacyOptionsBottomSheet<T>> {
  late T _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.current;
  }

  void _handleTap(T value) {
    widget.onSelected?.call(value);
    if (widget.closeOnSelect) {
      Navigator.pop(context, value);
    } else {
      setState(() => _selected = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 60.w,
            height: 5.h,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
          SizedBox(height: 20.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back_outlined,
                    color: Colors.white,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  widget.title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          const Divider(color: Colors.white10, height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
              child: Column(
                children: [
                  for (var i = 0; i < widget.options.length; i++) ...[
                    if (i != 0) SizedBox(height: 14.h),
                    _PrivacyOptionRow(
                      icon: widget.options[i].icon,
                      label: widget.options[i].label,
                      isSelected: widget.options[i].value == _selected,
                      onTap: () => _handleTap(widget.options[i].value),
                    ),
                  ],
                  if (widget.trailingBuilder != null) ...[
                    SizedBox(height: 16.h),
                    widget.trailingBuilder!(
                      context,
                      _selected,
                      () => setState(() {}),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyOptionRow extends StatelessWidget {
  const _PrivacyOptionRow({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        // Only the selected row nests another container to fake a gradient
        // border, so its padding here is the border's thickness — kept
        // small on purpose. The unselected look (dark fill + thin solid
        // border) doesn't need that trick, so it keeps its full padding as
        // the row's actual content inset.
        padding: isSelected
            ? const EdgeInsets.all(2.5)
            : EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1D),
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white12,
            width: 1.5,
          ),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [
                    Color(0xFF56B9FF),
                    Color(0xFF8A5BFF),
                    Color(0xFFE63F8D),
                  ],
                )
              : null,
        ),
        child: Container(
          padding: isSelected
              ? EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h)
              : EdgeInsets.zero,
          decoration: isSelected
              ? BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(26.r),
                )
              : null,
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 22.sp),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF6D6D6D),
                    width: 1.5,
                  ),
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF56B9FF),
                            Color(0xFF8A5BFF),
                            Color(0xFFE63F8D),
                          ],
                        )
                      : null,
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
