import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:provider/provider.dart';

class SubmitContentBottomSheet extends StatefulWidget {
  const SubmitContentBottomSheet({super.key, required this.challengeId});

  final int challengeId;

  @override
  State<SubmitContentBottomSheet> createState() =>
      _SubmitContentBottomSheetState();
}

class _SubmitContentBottomSheetState extends State<SubmitContentBottomSheet> {
  final TextEditingController remarksController = TextEditingController();

  File? selectedFile;

  String? uploadedUrl;

  String contentType = "image";

  bool isLoading = false;

  @override
  void dispose() {
    remarksController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (uploadedUrl == null || uploadedUrl!.isEmpty) {
      print("❌ Media not uploaded");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final ChallengeController controller =
          Get.isRegistered<ChallengeController>()
          ? Get.find<ChallengeController>()
          : Get.put(ChallengeController());

      final bool success = await controller.submitChallenge(
        challengeId: widget.challengeId,
        mediaUrl: uploadedUrl!,
        contentType: contentType,
        remarks: remarksController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        print("🔄 Refresh Dashboard");

        await context.read<SocialReelProvider>().loadReels(
          page: 1,
          limit: 10,
          search: '',
          status: true,
          sortBy: 'created_at',
          sortOrder: 'desc',
        );

        Navigator.pop(context);
      }
    } catch (e, s) {
      print("══════════════════════════════════════");
      print("Submit Exception");
      print(e);
      print(s);
      print("══════════════════════════════════════");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * .65,
        ),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(34.r)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10.h),

              Container(
                width: 48.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),

              SizedBox(height: 22.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                child: Row(
                  children: [
                    Text(
                      "Submit your content",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const Spacer(),

                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 30.sp,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8.h),

              Divider(color: Colors.white10, height: 1),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(22.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _mediaPicker(),

                      SizedBox(height: 12.h),

                      _remarksField(),

                      SizedBox(height: 28.h),

                      _submitButton(),

                      SizedBox(height: 12.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mediaPicker() {
    return GestureDetector(
      onTap: _showMediaOptions,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          color: Colors.white38,
          strokeWidth: 1.2,
          dashPattern: const [6, 4],
          radius: Radius.circular(12.r),
        ),

        child: Container(
          width: double.infinity,
          height: 120.h,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r)),
          child: selectedFile == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white70, width: 1.5),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(
                        Icons.file_upload_outlined,
                        color: Colors.white,
                        size: 25.sp,
                      ),
                    ),

                    SizedBox(height: 20.h),

                    Text(
                      "Upload content",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22.r),
                      child: contentType == "image"
                          ? Image.file(
                              selectedFile!,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: double.infinity,
                              height: double.infinity,
                              color: Colors.black87,
                              child: Center(
                                child: Icon(
                                  Icons.play_circle_fill,
                                  color: Colors.white,
                                  size: 70.sp,
                                ),
                              ),
                            ),
                    ),

                    Positioned(
                      right: 12.w,
                      top: 12.h,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedFile = null;
                            uploadedUrl = null;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ),

                    if (isLoading)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(22.r),
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _remarksField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your remarks (Optional)",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
          ),
        ),

        SizedBox(height: 8.h),

        TextField(
          controller: remarksController,
          maxLines: 4,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Write something about your content...",
            hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
            filled: true,
            fillColor: Colors.white.withValues(alpha: .05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Colors.white),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Colors.white12),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(color: Colors.white12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _submitButton() {
    return GestureDetector(
      onTap: isLoading ? null : _submit,
      child: Opacity(
        opacity: isLoading ? 0.8 : 1,
        child: Container(
          width: double.infinity,
          height: 45.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF35C8FF), Color(0xFF7B61FF), Color(0xFFFF3B8D)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF3B8D).withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    "Submit",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  final ImagePicker _picker = ImagePicker();

  Future<void> _showMediaOptions() async {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Choose Image"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text("Choose Video"),
                onTap: () {
                  Navigator.pop(context);
                  _pickVideo();
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text("Cancel"),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (file == null) return;

    setState(() {
      selectedFile = File(file.path);
      contentType = "image";
      uploadedUrl = null;
      isLoading = true;
    });

    try {
      final ChallengeController controller =
          Get.isRegistered<ChallengeController>()
          ? Get.find<ChallengeController>()
          : Get.put(ChallengeController());

      uploadedUrl = await controller.uploadImage(selectedFile!);
    } catch (e) {
      print("❌ Upload Error");
      print(e);
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);

    if (file == null) return;

    setState(() {
      selectedFile = File(file.path);
      contentType = "video";
      uploadedUrl = null;
      isLoading = true;
    });

    try {
      final ChallengeController controller =
          Get.isRegistered<ChallengeController>()
          ? Get.find<ChallengeController>()
          : Get.put(ChallengeController());

      uploadedUrl = await controller.uploadImage(selectedFile!);
    } catch (e) {
      print("❌ Upload Error");
      print(e);
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}
