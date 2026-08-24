import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/validation/app_validator.dart';
import 'package:mr_amani_customer_app/core/validation/validation_controller.dart';
import 'package:mr_amani_customer_app/core/validation/validation_text.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_challenge_request.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/preview/challenge_preview_screen.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_preview_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/caption_section.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/image_source_bottomsheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/options_section.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/quick_vote_bottom_buttons.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/widgets/quick_vote_header.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';

import '../challenge_preview/challenge_preview_model.dart';
import 'widgets/upload_image_card.dart';

class QuickVoteScreen extends StatefulWidget {
  const QuickVoteScreen({
    super.key,
    this.title,
    required this.challengeType,
    this.draft,
    this.isEdit = false,
    this.reelDraftPostId,
  });

  final String? title;
  final ChallengeType challengeType;

  /// Draft Edit
  final ReelDraftModel? draft;
  final bool isEdit;
  final int? reelDraftPostId;

  @override
  State<QuickVoteScreen> createState() => _QuickVoteScreenState();
}

class _QuickVoteScreenState extends State<QuickVoteScreen> {
  late final ChallengeController controller;

  final questionController = TextEditingController();
  late List<TextEditingController> optionControllers;

  final captionController = TextEditingController();
  final hashtagController = TextEditingController();

  final ValidationController validation = ValidationController();

  @override
  void initState() {
    super.initState();
    controller = context.read<ChallengeController>();
    optionControllers = [TextEditingController(), TextEditingController()];
    _fillDraftData();
  }

  void _fillDraftData() {
    if (!widget.isEdit || widget.draft == null) return;

    final draft = widget.draft!;

    questionController.text = draft.title;

    captionController.text = draft.caption ?? "";

    hashtagController.text = draft.hashtag ?? "";

    controller.coverImage = draft.coverImage;

    // Options
    final options = draft.challengeDetails?.options ?? [];

    if (options.isNotEmpty) {
      for (final c in optionControllers) {
        c.dispose();
      }

      optionControllers = options
          .map((e) => TextEditingController(text: e.text))
          .toList();
    }

    setState(() {});
  }

  @override
  void dispose() {
    questionController.dispose();
    for (final c in optionControllers) {
      c.dispose();
    }
    captionController.dispose();
    hashtagController.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    final source = await showImageSourceBottomSheet(context);
    if (source == null) return;
    if (source == ChallengeImageSource.camera) {
      controller.pickImage(ImageSource.camera);
    } else {
      controller.pickImage(ImageSource.gallery);
    }
    validation.clearImage();
  }

  Future<void> _submitQuickVote() async {
    FocusScope.of(context).unfocus();
    if (!_validatePost()) {
      return;
    }

    /// OPTIONS
    final options = optionControllers
        .map((e) => e.text.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final request = CreateChallengeRequest(
      challengeType: "QuickVote",

      question: questionController.text.trim(),

      coverImage: controller.coverImage,

      options: options.map((e) => OptionRequest(text: e)).toList(),

      allowMultipleAnswers: false,

      caption: captionController.text.trim(),

      hashtag: hashtagController.text.trim(),
      privacy: "everyone",
      allowComments: true,
      allowReuse: true,
      aiGeneratedContent: false,
      challengeCategory: "trending",

      isDraft: false,
    );

    final success = await controller.createChallenge(request, isDraft: false);

    if (success) {
      _clearForm();
      await Future.delayed(const Duration(milliseconds: 400));
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      if (mounted) {
        context.go('${AppRoutes.socialNavigation}?refresh=true&t=$timestamp');
      }
    }
  }

  void _clearForm() {
    questionController.clear();
    captionController.clear();
    hashtagController.clear();

    for (final controller in optionControllers) {
      controller.dispose();
    }

    optionControllers = [TextEditingController(), TextEditingController()];

    controller.selectedImage = null;
    controller.coverImage = "";
    controller.createdChallenge = null;

    setState(() {});
  }

  bool _validateDraft() {
    validation.clearAll();

    bool isValid = true;

    validation.errors.image = AppValidator.requiredImage(
      controller.coverImage,
      "Please upload an image",
    );

    if (validation.errors.image != null) {
      isValid = false;
    }

    validation.refreshErrors();

    return isValid;
  }

  bool _validatePost() {
    validation.clearAll();

    bool isValid = true;

    validation.errors.image = AppValidator.requiredImage(
      controller.coverImage,
      "Please upload an image",
    );

    validation.errors.question =
        AppValidator.required(
          questionController.text,
          "Please enter your question",
        ) ??
        AppValidator.maxLength(questionController.text, 100, "Question");

    final optionCount = optionControllers
        .where((e) => e.text.trim().isNotEmpty)
        .length;

    validation.errors.option = AppValidator.minimumOptions(optionCount);

    validation.errors.caption =
        AppValidator.required(captionController.text, "Please enter caption") ??
        AppValidator.maxLength(captionController.text, 300, "Caption");

    if (validation.errors.image != null ||
        validation.errors.question != null ||
        validation.errors.option != null ||
        validation.errors.caption != null) {
      isValid = false;
    }

    validation.refreshErrors();

    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff121212),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.w),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 18.h),

                  // QuickVoteHeader(),
                  QuickVoteHeader(
                    title: "Quick Vote",

                    onPreview: () {
                      final model = ChallengePreviewModel(
                        type: ChallengeType.quickVote,
                        title: "Quick Vote",

                        image: controller.coverImage,

                        question: questionController.text,

                        caption: captionController.text,

                        hashtag: hashtagController.text,

                        options: optionControllers
                            .where((e) => e.text.trim().isNotEmpty)
                            .map((e) => e.text.trim())
                            .toList(),
                      );

                      context.read<ChallengePreviewController>().setPreview(
                        model,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChallengePreviewScreen(),
                        ),
                      );
                    },

                    onMusicTap: () {
                      // Music
                    },
                    onClose: () => Navigator.pop(context),
                  ),
                  SizedBox(height: 24.h),

                  UploadImageCard(
                    imageFile: controller.selectedImage,
                    imageUrl: controller.coverImage,
                    isUploading: controller.isUploadingImage,
                    onTap: _selectImage,
                    onRemove: () {
                      controller.selectedImage = null;
                      controller.coverImage = "";
                      validation.clearImage();
                      setState(() {});
                    },
                  ),
                  ListenableBuilder(
                    listenable: validation,
                    builder: (_, __) {
                      return ValidationText(error: validation.errors.image);
                    },
                  ),

                  SizedBox(height: 22.h),

                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Ask a question",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red, fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  TextField(
                    controller: questionController,
                    maxLength: 100,
                    maxLines: null,
                    buildCounter:
                        (
                          BuildContext context, {
                          required int currentLength,
                          required bool isFocused,
                          required int? maxLength,
                        }) {
                          return Text(
                            "$currentLength/$maxLength",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12.sp,
                            ),
                          );
                        },
                    onChanged: (_) {
                      validation.clearQuestion();
                    },

                    style: const TextStyle(color: Colors.white),

                    decoration: InputDecoration(
                      // errorText: validation.errors.question,
                      hintText: "Enter your question here",
                      hintStyle: const TextStyle(color: Color(0xff7A7A7A)),
                      filled: true,
                      fillColor: const Color(0xff181818),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),

                        borderSide: const BorderSide(color: Color(0xff2C2C2C)),
                      ),

                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),

                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: validation,
                    builder: (_, __) {
                      return ValidationText(error: validation.errors.question);
                    },
                  ),

                  SizedBox(height: 22.h),

                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Options",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red, fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ListenableBuilder(
                    listenable: validation,
                    builder: (_, __) {
                      return OptionsSection(
                        controllers: optionControllers,
                        optionError: validation.errors.option,
                        onOptionChanged: validation.clearOption,
                        onAdd: () {
                          setState(() {
                            optionControllers.add(TextEditingController());
                          });

                          validation.clearOption();
                        },

                        onRemove: (index) {
                          setState(() {
                            optionControllers[index].dispose();
                            optionControllers.removeAt(index);
                          });

                          validation.clearOption();
                        },
                      );
                    },
                  ),
                  ListenableBuilder(
                    listenable: validation,
                    builder: (_, __) {
                      return ValidationText(error: validation.errors.option);
                    },
                  ),
                  SizedBox(height: 26.h),

                  ListenableBuilder(
                    listenable: validation,
                    builder: (_, __) {
                      return CaptionSection(
                        captionController: captionController,
                        hashtagController: hashtagController,
                        captionError: validation.errors.caption,
                        onCaptionChanged: validation.clearCaption,
                        onHashtagChanged: () {},
                      );
                    },
                  ),

                  SizedBox(height: 34.h),

                  ListenableBuilder(
                    listenable: controller,
                    builder: (_, __) => QuickVoteBottomButtons(
                      isDraftLoading: controller.isDraftLoading,
                      isPostLoading: controller.isPostLoading,
                      onDraft: () async {
                        FocusScope.of(context).unfocus();

                        if (!_validateDraft()) {
                          return;
                        }

                        final options = optionControllers
                            .where((e) => e.text.trim().isNotEmpty)
                            .map((e) => OptionRequest(text: e.text.trim()))
                            .toList();

                        final request = CreateChallengeRequest(
                          challengeType: "QuickVote",
                          question: questionController.text.trim(),
                          coverImage: controller.coverImage,
                          options: options,
                          allowMultipleAnswers: false,
                          caption: captionController.text.trim(),
                          hashtag: hashtagController.text.trim(),
                          privacy: "everyone",
                          allowComments: true,
                          allowReuse: true,
                          aiGeneratedContent: false,
                          challengeCategory: "trending",

                          isDraft: true,
                        );

                        final success = await controller.createChallenge(
                          request,
                          isDraft: true,
                        );

                        if (success) {
                          Navigator.pop(context);
                        }
                      },
                      onPost: _submitQuickVote,
                    ),
                  ),

                  SizedBox(height: 30.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
