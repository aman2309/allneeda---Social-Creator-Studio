import 'package:flutter/material.dart';

import 'partner_program_detail_page.dart';

class EventPartnerProgramPage extends StatelessWidget {
  const EventPartnerProgramPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PartnerProgramDetailPage(
      title: 'Event partner program',
      description: 'Organizers, ambassadors, creators, businesses.',
      image: 'assets/images/allneeda_studio/event_partner_program.png',
      buttonText: 'Become an event partner',
      responsibilities: ['Create, promote, host and manage events.'],
      dailyTasks: [
        'Invite attendees',
        'Manage registrations',
        'Publish updates',
      ],
      rewards: ['Ticket revenue', 'Networking', 'Leads'],
    );
  }
}
