import 'package:flutter/material.dart';

import 'partner_program_detail_page.dart';

class AmbassadorProgramPage extends StatelessWidget {
  const AmbassadorProgramPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PartnerProgramDetailPage(
      title: 'Ambassador program',
      description: 'People who grow Allneeda locally.',
      image: 'assets/images/allneeda_studio/ambassador_program.png',
      buttonText: 'Become an ambassador',
      responsibilities: [
        'Register users, businesses, creators',
        'Promote Allneeda',
        'Organize community activities',
        'Support new members',
        'Report issues',
      ],
      dailyTasks: [
        'Visit businesses',
        'Invite users',
        'Recruit creators',
        'Share campaigns',
        'Attend events',
        'Complete missions',
      ],
      rewards: ['Performance bonuses', 'Leaderboard', 'Commissions', 'Badges'],
    );
  }
}
