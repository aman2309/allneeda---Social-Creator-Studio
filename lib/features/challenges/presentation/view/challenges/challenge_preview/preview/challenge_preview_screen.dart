import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/business_challenge_preview_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/local_challenge_preview_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/opinion_challenge_preview_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/preview_bottom_user.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/preview_vote_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/prview_action.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_preview_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/rating_challenge_preview_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_preview/widgets/vs_challenge_preview_widget.dart';

class ChallengePreviewScreen extends StatefulWidget {
  const ChallengePreviewScreen({super.key});

  @override
  State<ChallengePreviewScreen> createState() =>
      _ChallengePreviewScreenState();
}

class _ChallengePreviewScreenState extends State<ChallengePreviewScreen> {
  String firstName = "";
  String lastName = "";
  String profileImage = "";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    firstName = await TokenStorage.getFirstName() ?? "";
    lastName = await TokenStorage.getLastName() ?? "";
    profileImage = await TokenStorage.getProfileImage() ?? "";

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChallengePreviewController>();

    return Obx(() {
      final model = controller.data;

      if (model == null) {
        return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Text(
              "No Preview Available",
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      }

      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            /// IMAGE / VS IMAGE
            if (model.type == ChallengeType.vsChallenge)
              Positioned.fill(
                child: VsChallengePreviewWidget(
                  model: model,
                ),
              )
            else
              Positioned.fill(
                child: model.image.isEmpty
                    ? Container(color: Colors.grey.shade900)
                    : model.image.startsWith("http")
                    ? Image.network(
                  model.image,
                  fit: BoxFit.cover,
                )
                    : Image.file(
                  File(model.image),
                  fit: BoxFit.cover,
                ),
              ),
            /// TOP GRADIENT
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 170.h,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            /// BOTTOM GRADIENT
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 320.h,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            PreviewActionBar(),

            if (model.type == ChallengeType.quickVote)
              PreviewVoteWidget(
                options: model.options,
                question: model.question,
              ),

            if (model.type == ChallengeType.rating)
              RatingChallengePreviewWidget(
                model: model,
              ),

            if (model.type == ChallengeType.opinion)
              OpinionChallengePreviewWidget(
                model: model,
              ),

            if (model.type == ChallengeType.local)
              LocalChallengePreviewWidget(
                model: model,
              ),

            if (model.type == ChallengeType.business)
              BusinessChallengePreviewWidget(
                model: model,
              ),

            PreviewBottomUser(
              profileImage: profileImage,
              username: "$firstName $lastName".trim(),
              musicName: "Song name goes here...",
              caption: model.caption,
              hasTag: model.hashtag,
            ),

            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.arrow_back_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}