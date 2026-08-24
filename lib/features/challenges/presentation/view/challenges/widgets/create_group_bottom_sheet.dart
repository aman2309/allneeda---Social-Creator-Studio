import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/image_source_bottomsheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/upload_image_card.dart';

class CreateGroupBottomSheet extends StatelessWidget {
  const CreateGroupBottomSheet({super.key});

  Future<void> _selectImage(
    BuildContext context,
    ChallengeController controller,
  ) async {
    final source = await showImageSourceBottomSheet(context);

    if (source == null) return;

    if (source == ChallengeImageSource.camera) {
      controller.pickGroupImage(ImageSource.camera);
    } else {
      controller.pickGroupImage(ImageSource.gallery);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<ChallengeController>();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff171717),

        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),

          topRight: Radius.circular(30.r),
        ),
      ),

      child: SafeArea(
        top: false,

        child: Padding(
          padding: EdgeInsets.only(
            left: 20.w,

            right: 20.w,

            top: 22.h,

            bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
          ),

          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  mainAxisSize: MainAxisSize.min,

                  children: [
                    /// Header
                    Row(
                      children: [
                        Text(
                          "Create Team",
                          style: TextStyle(
                            color: Colors.white,

                            fontWeight: FontWeight.w700,

                            fontSize: 22.sp,
                          ),
                        ),

                        const Spacer(),

                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white10),
                            ),
                            child: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 26.h),

                    UploadImageCard(
                      imageFile: controller.selectedGroupImage,
                      imageUrl: controller.coverImage,
                      isUploading: controller.isUploadingGroupImage,
                      onTap: () => _selectImage(context, controller),
                      onRemove: () {
                        controller.selectedGroupImage = null;
                        controller.groupCoverImage = "";
                      },
                    ),

                    SizedBox(height: 28.h),

                    Text(
                      "Group Name",

                      style: TextStyle(
                        color: Colors.white,

                        fontWeight: FontWeight.w600,

                        fontSize: 16.sp,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    TextField(
                      controller: controller.groupNameController,

                      style: const TextStyle(color: Colors.white),

                      decoration: InputDecoration(
                        hintText: "Enter group name",

                        hintStyle: const TextStyle(color: Color(0xff8A8A8A)),

                        filled: true,

                        fillColor: const Color(0xff232323),

                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 17.h,
                        ),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: BorderSide.none,
                        ),

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),

                          borderSide: BorderSide.none,
                        ),

                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),

                          borderSide: const BorderSide(color: Colors.white24),
                        ),
                      ),
                    ),

                    SizedBox(height: 34.h),

                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xff38B6FF),
                              Color(0xffB14DFF),
                              Color(0xffFF2E7A),
                            ],
                          ),
                        ),

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shadowColor: Colors.transparent,
                            backgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),

                          onPressed: controller.isCreatingGroup
                              ? null
                              : () async {
                                  FocusScope.of(context).unfocus();

                                  if (controller.groupCoverImage.isEmpty) {
                                    return;
                                  }

                                  if (controller.groupNameController.text
                                      .trim()
                                      .isEmpty) {
                                    return;
                                  }

                                  final success = await controller
                                      .createGroup();

                                  if (success) {
                                    print(
                                      "Success =>Group created successfully",
                                    );

                                    Navigator.pop(context);
                                  }
                                },

                          child: controller.isCreatingGroup
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  "Create Group",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17.sp,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    SizedBox(height: 12.h),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
