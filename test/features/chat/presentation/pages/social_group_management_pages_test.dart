import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_group_management_pages.dart';

void main() {
  const participants = [
    ChatParticipant(
      userId: 1,
      name: 'Owner User',
      isOwner: true,
      isAdmin: true,
    ),
    ChatParticipant(userId: 2, name: 'Liam Carter'),
    ChatParticipant(userId: 3, name: 'Emma Thompson'),
  ];

  testWidgets('member selector supports search and selection limits', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        const SocialGroupMemberSelectorPage(
          title: 'Select admins',
          actionLabel: 'Add',
          participants: participants,
          maximumSelection: 1,
        ),
      ),
    );

    expect(find.text('Add (0/1)'), findsOneWidget);
    await tester.tap(find.text('Liam Carter'));
    await tester.pump();
    expect(find.text('Add (1/1)'), findsOneWidget);

    await tester.tap(find.text('Emma Thompson'));
    await tester.pump();
    expect(find.text('Add (1/1)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Emma');
    await tester.pump();
    expect(find.text('Emma Thompson'), findsOneWidget);
    expect(find.text('Liam Carter'), findsNothing);
  });

  testWidgets('manage group opens the manage-admins screen', (tester) async {
    await tester.pumpWidget(
      _testApp(
        const SocialManageGroupPage(
          args: SocialGroupManagementArgs(
            conversationId: 7,
            groupName: 'Product Team',
            participants: participants,
          ),
        ),
      ),
    );

    expect(find.text('Require admin approval to join'), findsOneWidget);
    expect(find.text('Manage admins (0/5)'), findsOneWidget);

    await tester.tap(find.text('Manage admins (0/5)'));
    await tester.pumpAndSettle();

    expect(find.text('Manage admins'), findsOneWidget);
    expect(find.text('Admin rights'), findsOneWidget);
    expect(find.text('Add admin'), findsOneWidget);
  });
}

Widget _testApp(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(home: home),
  );
}
