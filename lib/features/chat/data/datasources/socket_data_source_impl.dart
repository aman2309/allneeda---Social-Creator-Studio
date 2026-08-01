import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/socket_service.dart';
import '../../domain/entities/chat_message.dart';
import '../models/chat_message_model.dart';
import 'socket_data_source.dart';

class SocketDataSourceImpl implements SocketDataSource {
  SocketDataSourceImpl(this._socket);

  final SocketService _socket;

  @override
  bool get isConnected => _socket.isConnected;

  @override
  Future<void> connect() => _socket.connect();

  @override
  Future<void> disconnect() => _socket.disconnect();

  @override
  Future<void> joinConversation(int conversationId) async {
    final ack = await _socket.emitWithAck('conversation:join', {
      'conversationId': conversationId,
    });
    if (ack['success'] != true) {
      throw ServerException(
        ack['message']?.toString() ?? 'Unable to join conversation',
      );
    }
  }

  @override
  void leaveConversation(int conversationId) {
    if (!_socket.isConnected) return;
    _socket.emit('conversation:leave', {'conversationId': conversationId});
  }

  @override
  Future<int?> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  }) async {
    final ack = await _socket.emitWithAck('message:send', {
      'conversationId': conversationId,
      'type': type,
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
      if (mediaUrl != null && mediaUrl.trim().isNotEmpty)
        'mediaUrl': mediaUrl.trim(),
      if (replyTo != null) 'replyTo': replyTo,
      if (clientRequestId != null) 'clientRequestId': clientRequestId,
    });
    if (ack['success'] != true) {
      throw ServerException(
        ack['message']?.toString() ?? 'Unable to send message',
      );
    }
    final data = ack['data'];
    if (data is Map) {
      return _asInt(data['Message_id']);
    }
    return null;
  }

  @override
  void sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  }) {
    _socket.emit('message:typing', {
      'conversationId': conversationId,
      'isTyping': isTyping,
    });
  }

  @override
  Future<void> markRead(int conversationId) async {
    final ack = await _socket.emitWithAck('message:read', {
      'conversationId': conversationId,
    });
    if (ack['success'] != true) {
      throw ServerException(
        ack['message']?.toString() ?? 'Unable to mark messages as read',
      );
    }
  }

  @override
  Stream<ChatMessage> receiveMessage() {
    return _socket.messageStream.map(ChatMessageModel.fromJson);
  }

  @override
  Stream<Map<String, dynamic>> conversationUpdated() =>
      _socket.conversationUpdatedStream;

  @override
  Stream<Map<String, dynamic>> userTyping() => _socket.typingStream;

  @override
  Stream<Map<String, dynamic>> readAcknowledged() => _socket.readAckStream;

  @override
  Stream<Map<String, dynamic>> messageDeleted() => _socket.messageDeletedStream;

  @override
  Stream<Map<String, dynamic>> messageDelivered() =>
      _socket.messageDeliveredStream;

  @override
  Stream<Map<String, dynamic>> messageReaction() =>
      _socket.messageReactionStream;

  @override
  Stream<Map<String, dynamic>> conversationDeleted() =>
      _socket.conversationDeletedStream;

  @override
  Stream<Map<String, dynamic>> memberRoleChanged() =>
      _socket.memberRoleChangedStream;

  @override
  Stream<Map<String, dynamic>> groupMetadataUpdated() =>
      _socket.groupMetadataUpdatedStream;

  @override
  Stream<bool> connectionStatus() => _socket.connectionStatusStream;

  @override
  Stream<String> errors() => _socket.errorStream;

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
