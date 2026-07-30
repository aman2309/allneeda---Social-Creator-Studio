import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_message.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/features/chat/domain/repositories/chat_repository.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/connect_chat.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/create_chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/get_chat_history.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/get_conversations.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/manage_chat_conversation.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/search_chat_users.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/search_chat_messages.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/send_message.dart';
import 'package:mr_amani_customer_app/features/chat/domain/usecases/send_typing_indicator.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';

import 'chat_provider_test.mocks.dart';

@GenerateNiceMocks([MockSpec<ChatRepository>()])
void main() {
  late MockChatRepository repository;
  late ChatProvider provider;

  setUp(() {
    repository = MockChatRepository();
    provider = ChatProvider(
      repository: repository,
      connectChat: ConnectChat(repository),
      createChatConversation: CreateChatConversation(repository),
      getConversations: GetConversations(repository),
      sendMessage: SendMessage(repository),
      getChatHistory: GetChatHistory(repository),
      manageChatConversation: ManageChatConversation(repository),
      searchChatUsers: SearchChatUsers(repository),
      searchChatMessages: SearchChatMessages(repository),
      sendTypingIndicator: SendTypingIndicator(repository),
      initialCurrentUserId: 12,
    );
  });

  tearDown(() => provider.dispose());

  test(
    'loads and merges subsequent conversation pages without duplicates',
    () async {
      final firstPage = List.generate(20, _conversation);
      final secondPage = [
        _conversation(19),
        _conversation(20),
        _conversation(21),
      ];
      when(
        repository.getConversations(currentUserId: 12, page: 1, limit: 20),
      ).thenAnswer((_) async => Right(firstPage));
      when(
        repository.getConversations(currentUserId: 12, page: 2, limit: 20),
      ).thenAnswer((_) async => Right(secondPage));

      await provider.loadConversations();
      final loadedMore = await provider.loadMoreConversations();

      expect(loadedMore, isTrue);
      expect(
        provider.conversations.map((item) => item.conversationId).toSet(),
        hasLength(22),
      );
      expect(provider.hasMoreConversations, isFalse);
    },
  );

  test('searches messages and exposes result state', () async {
    final result = [_message(91, minute: 91)];
    when(
      repository.searchMessages(
        conversationId: 7,
        query: 'invoice',
        page: 1,
        limit: 30,
      ),
    ).thenAnswer((_) async => Right(result));

    final success = await provider.searchMessages(7, ' invoice ');

    expect(success, isTrue);
    expect(provider.messageSearchQuery(7), 'invoice');
    expect(provider.messageSearchResults(7).single.chatId, 91);
  });

  test('delete for me rolls optimistic removal back on failure', () async {
    when(
      repository.getChatHistory(conversationId: 7, page: 1, limit: 30),
    ).thenAnswer((_) async => Right([_message(11, minute: 11)]));
    when(
      repository.deleteMessage(11, scope: 'self'),
    ).thenAnswer((_) async => const Left(ServerFailure(message: 'failed')));
    await provider.loadChatHistory(conversationId: 7);

    final success = await provider.deleteMessageForMe(7, 11);

    expect(success, isFalse);
    expect(provider.getMessagesForConversation(7).single.chatId, 11);
  });

  test(
    'loads older history pages, merges them, and removes duplicates',
    () async {
      final newest = List.generate(
        30,
        (index) => _message(index + 31, minute: index + 31),
      );
      final older = [
        ...List.generate(30, (index) => _message(index + 1, minute: index + 1)),
        _message(31, minute: 31),
      ];
      when(
        repository.getChatHistory(conversationId: 7, page: 1, limit: 30),
      ).thenAnswer((_) async => Right(newest));
      when(
        repository.getChatHistory(conversationId: 7, page: 2, limit: 30),
      ).thenAnswer((_) async => Right(older));

      await provider.loadChatHistory(conversationId: 7);
      final loadedMore = await provider.loadOlderChatHistory(7);
      final messages = provider.getMessagesForConversation(7);

      expect(loadedMore, isTrue);
      expect(messages, hasLength(60));
      expect(messages.first.chatId, 1);
      expect(messages.last.chatId, 60);
    },
  );
}

ChatConversation _conversation(int index) => ChatConversation(
  conversationId: index + 1,
  otherUserId: 100 + index,
  otherUserName: 'User $index',
  lastMessageTime: DateTime.utc(2026, 7, 1).add(Duration(minutes: index)),
);

ChatMessage _message(int id, {required int minute}) => ChatMessage(
  chatId: id,
  conversationId: 7,
  userName: 'User',
  userId: 42,
  textMessage: 'Message $id',
  createdAt: DateTime.utc(2026, 7, 1).add(Duration(minutes: minute)),
);
