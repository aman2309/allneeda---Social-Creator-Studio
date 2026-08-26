import 'package:flutter/material.dart';

import 'partner_program_detail_page.dart';

class CreatorProgramPage extends StatelessWidget {
  const CreatorProgramPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PartnerProgramDetailPage(
      title: 'Creator program',
      description:
          'Video creators, streamers, artists, educators & photographers.',
      image: 'assets/images/allneeda_studio/creator_program.png',
      buttonText: 'Become a creator',
      responsibilities: [
        'Create original content',
        'Go live',
        'Engage followers',
        'Collaborate with businesses',
      ],
      dailyTasks: [
        'Publish posts',
        'Join challenges',
        'Livestream',
        'Respond to community',
      ],
      rewards: ['Gifts', 'Monetization', 'Brand deals', 'Bonuses'],
    );
  }
}
