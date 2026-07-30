import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/widgets/forward_message_sheet.dart';

void main() {
  testWidgets('filters, selects, and forwards with an accompanying message', (
    tester,
  ) async {
    List<ChatConversation>? sentRecipients;
    String? sentMessage;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showModalBottomSheet<ForwardSendResult>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ForwardMessageSheet(
                      conversations: const [
                        ChatConversation(
                          conversationId: 1,
                          otherUserId: 10,
                          otherUserName: 'Liam Carter',
                        ),
                        ChatConversation(
                          conversationId: 2,
                          otherUserId: 11,
                          otherUserName: 'Emma Thompson',
                        ),
                      ],
                      onSend: (recipients, message) async {
                        sentRecipients = recipients;
                        sentMessage = message;
                        return ForwardSendResult(sentCount: recipients.length);
                      },
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Send to'), findsOneWidget);
    expect(find.text('Send'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search people or groups'),
      'Emma',
    );
    await tester.pump();
    expect(find.text('Emma Thompson'), findsOneWidget);
    expect(find.text('Liam Carter'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search people or groups'),
      '',
    );
    await tester.pump();
    await tester.tap(find.text('Liam Carter'));
    await tester.pumpAndSettle();

    expect(find.text('Send'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a message...'),
      'Please review this',
    );
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(sentRecipients, hasLength(1));
    expect(sentRecipients!.single.conversationId, 1);
    expect(sentMessage, 'Please review this');
  });
}
