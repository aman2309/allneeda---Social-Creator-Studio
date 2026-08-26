import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/widgets/back_button.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/widgets/bottom_apply_bar.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/widgets/program_card.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/widgets/program_hero.dart';

class PartnerProgramDetailPage extends StatelessWidget {
  final String title;
  final String description;
  final String image;
  final String buttonText;

  final List<String> responsibilities;
  final List<String> dailyTasks;
  final List<String> rewards;

  const PartnerProgramDetailPage({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.buttonText,
    required this.responsibilities,
    required this.dailyTasks,
    required this.rewards,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 110.h),
                    child: Column(
                      children: [
                        BackButtonHeader(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                        ),

                        SizedBox(height: 18.h),

                        ProgramHero(
                          title: title,
                          description: description,
                          image: image,
                        ),

                        SizedBox(height: 26.h),

                        ProgramCard(
                          title: 'Responsibilities',
                          icon: Icons.inventory_2_outlined,
                          items: responsibilities,
                        ),

                        SizedBox(height: 20.h),

                        ProgramCard(
                          title: 'Daily tasks',
                          icon: Icons.calendar_month_outlined,
                          items: dailyTasks,
                        ),

                        SizedBox(height: 20.h),

                        ProgramCard(
                          title: 'Rewards',
                          icon: Icons.card_giftcard_outlined,
                          items: rewards,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            BottomApplyBar(buttonText: buttonText),
          ],
        ),
      ),
    );
  }
}
