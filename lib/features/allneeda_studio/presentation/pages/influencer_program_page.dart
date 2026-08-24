import 'package:flutter/material.dart';

import 'partner_program_detail_page.dart';

class InfluencerProgramPage extends StatelessWidget {
  const InfluencerProgramPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PartnerProgramDetailPage(
      title: 'Influencer program',
      description: 'Influencer with an engaged audience.',
      image: 'assets/images/allneeda_studio/influencer_program.png',
      buttonText: 'Become an influencer',
      responsibilities: [
        'Promote Allneeda',
        'Create sponsored contents',
        'Host live sessions',
        'Drive downloads',
      ],
      dailyTasks: [
        'Publish content',
        'Share referral links',
        'Collaborate with brands',
        'Track campaign performance',
      ],
      rewards: ['Campaign payments', 'Bonuses', 'Partnerships'],
    );
  }
}
