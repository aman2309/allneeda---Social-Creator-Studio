import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/user_addresses/domain/entities/user_address.dart';
import 'package:mr_amani_customer_app/features/user_addresses/presentation/providers/user_addresses_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class SavedAddressesPage extends StatefulWidget {
  const SavedAddressesPage({super.key});

  @override
  State<SavedAddressesPage> createState() => _SavedAddressesPageState();
}

class _SavedAddressesPageState extends State<SavedAddressesPage> {
  bool _hasInitialized = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<UserAddressesProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<UserAddressesProvider>(
            builder: (context, provider, _) {
              // Load addresses on first build
              if (!_hasInitialized) {
                _hasInitialized = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.loadUserAddresses();
                });
              }

              return Stack(
                children: [
                  Column(
                    children: [
                      const ServicesAppBar(useSliver: false),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        child: Row(
                          children: [
                            const _BackButton(),
                            SizedBox(width: 12.w),
                            Text(
                              l10n.savedAddressesTitle,
                              style: AppTypography.h2.copyWith(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: provider.isLoading
                            ? const Center(child: ThemedLoader())
                            : provider.error != null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      size: 48.w,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'Failed to load addresses',
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: Colors.grey,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    TextButton(
                                      onPressed: () =>
                                          provider.loadUserAddresses(),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              )
                            : provider.userAddresses.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_off_outlined,
                                      size: 48.w,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'No saved addresses',
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 16.h,
                                ),
                                itemCount: provider.userAddresses.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  final address = provider.userAddresses[index];
                                  return _AddressCard(
                                    address: address,
                                    onSetDefault: () async {
                                      final success = await provider
                                          .setDefaultAddress(
                                            address.userAddressId,
                                          );
                                      if (context.mounted) {
                                        if (success) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Default address updated',
                                              ),
                                              backgroundColor:
                                                  AppColors.brandRed,
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                provider.error?.message ??
                                                    'Failed to update address',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    onEdit: () async {
                                      final result = await context.push(
                                        AppRoutes.addAddress,
                                        extra: address,
                                      );
                                      // Reload addresses if edited
                                      if (result == true && context.mounted) {
                                        provider.loadUserAddresses();
                                      }
                                    },
                                    onDelete: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Delete Address'),
                                          content: const Text(
                                            'Are you sure you want to delete this address?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirmed == true &&
                                          context.mounted) {
                                        final success = await provider
                                            .deleteAddress(
                                              address.userAddressId,
                                            );
                                        if (context.mounted) {
                                          if (success) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Address deleted',
                                                ),
                                                backgroundColor:
                                                    AppColors.brandRed,
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  provider.error?.message ??
                                                      'Failed to delete address',
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    },
                                  );
                                },
                              ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                        ).copyWith(bottom: 24.h),
                        child: _AddAddressButton(
                          label: l10n.savedAddressesAddButton,
                          onTap: () => context.push(AppRoutes.addAddress),
                        ),
                      ),
                    ],
                  ),
                  // Loading overlay for update/delete operations
                  if (provider.isUpdating || provider.isDeleting)
                    Container(
                      color: Colors.black.withValues(alpha: 0.5),
                      child: const Center(child: ThemedLoader()),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Icon(Icons.arrow_back, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    this.onSetDefault,
    this.onEdit,
    this.onDelete,
  });

  final UserAddress address;
  final VoidCallback? onSetDefault;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final borderColor = address.setDefault
        ? AppColors.brandRed
        : const Color(0xFFE6E6E6);

    // Build address string from components
    String addressString;
    if (address.googleAddress.isNotEmpty) {
      addressString = address.googleAddress;
    } else {
      // Build address from parts, handling nullable city/state/country
      final parts = <String>[];
      if (address.address.isNotEmpty) parts.add(address.address);
      if (address.city != null) parts.add(address.city!.name);
      if (address.state != null) parts.add(address.state!.name);
      if (address.country != null) parts.add(address.country!.name);
      if (address.zipcode.isNotEmpty) parts.add(address.zipcode);
      addressString = parts.join(', ');
    }

    return GestureDetector(
      onTap: !address.setDefault ? onSetDefault : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: borderColor),
          boxShadow: [
            if (address.setDefault)
              BoxShadow(
                color: AppColors.brandRed.withValues(alpha: 0.12),
                blurRadius: 14.r,
                offset: Offset(0, 6.h),
              ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: address.setDefault
                    ? AppColors.brandRed.withValues(alpha: 0.12)
                    : const Color(0xFFE6E6E6),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.location_on_outlined,
                color: address.setDefault
                    ? AppColors.brandRed
                    : const Color(0xFF938F9C),
                size: 18.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          // Priority: nickName > addressType > address > city name > 'Address'
                          address.nickName?.isNotEmpty == true
                              ? address.nickName!
                              : address.addressType?.isNotEmpty == true
                              ? address.addressType!
                              : address.address.isNotEmpty
                              ? address.address
                              : address.city?.name ?? 'Address',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlack,
                          ),
                        ),
                      ),
                      if (address.setDefault)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3E3E3),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            l10n.savedAddressesDefaultBadge,
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandRed,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    addressString,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF68656E),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Column(
              children: [
                GestureDetector(
                  onTap: onEdit,
                  child: Icon(
                    Icons.edit_outlined,
                    size: 20.w,
                    color: const Color(0xFF938F9C),
                  ),
                ),
                SizedBox(height: 12.h),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.delete_outline,
                    size: 20.w,
                    color: const Color(0xFF938F9C),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddAddressButton extends StatelessWidget {
  const _AddAddressButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        height: 54.h,
        decoration: BoxDecoration(
          color: const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white, width: 2.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 24.w, color: const Color(0xFF323135)),
            SizedBox(width: 12.w),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF323135),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
