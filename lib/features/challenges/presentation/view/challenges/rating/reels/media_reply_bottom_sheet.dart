import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class MediaReplyBottomSheet extends StatefulWidget {
  const MediaReplyBottomSheet({
    super.key,
    required this.onSubmit,
  });

  final Future<void> Function(
      File file,
      String replyType,
      ) onSubmit;

  @override
  State<MediaReplyBottomSheet> createState() =>
      _MediaReplyBottomSheetState();
}

class _MediaReplyBottomSheetState
    extends State<MediaReplyBottomSheet> {
  final ImagePicker picker = ImagePicker();

  File? selectedFile;

  String replyType = "image";

  bool isSubmitting = false;

  Future<void> _pickMedia() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(
                    context,
                    ImageSource.gallery,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(
                    context,
                    ImageSource.camera,
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    if (source == null) return;

    final file = await picker.pickMedia(
      imageQuality: 80,
    );

    if (file == null) return;

    selectedFile = File(file.path);

    final lower = file.path.toLowerCase();

    if (lower.endsWith(".mp4") ||
        lower.endsWith(".mov") ||
        lower.endsWith(".avi") ||
        lower.endsWith(".mkv")) {
      replyType = "video";
    } else {
      replyType = "image";
    }

    setState(() {});
  }

  Future<void> _submit() async {
    if (selectedFile == null) return;

    setState(() {
      isSubmitting = true;
    });

    await widget.onSubmit(
      selectedFile!,
      replyType,
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                ),

                SizedBox(height: 20.h),

                Row(
                  children: [
                    Text(
                      "Video Reply",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    )
                  ],
                ),

                SizedBox(height: 25.h),

                GestureDetector(
                  onTap: _pickMedia,
                  child: Container(
                    height: 150.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xff121212),
                      borderRadius:
                      BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white24,
                      ),
                    ),
                    child: selectedFile == null
                        ? Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.upload,
                          color: Colors.white,
                          size: 30.sp,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          "Upload content",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                        : ClipRRect(
                      borderRadius:
                      BorderRadius.circular(18),
                      child: replyType == "image"
                          ? Image.file(
                        selectedFile!,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        color: Colors.black,
                        child: Center(
                          child: Column(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .center,
                            children: [
                              Icon(
                                Icons
                                    .play_circle_fill,
                                color:
                                Colors.white,
                                size: 70.sp,
                              ),
                              SizedBox(
                                  height: 10.h),
                              Text(
                                selectedFile!
                                    .path
                                    .split("/")
                                    .last,
                                style:
                                const TextStyle(
                                  color: Colors
                                      .white,
                                ),
                                textAlign:
                                TextAlign
                                    .center,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 25.h),

                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius:
                      BorderRadius.circular(13),
                      gradient:
                      const LinearGradient(
                        colors: [
                          Color(0xff38B6FF),
                          Color(0xffC53DFF),
                          Color(0xffFF2F74),
                        ],
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : _submit,
                      style:
                      ElevatedButton.styleFrom(
                        backgroundColor:
                        Colors.transparent,
                        shadowColor:
                        Colors.transparent,
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              30),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child:
                        CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        "Submit",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}