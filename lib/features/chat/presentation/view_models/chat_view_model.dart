import 'package:flutter/material.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  int _idCounter = 0;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isEmpty => _messages.isEmpty;

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final now = _formatNow();
    _messages = [
      ..._messages,
      ChatMessage(
        id: '${_idCounter++}',
        text: text,
        sender: ChatMessageSender.user,
        timeLabel: now,
      ),
    ];
    messageController.clear();
    notifyListeners();
    _scrollToBottom();

    // Demo support reply so both bubble styles appear after the first send.
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      _messages = [
        ..._messages,
        ChatMessage(
          id: '${_idCounter++}',
          text: 'أهلاً بك! كيف يمكنني مساعدتك اليوم؟',
          sender: ChatMessageSender.support,
          timeLabel: _formatNow(),
        ),
      ];
      notifyListeners();
      _scrollToBottom();
    });
  }

  /// Loads the reference conversation (optional demo).
  void loadDemoConversation() {
    _messages = const [
      ChatMessage(
        id: '1',
        text: 'مرحباً، أحتاج مساعدة بخصوص دورتي',
        sender: ChatMessageSender.user,
        timeLabel: '10:00 AM',
      ),
      ChatMessage(
        id: '2',
        text: 'أهلاً بك! كيف يمكنني مساعدتك اليوم؟',
        sender: ChatMessageSender.support,
        timeLabel: '10:00 AM',
      ),
      ChatMessage(
        id: '3',
        text: 'لا أستطيع فتح المحاضرة الثالثة',
        sender: ChatMessageSender.user,
        timeLabel: '10:00 AM',
      ),
      ChatMessage(
        id: '4',
        text: 'حسناً، هل يمكنك إخباري باسم الدورة؟',
        sender: ChatMessageSender.support,
        timeLabel: '10:00 AM',
      ),
    ];
    _idCounter = 10;
    notifyListeners();
    _scrollToBottom();
  }

  String _formatNow() {
    final t = TimeOfDay.now();
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
