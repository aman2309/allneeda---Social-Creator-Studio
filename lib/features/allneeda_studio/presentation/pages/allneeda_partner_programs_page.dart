import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/pages/ambassador_program_page.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/pages/creator_program_page.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/pages/event_partner_program_page.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/pages/influencer_program_page.dart';
import 'package:provider/provider.dart';

import '../controllers/allneeda_studio_controller.dart';
import '../widgets/partner_programs_header_content.dart';
import '../widgets/partner_program_card.dart';

class AllneedaPartnerProgramsPage extends StatelessWidget {
  const AllneedaPartnerProgramsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AllneedaStudioController>();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PartnerProgramsHeaderContent(),

          SizedBox(height: 12.h),

          // ----------------------------------------------------------
          // 1. Ambassador Program
          // ----------------------------------------------------------
          PartnerProgramCard(
            number: '1.',
            title: 'Ambassador programs',
            description: 'People who grow Allneeda locally.',
            image: 'assets/images/allneeda_studio/ambassador_program.png',
            backgroundColor: const Color(0xFF031700),
            borderColor: const Color(0xFF145D08),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AmbassadorProgramPage(),
                ),
              );
            },
          ),

          SizedBox(height: 10.h),

          // ----------------------------------------------------------
          // 2. Influencer Program
          // ----------------------------------------------------------
          PartnerProgramCard(
            number: '2.',
            title: 'Influencer program',
            description: 'Influencers with an engaged audience.',
            image: 'assets/images/allneeda_studio/influencer_program.png',
            backgroundColor: const Color(0xFF180008),
            borderColor: const Color(0xFF650B32),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfluencerProgramPage(),
                ),
              );
            },
          ),

          SizedBox(height: 10.h),

          // ----------------------------------------------------------
          // 3. Creator Program
          // ----------------------------------------------------------
          PartnerProgramCard(
            number: '3.',
            title: 'Creator program',
            description:
                'Video creators, streamers, artists,\neducators, photographers.',
            image: 'assets/images/allneeda_studio/creator_program.png',
            backgroundColor: const Color(0xFF080019),
            borderColor: const Color(0xFF270B68),
            showCreatorProgress: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreatorProgramPage()),
              );
            },
          ),

          SizedBox(height: 10.h),

          // ----------------------------------------------------------
          // 4. Event Partner Program
          // ----------------------------------------------------------
          PartnerProgramCard(
            number: '4.',
            title: 'Event partner program',
            description: 'Organizers, ambassadors, creators, businesses.',
            image: 'assets/images/allneeda_studio/event_partner_program.png',
            backgroundColor: const Color(0xFF180810),
            borderColor: const Color(0xFF5D183E),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const EventPartnerProgramPage(),
                ),
              );
            },
          ),

          SizedBox(height: 10.h),

          // ----------------------------------------------------------
          // 5. Work With Us
          // ----------------------------------------------------------
          PartnerProgramCard(
            number: '5.',
            title: 'Work with us',
            description: 'Job seekers and professionals.',
            image: 'assets/images/allneeda_studio/work_with_us.png',
            backgroundColor: const Color(0xFF171000),
            borderColor: const Color(0xFF5D4100),
            onTap: () {
              controller.openProgram('Work with us');
            },
          ),
        ],
      ),
    );
  }
}
