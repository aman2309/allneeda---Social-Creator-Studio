import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.hint,
    required this.itemBuilder,
    required this.onChanged,
    this.maxHeight,
  });

  final List<T> items;
  final T? value;
  final String hint;
  final Widget Function(T item) itemBuilder;
  final ValueChanged<T> onChanged;
  final double? maxHeight;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlay;

  final GlobalKey _fieldKey = GlobalKey();

  bool _opened = false;

  final ScrollController _scrollController = ScrollController();

  final Duration _animationDuration =
  const Duration(milliseconds: 180);

  @override
  void dispose() {
    _removeOverlay();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_opened) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;

    if (mounted) {
      setState(() => _opened = false);
    }
  }

  void _showOverlay() {
    final RenderBox renderBox =
    _fieldKey.currentContext!.findRenderObject() as RenderBox;

    final Size size = renderBox.size;

    final Offset position = renderBox.localToGlobal(Offset.zero);

    final double screenHeight = MediaQuery.of(context).size.height;

    final double maxHeight = widget.maxHeight ?? 260.h;

    final double spaceBelow =
        screenHeight - position.dy - size.height;

    final bool openUp = spaceBelow < maxHeight;

    double initialOffset = 0;

    if (widget.value != null) {
      final index = widget.items.indexOf(widget.value as T);

      if (index >= 0) {
        initialOffset = index * 58.h;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.jumpTo(
        initialOffset.clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        ),
      );
    });
    _overlay = OverlayEntry(
      builder: (_) {
        return Stack(
          children: [

            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
              ),
            ),

            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,

              offset: Offset(
                0,
                openUp
                    ? -(maxHeight + 6.h)
                    : size.height + 6.h,
              ),

              child: Material(
                color: Colors.transparent,

                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: .96, end: 1),

                  duration: const Duration(milliseconds: 170),

                  curve: Curves.easeOut,

                  builder: (_, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.scale(
                        scale: value,
                        alignment: openUp
                            ? Alignment.bottomCenter
                            : Alignment.topCenter,
                        child: child,
                      ),
                    );
                  },

                  child: _buildDropdown(size.width),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlay!);

    setState(() {
      _opened = true;
    });
  }
  Widget _buildDropdown(double width) {
    return Container(
      width: width,

      constraints: BoxConstraints(
        maxHeight: widget.maxHeight ?? 260.h,
      ),

      decoration: BoxDecoration(
        color: const Color(0xff151515),

        borderRadius: BorderRadius.circular(18.r),

        border: Border.all(
          color: const Color(0xff303030),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.45),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),

        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,

          radius: Radius.circular(20.r),

          child: ListView.separated(
            controller: _scrollController,
            padding: EdgeInsets.zero,

            shrinkWrap: true,

            itemCount: widget.items.length,

            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: const Color(0xff303030),
            ),

            itemBuilder: (_, index) {

              final item = widget.items[index];

              final selected = widget.value == item;

              return InkWell(
                onTap: () {
                  widget.onChanged(item);
                  _removeOverlay();
                },

                child: AnimatedContainer(
                  duration: _animationDuration,
                  // duration: const Duration(milliseconds: 120),

                  height: 58.h,

                  padding: EdgeInsets.symmetric(horizontal: 22.w),

                  alignment: Alignment.centerLeft,

                  color: selected
                      ? Colors.white.withOpacity(.05)
                      : Colors.transparent,

                  child: widget.itemBuilder(item),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        key: _fieldKey,
        onTap: _toggle,
        child: Container(
          height: 58.h,
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          decoration: BoxDecoration(
            color: const Color(0xff151515),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: const Color(0xff303030),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: widget.value == null
                    ? Text(
                  widget.hint,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 16.sp,
                  ),
                )
                    : widget.itemBuilder(widget.value as T),
              ),
              AnimatedRotation(
                turns: _opened ? .5 : 0,
                duration: const Duration(milliseconds: 180),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}