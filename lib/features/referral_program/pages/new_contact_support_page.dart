import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class NewContactSupportPage extends StatefulWidget {
  const NewContactSupportPage({
    super.key,
    this.email = 'example@gmail.com',
    this.onSubmit,
  });

  final String email;

  /// Optional callback.
  ///
  /// Keep this null if backend integration is not required yet.
  /// When API is ready, pass the API method here.
  final Future<void> Function({
    required String category,
    required String issue,
  })?
  onSubmit;

  @override
  State<NewContactSupportPage> createState() => _NewContactSupportPageState();
}

class _NewContactSupportPageState extends State<NewContactSupportPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _issueController = TextEditingController();

  final LayerLink _dropdownLayerLink = LayerLink();

  final List<String> _categories = const [
    'Account & login',
    'Billing & payments',
    'Technical support',
    'Bug reports',
    'Feature request',
    'General inquires',
    'Security and privacy',
    'Password reset',
    'Notification and emails',
    'Partnership and business',
    'Other',
  ];

  String? _selectedCategory;

  bool _isDropdownOpen = false;
  bool _isSubmitting = false;

  OverlayEntry? _dropdownOverlay;

  @override
  void dispose() {
    _removeDropdownOverlay();
    _issueController.dispose();
    super.dispose();
  }

  // =========================================================
  // DROPDOWN
  // =========================================================

  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _removeDropdownOverlay();
    } else {
      _showDropdownOverlay();
    }
  }

  void _showDropdownOverlay() {
    if (_dropdownOverlay != null) {
      return;
    }

    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;

    if (renderBox == null) {
      return;
    }

    final Size size = renderBox.size;

    _dropdownOverlay = OverlayEntry(
      builder: (context) {
        return Positioned.fill(
          child: Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeDropdownOverlay,
              ),

              CompositedTransformFollower(
                link: _dropdownLayerLink,
                showWhenUnlinked: false,
                offset: Offset(0, 64.h),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: size.width,
                    constraints: BoxConstraints(maxHeight: 590.h),
                    decoration: BoxDecoration(
                      color: const Color(0xff101010),
                      borderRadius: BorderRadius.circular(17.r),
                      border: Border.all(
                        color: const Color(0xff2A2A2A),
                        width: 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final String category = _categories[index];

                        final bool isLast = index == _categories.length - 1;

                        return _CategoryItem(
                          title: category,
                          isLast: isLast,
                          onTap: () {
                            _selectCategory(category);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    Overlay.of(context).insert(_dropdownOverlay!);

    setState(() {
      _isDropdownOpen = true;
    });
  }

  void _removeDropdownOverlay() {
    _dropdownOverlay?.remove();
    _dropdownOverlay = null;

    if (mounted) {
      setState(() {
        _isDropdownOpen = false;
      });
    }
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });

    _removeDropdownOverlay();
  }

  // =========================================================
  // SUBMIT
  // =========================================================

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_isDropdownOpen) {
      _removeDropdownOverlay();
    }

    final bool isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    if (_selectedCategory == null || _selectedCategory!.trim().isEmpty) {
      setState(() {});
      return;
    }

    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (widget.onSubmit != null) {
        await widget.onSubmit!(
          category: _selectedCategory!,
          issue: _issueController.text.trim(),
        );
      } else {
        // UI-only mode.
        //
        // No existing API is touched here intentionally.
        // Add the new API callback through onSubmit when
        // backend integration is required.
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your support request has been submitted.',
            style: GoogleFonts.sora(fontSize: 13.sp, color: Colors.white),
          ),
          backgroundColor: const Color(0xffFF176F),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );

      _issueController.clear();

      setState(() {
        _selectedCategory = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to submit your request. Please try again.',
            style: GoogleFonts.sora(fontSize: 13.sp, color: Colors.white),
          ),
          backgroundColor: const Color(0xff2A2A2A),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 28.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAppBar(),

                SizedBox(height: 18.h),

                _buildHeading(),

                SizedBox(height: 24.h),

                _buildEmailRow(),

                SizedBox(height: 24.h),

                _buildCategoryLabel(),

                SizedBox(height: 8.h),

                _buildCategoryDropdown(),

                SizedBox(height: 18.h),

                _buildIssueLabel(),

                SizedBox(height: 8.h),

                _buildIssueField(),

                SizedBox(height: 20.h),

                _buildSubmitButton(),

                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // APP BAR
  // =========================================================

  Widget _buildAppBar() {
    return SizedBox(
      height: 58.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _removeDropdownOverlay();
                Navigator.of(context).pop();
              },
              child: SizedBox(
                width: 48.w,
                height: 48.w,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 25.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Customer support',
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // HEADING
  // =========================================================

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Facing any issue ?',
          style: GoogleFonts.sora(
            color: Colors.white,
            fontSize: 23.sp,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),

        SizedBox(height: 8.h),

        Text(
          "Contact the Allneeda support team. We'll review "
          "your issue and let you know the feedback within 3 "
          "business days.",
          style: GoogleFonts.sora(
            color: const Color(0xffA5A5A5),
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w400,
            height: 1.38,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // EMAIL
  // =========================================================

  Widget _buildEmailRow() {
    return Row(
      children: [
        Container(
          width: 43.w,
          height: 43.w,
          decoration: const BoxDecoration(
            color: Color(0xff101010),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.mail_outline_rounded,
            color: Colors.white,
            size: 20.w,
          ),
        ),

        SizedBox(width: 12.w),

        Expanded(
          child: Text(
            widget.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // CATEGORY LABEL
  // =========================================================

  Widget _buildCategoryLabel() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Select category',
            style: GoogleFonts.sora(
              color: const Color(0xffD8D8D8),
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: ' *',
            style: GoogleFonts.sora(
              color: const Color(0xffFF176F),
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CATEGORY DROPDOWN
  // =========================================================

  Widget _buildCategoryDropdown() {
    return CompositedTransformTarget(
      link: _dropdownLayerLink,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleDropdown,
        child: Container(
          width: double.infinity,
          height: 43.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(11.r),
            border: Border.all(color: const Color(0xff292929), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _selectedCategory ?? '-select the support category-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.sora(
                    color: _selectedCategory == null
                        ? const Color(0xff777777)
                        : Colors.white,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              AnimatedRotation(
                turns: _isDropdownOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 150),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xffA8A8A8),
                  size: 22.w,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // ISSUE LABEL
  // =========================================================

  Widget _buildIssueLabel() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Your Issue',
            style: GoogleFonts.sora(
              color: const Color(0xffD8D8D8),
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: ' *',
            style: GoogleFonts.sora(
              color: const Color(0xffFF176F),
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ISSUE FIELD
  // =========================================================

  Widget _buildIssueField() {
    return Container(
      width: double.infinity,
      height: 247.h,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(color: const Color(0xff292929), width: 1),
      ),
      child: TextFormField(
        controller: _issueController,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        cursorColor: const Color(0xffFF176F),
        style: GoogleFonts.sora(
          color: Colors.white,
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w400,
          height: 1.35,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: EdgeInsets.all(16.w),
          hintText: 'Describe your issue here...',
          hintStyle: GoogleFonts.sora(
            color: const Color(0xff777777),
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w400,
          ),
          errorStyle: const TextStyle(height: 0, fontSize: 0),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '';
          }

          return null;
        },
      ),
    );
  }

  // =========================================================
  // SUBMIT
  // =========================================================

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 42.h,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xffFF176F),
          disabledBackgroundColor: const Color(0xffFF176F).withOpacity(0.65),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.zero,
        ),
        child: _isSubmitting
            ? SizedBox(
                width: 18.w,
                height: 18.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                'Submit',
                style: GoogleFonts.sora(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

// =============================================================
// CATEGORY ITEM
// =============================================================

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.title,
    required this.isLast,
    required this.onTap,
  });

  final String title;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.white.withOpacity(0.03),
      highlightColor: Colors.white.withOpacity(0.02),
      child: Container(
        height: 63.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: Color(0xff292929), width: 1),
                ),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: GoogleFonts.sora(
            color: Colors.white,
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
