import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/social_rooms/domain/entities/room_category.dart';
import 'package:mr_amani_customer_app/features/social_rooms/presentation/providers/room_category_provider.dart';
import 'package:mr_amani_customer_app/features/social_rooms/presentation/providers/room_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:provider/provider.dart';

class SocialNewRoomPage extends StatefulWidget {
  const SocialNewRoomPage({super.key});

  @override
  State<SocialNewRoomPage> createState() => _SocialNewRoomPageState();
}

class _SocialNewRoomPageState extends State<SocialNewRoomPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _subCategoryController = TextEditingController();
  final TextEditingController _privacyController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  int? _selectedCategoryId;
  bool _hasLoadedCategories = false;
  File? _coverImageFile;
  String? _coverImageUrl;
  bool _isUploadingCoverImage = false;

  static const List<String> _privacyOptions = ['Family', 'Friends', 'Everyone'];

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _subCategoryController.dispose();
    _privacyController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    // Load categories on first build
    if (!_hasLoadedCategories) {
      _hasLoadedCategories = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final categoryProvider = Provider.of<RoomCategoryProvider>(
          context,
          listen: false,
        );
        categoryProvider.loadRoomCategories();
      });
    }

    return ChangeNotifierProvider(
      create: (_) => di.sl<RoomProvider>(),
      child: Scaffold(
        backgroundColor: Color(0xff111111),
        body: SafeArea(
          child: Consumer<RoomCategoryProvider>(
            builder: (context, categoryProvider, _) {
              return Consumer<RoomProvider>(
                builder: (context, provider, _) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _Header(localizations: localizations),
                        SizedBox(height: 28.h),
                        _CoverPicker(
                          localizations: localizations,
                          coverImageFile: _coverImageFile,
                          coverImageUrl: _coverImageUrl,
                          isUploading: _isUploadingCoverImage,
                          onImageSelected: _handleCoverImageSelected,
                        ),
                        SizedBox(height: 30.h),
                        _buildTextField(
                          controller: _nameController,
                          hint:
                              localizations.translate(
                                'socialNewRoomNamePlaceholder',
                              ) ??
                              'Name your room',
                        ),
                        SizedBox(height: 16.h),
                        _buildSelectField(
                          controller: _categoryController,
                          hint:
                              localizations.translate(
                                'socialNewRoomCategoryPlaceholder',
                              ) ??
                              'Category',
                          onTap: () =>
                              _openCategoryDialog(context, categoryProvider),
                        ),
                        if (_categoryController.text.trim().isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          _buildTextField(
                            controller: _subCategoryController,
                            hint:
                                localizations.translate(
                                  'socialNewRoomSubCategoryPlaceholder',
                                ) ??
                                'Sub category',
                          ),
                        ],
                        SizedBox(height: 16.h),
                        _buildSelectField(
                          controller: _privacyController,
                          hint:
                              localizations.translate(
                                'socialNewRoomPrivacyPlaceholder',
                              ) ??
                              'Privacy',
                          onTap: _openPrivacyDialog,
                        ),
                        SizedBox(height: 16.h),
                        _buildTextField(
                          controller: _descriptionController,
                          hint:
                              localizations.translate(
                                'socialNewRoomDescriptionPlaceholder',
                              ) ??
                              'Description',
                          maxLines: 5,
                        ),
                        SizedBox(height: 30.h),
                        _PrimaryActionButton(
                          label:
                              localizations.translate(
                                'socialNewRoomCreateCta',
                              ) ??
                              'Create Room',
                          isLoading: provider.isLoading,
                          onPressed: provider.isLoading
                              ? null
                              : () => _handleCreateRoom(context, provider),
                        ),
                        SizedBox(height: 12.h),
                        TextButton(
                          onPressed: provider.isLoading
                              ? null
                              : () => context.pop(),
                          child: Text(
                            localizations.translate('socialNewRoomCancel') ??
                                'Cancel',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 16.sp,
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleCreateRoom(
    BuildContext context,
    RoomProvider provider,
  ) async {
    // Validate required fields
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a room name')));
      return;
    }

    if (_categoryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    if (_privacyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select privacy')));
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a description')),
      );
      return;
    }

    // Get category ID from selected category
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    // Upload cover image if selected
    String coverImageUrl = '';
    if (_coverImageFile != null && _coverImageUrl == null) {
      // Upload the image first
      setState(() {
        _isUploadingCoverImage = true;
      });

      final uploadFileUseCase = di.sl<UploadFile>();
      final Either<Failure, UploadedFile> uploadResult =
          await uploadFileUseCase(_coverImageFile!.path);

      await uploadResult.fold(
        (failure) {
          if (context.mounted) {
            final message =
                failure.message ??
                'Failed to upload cover image. Please try again.';
            AppSnackbar.showError(message);
          }
          setState(() {
            _isUploadingCoverImage = false;
          });
          return;
        },
        (uploadedFile) {
          coverImageUrl = uploadedFile.url;
          setState(() {
            _coverImageUrl = uploadedFile.url;
            _isUploadingCoverImage = false;
          });
        },
      );

      if (coverImageUrl.isEmpty && context.mounted) {
        return; // Don't proceed if upload failed
      }
    } else if (_coverImageUrl != null) {
      coverImageUrl = _coverImageUrl!;
    }

    // Generate URL from room name (slug format)
    final roomName = _nameController.text.trim();
    final url = _generateUrlFromRoomName(roomName);

    // Parse subcategory ID from text input (default to 1 if empty or invalid)
    final subCategoryText = _subCategoryController.text.trim();
    final roomSubCategoriesId = subCategoryText.isNotEmpty
        ? (int.tryParse(subCategoryText) ?? 1)
        : 1;

    // Create room via API
    final success = await provider.createRoom(
      roomCategoriesId: _selectedCategoryId!,
      roomSubCategoriesId: roomSubCategoriesId,
      roomName: roomName,
      roomType: _privacyController.text.trim(),
      title: roomName, // Using room name as title
      description: _descriptionController.text.trim(),
      coverImage: coverImageUrl,
      url: url,
      emoji: '🎵', // Default emoji
      status: true,
    );

    if (success && context.mounted) {
      // Navigate to live music room on success
      context.pushReplacement(AppRoutes.liveMusicRoom);
    } else if (context.mounted && provider.error != null) {
      // Error handling is done by the error interceptor which shows snackbars
      // But we can also show a specific message if needed
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error?.message ?? 'Failed to create room'),
        ),
      );
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return AppTextField(
      controller: controller,
      hintText: hint,
      maxLines: maxLines,
      fillColor: const Color(0xFF2A2A2A),
      borderColor: const Color(0xFF2A2A2A),
      focusedBorderColor: AppColors.dashboardPink,
      textColor: Colors.white,
      height: maxLines == 1 ? 48.h : (maxLines * 28).h,
    );
  }

  Widget _buildSelectField({
    required TextEditingController controller,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: AppTextField(
          controller: controller,
          hintText: hint,
          readOnly: true,
          suffixIcon: Icon(
            Icons.keyboard_arrow_down,
            color: Colors.white.withValues(alpha: 0.9),
            size: 24.w,
          ),
          fillColor: const Color(0xFF2A2A2A),
          borderColor: const Color(0xFF2A2A2A),
          focusedBorderColor: AppColors.dashboardPink,
          textColor: Colors.white,
        ),
      ),
    );
  }

  Future<void> _openCategoryDialog(
    BuildContext context,
    RoomCategoryProvider categoryProvider,
  ) async {
    final localizations = AppLocalizations.of(context)!;

    // Show loading if categories are being loaded
    if (categoryProvider.isLoading) {
      return;
    }

    // Get category names from provider
    final categories = categoryProvider.roomCategories;
    final categoryNames = categories.map((cat) => cat.name).toList();

    if (categoryNames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No categories available. Please try again.'),
        ),
      );
      return;
    }

    final result = await showDialog<int>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _CategorySelectionDialog(
        title:
            localizations.translate('socialNewRoomCategoryPlaceholder') ??
            'Category',
        categories: categories,
        enableSearch: true,
        searchPlaceholder:
            localizations.translate('socialRoomsSearchPlaceholder') ?? 'Search',
      ),
    );

    if (result != null) {
      final selectedCategory = categories.firstWhere(
        (cat) => cat.roomCategoriesId == result,
      );
      setState(() {
        _selectedCategoryId = result;
        _categoryController.text = selectedCategory.name;
        _subCategoryController.clear();
      });
    }
  }

  Future<void> _openPrivacyDialog() async {
    final localizations = AppLocalizations.of(context)!;
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _SelectionDialog(
        title:
            localizations.translate('socialNewRoomPrivacyPlaceholder') ??
            'Privacy',
        options: _privacyOptions,
      ),
    );
    if (result != null) {
      setState(() {
        _privacyController.text = result;
      });
    }
  }

  Future<void> _handleCoverImageSelected(File? imageFile) async {
    setState(() {
      _coverImageFile = imageFile;
      _coverImageUrl = null; // Reset URL when new image is selected
    });
  }

  /// Generate a URL slug from room name
  String _generateUrlFromRoomName(String roomName) {
    if (roomName.isEmpty) {
      return '/room/default';
    }
    // Convert to lowercase, replace spaces with hyphens, remove special chars
    final slug = roomName
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '') // Remove special characters
        .replaceAll(RegExp(r'\s+'), '-') // Replace spaces with hyphens
        .replaceAll(RegExp(r'-+'), '-') // Replace multiple hyphens with single
        .trim();
    return '/room/$slug';
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final title = localizations.translate('socialNewRoomTitle') ?? 'New Room';
    final subtitle =
        localizations.translate('socialNewRoomSubtitle') ??
        'Tell us a little about you. This will help us personalize your thinking.';

    return Column(
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(1000.r),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 18.w,
                ),
              ),
            ),
            Expanded(
              child: Text(
                textAlign: TextAlign.center,
                title,
                style: AppTypography.h4.copyWith(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 20.w),
          ],
        ),

        SizedBox(height: 12.h),
        SizedBox(
          width: 250.w,
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.sp,
              color: Colors.white.withValues(alpha: 0.7),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _CoverPicker extends StatelessWidget {
  const _CoverPicker({
    required this.localizations,
    this.coverImageFile,
    this.coverImageUrl,
    this.isUploading = false,
    required this.onImageSelected,
  });

  final AppLocalizations localizations;
  final File? coverImageFile;
  final String? coverImageUrl;
  final bool isUploading;
  final Function(File?) onImageSelected;

  Future<void> _pickImage(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _ImageSourceBottomSheet(),
    );

    if (source != null) {
      try {
        final ImagePicker picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: source,
          maxWidth: 1200,
          maxHeight: 800,
          imageQuality: 85,
        );

        if (image != null) {
          onImageSelected(File(image.path));
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackbar.showError('Failed to pick image: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final label =
        localizations.translate('socialNewRoomCoverLabel') ?? 'Cover image';

    final hasImage = coverImageFile != null || coverImageUrl != null;

    return GestureDetector(
      onTap: isUploading ? null : () => _pickImage(context),
      child: Container(
        width: 148.w,
        height: 87.h,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Display selected image if available
            if (hasImage)
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: coverImageFile != null
                    ? Image.file(
                        coverImageFile!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildPlaceholder(label),
                      )
                    : coverImageUrl != null
                    ? Image.network(
                        coverImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildPlaceholder(label),
                      )
                    : _buildPlaceholder(label),
              )
            else
              _buildPlaceholder(label),
            // Uploading overlay
            if (isUploading)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const ThemedLoader(
                      useLightColor: true,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ),
            // Remove button if image is selected
            if (hasImage && !isUploading)
              Positioned(
                top: 4.h,
                right: 4.w,
                child: GestureDetector(
                  onTap: () => onImageSelected(null),
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 16.w),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 34.w,
          height: 34.w,
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B1B),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.upload_outlined, color: Colors.white, size: 20.w),
        ),
        SizedBox(height: 8.h),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 12.sp,
            color: const Color(0xFFA4A4A4),
          ),
        ),
      ],
    );
  }
}

class _ImageSourceBottomSheet extends StatelessWidget {
  const _ImageSourceBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SourceOption(
                icon: Icons.photo_library_outlined,
                label: 'Gallery',
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              SizedBox(height: 16.h),
              _SourceOption(
                icon: Icons.camera_alt_outlined,
                label: 'Camera',
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              SizedBox(height: 16.h),
              _SourceOption(
                icon: Icons.close,
                label: 'Cancel',
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24.w),
            SizedBox(width: 16.w),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        height: 48.h,
        decoration: BoxDecoration(
          gradient: isLoading
              ? null
              : const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
          color: isLoading ? Colors.grey : null,
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
              )
            : Text(
                label,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class _CategorySelectionDialog extends StatefulWidget {
  const _CategorySelectionDialog({
    required this.title,
    required this.categories,
    this.enableSearch = false,
    this.searchPlaceholder,
  });

  final String title;
  final List<RoomCategory> categories;
  final bool enableSearch;
  final String? searchPlaceholder;

  @override
  State<_CategorySelectionDialog> createState() =>
      _CategorySelectionDialogState();
}

class _CategorySelectionDialogState extends State<_CategorySelectionDialog> {
  final TextEditingController _searchController = TextEditingController();
  late List<RoomCategory> _filteredCategories = widget.categories;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String value) {
    setState(() {
      _filteredCategories = widget.categories
          .where(
            (category) => category.name.toLowerCase().contains(
              value.trim().toLowerCase(),
            ),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      color: const Color(0xFFA4A4A4),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_up,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 22.w,
                ),
              ],
            ),
            if (widget.enableSearch) ...[
              SizedBox(height: 18.h),
              AppTextField(
                controller: _searchController,
                hintText: widget.searchPlaceholder ?? 'Search',
                onChanged: _handleSearch,
                fillColor: const Color(0xFF484848),
                borderColor: const Color(0xFF484848),
                focusedBorderColor: AppColors.dashboardPink,
                textColor: Colors.white,
                height: 52.h,
                suffixIcon: Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: Icon(Icons.search, color: Colors.white, size: 20.w),
                ),
              ),
            ],
            SizedBox(height: 18.h),
            ..._filteredCategories.map(
              (category) => Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      Navigator.of(context).pop(category.roomCategoriesId ?? 1),
                  child: Center(
                    child: Text(
                      category.name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: const Color(0xFFA4A4A4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionDialog extends StatefulWidget {
  const _SelectionDialog({required this.title, required this.options});

  final String title;
  final List<String> options;

  @override
  State<_SelectionDialog> createState() => _SelectionDialogState();
}

class _SelectionDialogState extends State<_SelectionDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      color: const Color(0xFFA4A4A4),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_up,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 22.w,
                ),
              ],
            ),
            SizedBox(height: 18.h),
            ...widget.options.map(
              (option) => Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(option),
                  child: Center(
                    child: Text(
                      option,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        color: const Color(0xFFA4A4A4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
