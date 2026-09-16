import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/chat/data/models/chat_conversation_model.dart';
import 'package:elite_academy/features/chat/data/models/chat_message_model.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/notifications/data/models/notification_model.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';

/// Single app-wide Socket.IO connection for student chat realtime.
class ChatSocketDataSource {
  ChatSocketDataSource(this._tokenStorage);

  final TokenStorage _tokenStorage;

  io.Socket? _socket;
  String? _joinedConversationId;
  String? _connectedToken;
  bool _connecting = false;

  /// True after the first successful connect of the current socket lifetime.
  bool _hasConnectedOnce = false;

  /// Set on unexpected disconnect; consumed on next connect to detect reconnect.
  bool _wasPreviouslyConnected = false;

  /// When true, the next disconnect is from our own dispose — not a reconnect.
  bool _intentionalDisconnect = false;

  final _connectionController = StreamController<bool>.broadcast();
  final _messageNewController = StreamController<ChatMessage>.broadcast();
  final _messageFailedController =
      StreamController<ChatMessageFailedEvent>.broadcast();
  final _deliveredController = StreamController<ChatDeliveryEvent>.broadcast();
  final _seenController = StreamController<ChatSeenEvent>.broadcast();
  final _typingController = StreamController<ChatTypingEvent>.broadcast();
  final _conversationUpdatedController =
      StreamController<ChatConversation>.broadcast();
  final _reconnectController = StreamController<void>.broadcast();
  final _notificationNewController =
      StreamController<NotificationItem>.broadcast();

  Stream<bool> get connectionChanges => _connectionController.stream;
  Stream<ChatMessage> get messageNew => _messageNewController.stream;
  Stream<ChatMessageFailedEvent> get messageFailed =>
      _messageFailedController.stream;
  Stream<ChatDeliveryEvent> get messageDelivered => _deliveredController.stream;
  Stream<ChatSeenEvent> get messageSeen => _seenController.stream;
  Stream<ChatTypingEvent> get typingEvents => _typingController.stream;
  Stream<ChatConversation> get conversationUpdated =>
      _conversationUpdatedController.stream;
  Stream<void> get reconnectHooks => _reconnectController.stream;
  Stream<NotificationItem> get notificationNew =>
      _notificationNewController.stream;

  bool get isConnected => _socket?.connected == true;
  String? get joinedConversationId => _joinedConversationId;

  Future<void> connect() async {
    final token = _tokenStorage.token;
    if (token == null || token.isEmpty) {
      debugPrint('[ChatSocket] skip connect — no token');
      return;
    }

    if (_socket?.connected == true && _connectedToken == token) {
      debugPrint('[ChatSocket] already connected');
      return;
    }
    if (_connecting) return;
    _connecting = true;

    try {
      await disconnect(clearJoined: false, resetConnectionFlags: false);

      final url = ApiConstants.socketBaseUrl;
      debugPrint('[ChatSocket] connecting to $url');

      final socket = io.io(
        url,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .enableForceNew()
            .enableReconnection()
            .setReconnectionAttempts(999999)
            .setReconnectionDelay(1000)
            .setAuth({'token': token})
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .build(),
      );

      _socket = socket;
      _connectedToken = token;
      _bindHandlers(socket);
      socket.connect();
    } finally {
      _connecting = false;
    }
  }

  void _bindHandlers(io.Socket socket) {
    socket.onConnect((_) {
      debugPrint('[ChatSocket] connected sid=${socket.id}');
      _connectionController.add(true);

      final joinId = _joinedConversationId;
      if (joinId != null && joinId.isNotEmpty) {
        // Re-join after connect/reconnect. Deduped inside joinConversation.
        joinConversation(joinId, force: true);
      }

      final isReconnect = _wasPreviouslyConnected;
      _wasPreviouslyConnected = false;
      _hasConnectedOnce = true;

      if (isReconnect) {
        debugPrint('[ChatSocket] real reconnect — notifying recover hook');
        _reconnectController.add(null);
      } else {
        debugPrint('[ChatSocket] initial connect — skip recover hook');
      }
    });

    socket.onDisconnect((reason) {
      debugPrint('[ChatSocket] disconnected reason=$reason');
      if (!_intentionalDisconnect && _hasConnectedOnce) {
        _wasPreviouslyConnected = true;
      }
      _intentionalDisconnect = false;
      _connectionController.add(false);
    });

    socket.onConnectError((error) {
      debugPrint('[ChatSocket] connect_error=$error');
      _connectionController.add(false);
    });

    socket.onReconnect((attempt) {
      debugPrint('[ChatSocket] reconnect attempt=$attempt');
    });

    socket.on('message:new', (data) {
      debugPrint('[ChatRealtime] message:new raw=$data');
      final map = _asMap(data);
      if (map == null) return;

      // Live contract: { conversationId, message: ChatMessage }
      final nested = map['message'];
      final messageMap = _asMap(nested) ??
          (map.containsKey('_id') || map.containsKey('clientMessageId')
              ? map
              : null);
      if (messageMap == null) {
        debugPrint('[ChatRealtime] message:new missing nested message');
        return;
      }

      try {
        final parsed = ChatMessageModel.fromJson(messageMap);
        debugPrint(
          '[ChatMessage] parsed id=${parsed.id} '
          'clientMessageId=${parsed.clientMessageId}',
        );
        _messageNewController.add(parsed);
      } catch (e) {
        debugPrint('[ChatRealtime] message:new parse error $e');
      }
    });

    socket.on('message:failed', (data) {
      debugPrint('[ChatRealtime] message:failed raw=$data');
      final map = _asMap(data) ?? const {};
      final clientMessageId =
          (map['clientMessageId'] ?? map['client_message_id'] ?? '')
              .toString();
      if (clientMessageId.isEmpty) return;
      _messageFailedController.add(
        ChatMessageFailedEvent(
          clientMessageId: clientMessageId,
          error: (map['error'] ??
                  map['message'] ??
                  map['reason'] ??
                  map['code'])
              ?.toString(),
          messageId: (map['messageId'] ?? map['_id'] ?? map['id'])?.toString(),
        ),
      );
    });

    socket.on('message:delivered', (data) {
      debugPrint('[ChatRealtime] message:delivered raw=$data');
      final map = _asMap(data) ?? const {};
      // Support both flat and nested message envelopes.
      final nested = _asMap(map['message']);
      final source = nested ?? map;
      _deliveredController.add(
        ChatDeliveryEvent(
          messageId:
              (source['messageId'] ?? source['_id'] ?? source['id'])?.toString(),
          clientMessageId: source['clientMessageId']?.toString(),
          conversationId:
              (map['conversationId'] ?? source['conversationId'])?.toString(),
          deliveredAt: DateTime.tryParse(
            (source['deliveredAt'] ?? map['deliveredAt'])?.toString() ?? '',
          ),
        ),
      );
    });

    socket.on('message:seen', (data) {
      debugPrint('[ChatRealtime] message:seen raw=$data');
      final map = _asMap(data) ?? const {};
      final idsRaw = map['messageIds'] ?? map['ids'];
      final ids = <String>[];
      if (idsRaw is List) {
        for (final e in idsRaw) {
          final s = e?.toString();
          if (s != null && s.isNotEmpty) ids.add(s);
        }
      }
      final upTo = (map['upToMessageId'] ?? map['messageId'] ?? map['_id'])
          ?.toString();
      _seenController.add(
        ChatSeenEvent(
          conversationId: map['conversationId']?.toString(),
          upToMessageId: (upTo != null && upTo.isNotEmpty) ? upTo : null,
          readAt: DateTime.tryParse(map['readAt']?.toString() ?? ''),
          messageIds: ids,
        ),
      );
    });

    socket.on('typing:start', (data) {
      debugPrint('[ChatTyping] start raw=$data');
      final map = _asMap(data) ?? const {};
      final conversationId = (map['conversationId'] ??
              map['conversation_id'] ??
              _joinedConversationId ??
              '')
          .toString();
      if (conversationId.isEmpty) return;
      _typingController.add(
        ChatTypingEvent(
          conversationId: conversationId,
          isTyping: true,
          senderType: map['senderType']?.toString(),
        ),
      );
    });

    socket.on('typing:stop', (data) {
      debugPrint('[ChatTyping] stop raw=$data');
      final map = _asMap(data) ?? const {};
      final conversationId = (map['conversationId'] ??
              map['conversation_id'] ??
              _joinedConversationId ??
              '')
          .toString();
      if (conversationId.isEmpty) return;
      _typingController.add(
        ChatTypingEvent(
          conversationId: conversationId,
          isTyping: false,
          senderType: map['senderType']?.toString(),
        ),
      );
    });

    socket.on('conversation:updated', (data) {
      debugPrint('[ChatRealtime] conversation:updated raw=$data');
      final map = _asMap(data);
      if (map == null) return;
      try {
        final nested = _asMap(map['conversation']) ?? map;
        _conversationUpdatedController.add(
          ChatConversationModel.fromJson(nested),
        );
      } catch (e) {
        debugPrint('[ChatRealtime] conversation:updated parse error $e');
      }
    });

    socket.on('notification:new', (data) {
      final map = _asMap(data);
      if (map == null) return;
      try {
        final nested = _asMap(map['notification']) ?? map;
        final item = NotificationModel.fromJson(nested);
        if (item.id.isEmpty) return;
        debugPrint('[NotificationDebug] notification:new id=${item.id}');
        _notificationNewController.add(item);
      } catch (e) {
        debugPrint('[NotificationDebug] notification:new parse error $e');
      }
    });
  }

  void joinConversation(String conversationId, {bool force = false}) {
    final id = conversationId.trim();
    if (id.isEmpty) return;

    final alreadyJoinedSame =
        _joinedConversationId == id && isConnected && !force;
    _joinedConversationId = id;

    final socket = _socket;
    if (socket == null || !socket.connected) {
      debugPrint(
        '[ChatSocket] join deferred until connect conversationId=$id',
      );
      return;
    }
    if (alreadyJoinedSame) {
      debugPrint('[ChatSocket] skip duplicate conversation:join $id');
      return;
    }

    final payload = <String, dynamic>{'conversationId': id};
    debugPrint('[ChatSocket] emit conversation:join FULL payload=$payload');
    socket.emit('conversation:join', payload);
  }

  void leaveConversation(String conversationId) {
    final socket = _socket;
    final id = conversationId.trim();
    if (socket != null && socket.connected && id.isNotEmpty) {
      debugPrint('[ChatSocket] emit conversation:leave $id');
      socket.emit('conversation:leave', {'conversationId': id});
    }
    if (_joinedConversationId == id) {
      _joinedConversationId = null;
    }
  }

  void sendText({
    required String conversationId,
    required String message,
    required String clientMessageId,
  }) {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      throw StateError('Socket not connected');
    }

    final convId = conversationId.trim();
    final text = message.trim();
    final clientId = clientMessageId.trim();
    if (text.isEmpty || clientId.isEmpty) {
      throw StateError(
        'Invalid message:send fields '
        'messageEmpty=${text.isEmpty} '
        'clientMessageIdEmpty=${clientId.isEmpty}',
      );
    }
    if (convId.isEmpty &&
        (_joinedConversationId == null || _joinedConversationId!.isEmpty)) {
      throw StateError('Invalid message:send — not joined to a conversation');
    }
    // Ensure we are joined before send (live room-scoped contract).
    if (convId.isNotEmpty) {
      joinConversation(convId);
    }

    // Live contract requires conversationId on message:send (AsyncAPI).
    // Room membership still comes from conversation:join.
    final payload = <String, dynamic>{
      'conversationId': convId.isNotEmpty ? convId : _joinedConversationId,
      'message': text,
      'clientMessageId': clientId,
    };

    debugPrint(
      '[ChatSocket] message:send FULL payload=${jsonEncode(payload)} '
      '(joinedConversationId=${_joinedConversationId})',
    );
    socket.emit('message:send', payload);
  }

  void emitTypingStart(String conversationId) {
    final socket = _socket;
    if (socket == null || !socket.connected) return;
    debugPrint('[ChatTyping] emit typing:start');
    socket.emit('typing:start', {'conversationId': conversationId.trim()});
  }

  void emitTypingStop(String conversationId) {
    final socket = _socket;
    if (socket == null || !socket.connected) return;
    debugPrint('[ChatTyping] emit typing:stop');
    socket.emit('typing:stop', {'conversationId': conversationId.trim()});
  }

  void emitMessageSeen({
    required String conversationId,
    String? upToMessageId,
  }) {
    final socket = _socket;
    if (socket == null || !socket.connected) return;

    final upTo = upToMessageId?.trim();
    if (upTo == null || upTo.isEmpty) {
      debugPrint(
        '[ChatRead] skip message:seen — no upToMessageId available',
      );
      return;
    }

    final payload = <String, dynamic>{
      'conversationId': conversationId.trim(),
      'upToMessageId': upTo,
    };
    debugPrint('[ChatRead] emit message:seen FULL payload=$payload');
    socket.emit('message:seen', payload);
  }

  Future<void> disconnect({
    bool clearJoined = true,
    bool resetConnectionFlags = true,
  }) async {
    final socket = _socket;
    _socket = null;
    _connectedToken = null;
    if (clearJoined) _joinedConversationId = null;
    if (resetConnectionFlags) {
      _hasConnectedOnce = false;
      _wasPreviouslyConnected = false;
    }
    if (socket == null) return;
    try {
      _intentionalDisconnect = true;
      socket.clearListeners();
      socket.dispose();
    } catch (e) {
      _intentionalDisconnect = false;
      debugPrint('[ChatSocket] disconnect error $e');
    }
    _connectionController.add(false);
  }

  Future<void> dispose() async {
    await disconnect();
    await _connectionController.close();
    await _messageNewController.close();
    await _messageFailedController.close();
    await _deliveredController.close();
    await _seenController.close();
    await _typingController.close();
    await _conversationUpdatedController.close();
    await _reconnectController.close();
    await _notificationNewController.close();
  }

  Map<String, dynamic>? _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    return null;
  }
}
