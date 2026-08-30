import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';

/// Merge/dedupe helpers keyed by server `_id` and `clientMessageId`.
class ChatMessageMerger {
  const ChatMessageMerger._();

  static int indexOf(List<ChatMessage> messages, ChatMessage incoming) {
    for (var i = 0; i < messages.length; i++) {
      final existing = messages[i];
      if (_sameIdentity(existing, incoming)) return i;
    }
    return -1;
  }

  static bool _sameIdentity(ChatMessage a, ChatMessage b) {
    if (a.id.isNotEmpty &&
        !a.id.startsWith('local_') &&
        b.id.isNotEmpty &&
        !b.id.startsWith('local_') &&
        a.id == b.id) {
      return true;
    }
    final ca = a.clientMessageId;
    final cb = b.clientMessageId;
    if (ca != null &&
        ca.isNotEmpty &&
        cb != null &&
        cb.isNotEmpty &&
        ca == cb) {
      return true;
    }
    return false;
  }

  static ChatMessage preferServer(ChatMessage local, ChatMessage server) {
    return server.copyWith(
      deliveryStatus: _betterStatus(local.deliveryStatus, server.deliveryStatus),
      localFilePath: server.localFilePath ?? local.localFilePath,
      uploadProgress: null,
      clearUploadProgress: true,
      clearFailure: true,
    );
  }

  static ChatDeliveryStatus _betterStatus(
    ChatDeliveryStatus a,
    ChatDeliveryStatus b,
  ) {
    int rank(ChatDeliveryStatus s) {
      switch (s) {
        case ChatDeliveryStatus.failed:
          return 0;
        case ChatDeliveryStatus.sending:
          return 1;
        case ChatDeliveryStatus.sent:
          return 2;
        case ChatDeliveryStatus.delivered:
          return 3;
        case ChatDeliveryStatus.seen:
          return 4;
      }
    }

    return rank(a) >= rank(b) ? a : b;
  }

  /// Append or replace in-place. Returns a new list (oldest → newest).
  static List<ChatMessage> upsert(
    List<ChatMessage> current,
    ChatMessage incoming, {
    bool appendIfNew = true,
  }) {
    final index = indexOf(current, incoming);
    if (index >= 0) {
      final next = List<ChatMessage>.from(current);
      next[index] = preferServer(current[index], incoming);
      return next;
    }
    if (!appendIfNew) return current;
    return [...current, incoming];
  }

  static List<ChatMessage> mergeOlderPage(
    List<ChatMessage> current,
    List<ChatMessage> older,
  ) {
    final merged = <ChatMessage>[];
    for (final msg in older) {
      if (indexOf(merged, msg) < 0 && indexOf(current, msg) < 0) {
        merged.add(msg);
      }
    }
    for (final msg in current) {
      if (indexOf(merged, msg) < 0) merged.add(msg);
    }
    return merged;
  }

  static List<ChatMessage> mergeRecovered(
    List<ChatMessage> current,
    List<ChatMessage> recovered,
  ) {
    var next = List<ChatMessage>.from(current);
    for (final msg in recovered) {
      next = upsert(next, msg);
    }
    next.sort((a, b) {
      final aTime = a.sentAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.sentAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return aTime.compareTo(bTime);
    });
    return next;
  }
}
