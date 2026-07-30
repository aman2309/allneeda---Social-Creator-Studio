import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:mr_amani_customer_app/core/network/socket_service.dart';
import 'package:mr_amani_customer_app/features/chat/data/datasources/socket_data_source_impl.dart';

import 'socket_data_source_test.mocks.dart';

@GenerateNiceMocks([MockSpec<SocketService>()])
void main() {
  test(
    'sends voice media and reply metadata through socket contract',
    () async {
      final socket = MockSocketService();
      when(
        socket.emitWithAck('message:send', {
          'conversationId': 7,
          'type': 'audio',
          'mediaUrl': 'https://cdn.example/voice.m4a',
          'replyTo': 21,
        }),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {'Message_id': 99},
        },
      );
      final source = SocketDataSourceImpl(socket);

      final id = await source.sendMessage(
        conversationId: 7,
        type: 'audio',
        mediaUrl: ' https://cdn.example/voice.m4a ',
        replyTo: 21,
      );

      expect(id, 99);
      verify(
        socket.emitWithAck('message:send', {
          'conversationId': 7,
          'type': 'audio',
          'mediaUrl': 'https://cdn.example/voice.m4a',
          'replyTo': 21,
        }),
      ).called(1);
    },
  );

  test('emits typing state with the conversation identifier', () {
    final socket = MockSocketService();
    final source = SocketDataSourceImpl(socket);

    source.sendTypingIndicator(conversationId: 7, isTyping: true);

    verify(
      socket.emit('message:typing', {'conversationId': 7, 'isTyping': true}),
    ).called(1);
  });
}
