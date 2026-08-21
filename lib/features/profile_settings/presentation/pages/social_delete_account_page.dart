import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/services/logout_service.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  String? selectedReason;
  final TextEditingController _otherController = TextEditingController();
  final bool _isLoading = false;

  final List<String> reasons = [
    "Privacy concerns",
    "Too many notifications",
    "Found a better app",
    "Other",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔹 HEADER
            // Padding(
            //   padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
            //   child: Row(
            //     children: [
            //       GestureDetector(
            //         onTap: () => context.pop(),
            //         child: const Icon(Icons.arrow_back, color: Colors.white),
            //       ),
            //       SizedBox(width: 16.w),
            //       Text(
            //         "Delete my account",
            //         style: AppTypography.h3.copyWith(
            //           color: Colors.white,
            //           fontSize: 18.sp,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            _HeaderSection(),

            SizedBox(height: 24.h),

            Text(
              "Why do you want to delete?",
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontSize: 16.sp,
              ),
            ),

            SizedBox(height: 20.h),

            /// 🔥 REASONS
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                children: [
                  ...reasons.map((reason) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: RadioListTile<String>(
                        value: reason,
                        groupValue: selectedReason,
                        activeColor: const Color(0xFFFF467E),
                        title: Text(
                          reason,
                          style: const TextStyle(color: Colors.white),
                        ),
                        onChanged: (value) {
                          setState(() {
                            selectedReason = value;
                          });
                        },
                      ),
                    );
                  }),

                  /// 🔥 OTHER INPUT
                  if (selectedReason == "Other") ...[
                    SizedBox(height: 10.h),
                    TextField(
                      controller: _otherController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Tell us more...",
                        hintStyle: TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF2A2A2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 20.h),
                ],
              ),
            ),

            /// 🔥 CONTINUE
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: GestureDetector(
                onTap: _isLoading
                    ? null
                    : () {
                        _showDeactivateSuggestion(context);
                      },
                child: Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: const Center(
                    child: Text(
                      "Continue",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  /// 🔥 SAME DIALOG (NO CHANGE)
  void _showDeactivateSuggestion(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C1C),
          title: const Text(
            "Instead of deleting?",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "You can temporarily deactivate your account instead of permanently deleting it.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                parentContext.push(AppRoutes.socialDeactivateAccount);
              },
              child: const Text("Deactivate"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(dialogContext);
                Future.delayed(const Duration(milliseconds: 100), () {
                  _showFinalDeleteDialog(parentContext);
                });
              },
              child: const Text("Delete Anyway"),
            ),
          ],
        );
      },
    );
  }

  /// 🔥 FINAL CONFIRMATION (UNCHANGED UI)
  void _showFinalDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C1C),
          title: const Text(
            "Delete Account?",
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            "This action is permanent and cannot be undone.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);
                await _deleteAccount();
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  /// 🔥 DELETE API (SAME LOGIC — NO IMPACT)
  Future<void> _deleteAccount() async {
    try {
      final profileProvider = context.read<ProfileProvider>();

      final mongoId = await TokenStorage.getMongoUserId();

      if (mongoId == null || mongoId.isEmpty) {
        AppSnackbar.showError("User ID not found");
        return;
      }

      /// 🔥 LOADER
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      /// 🔥 API CALL (UNCHANGED)
      await profileProvider.deleteUser(mongoId);

      if (!mounted) return;

      Navigator.pop(context); // close loader

      /// 🔥 SUCCESS
      AppSnackbar.showSuccess("Account deleted successfully", context: context);

      /// 🔥 CLEAR CACHE (UNCHANGED)
      context.read<SocialReelProvider>().clearCacheOnLogout();
      context.read<StoryProvider>().clearCacheOnLogout();
      context.read<ProfileProvider>().clearCacheOnLogout();

      await LogoutService.clearAllOnLogout();

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        context.go(AppRoutes.login);
      }
    } catch (e) {
      Navigator.pop(context);

      AppSnackbar.showError("Delete failed: ${e.toString()}");
    }
  }
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Delete my account',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
