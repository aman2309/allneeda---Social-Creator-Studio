import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:mr_amani_customer_app/core/network/network_info.dart';
import 'package:mr_amani_customer_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/chat/data/datasources/socket_data_source.dart';
import 'package:mr_amani_customer_app/features/chat/data/models/chat_message_model.dart';
import 'package:mr_amani_customer_app/features/chat/data/repositories/chat_repository_impl.dart';

import 'chat_repository_impl_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<SocketDataSource>(),
  MockSpec<ChatRemoteDataSource>(),
  MockSpec<NetworkInfo>(),
])
void main() {
  test('REST fallback reuses the socket clientRequestId', () async {
    final socket = MockSocketDataSource();
    final remote = MockChatRemoteDataSource();
    final network = MockNetworkInfo();
    when(network.isConnected).thenAnswer((_) async => true);
    when(socket.isConnected).thenReturn(true);
    when(
      socket.sendMessage(
        conversationId: 7,
        type: 'text',
        text: 'Hello',
        clientRequestId: 'request-1',
      ),
    ).thenThrow(StateError('ack timeout'));
    when(
      remote.sendMessage(
        conversationId: 7,
        type: 'text',
        text: 'Hello',
        clientRequestId: 'request-1',
      ),
    ).thenAnswer(
      (_) async => ChatMessageModel(
        chatId: 91,
        conversationId: 7,
        userName: 'Me',
        userId: 12,
        textMessage: 'Hello',
        createdAt: DateTime.utc(2026, 7, 30),
        clientRequestId: 'request-1',
      ),
    );
    final repository = ChatRepositoryImpl(
      socketDataSource: socket,
      remoteDataSource: remote,
      networkInfo: network,
    );

    final result = await repository.sendMessage(
      conversationId: 7,
      text: 'Hello',
      clientRequestId: 'request-1',
    );

    expect(result.isRight(), isTrue);
    verify(
      remote.sendMessage(
        conversationId: 7,
        type: 'text',
        text: 'Hello',
        clientRequestId: 'request-1',
      ),
    ).called(1);
  });
}
