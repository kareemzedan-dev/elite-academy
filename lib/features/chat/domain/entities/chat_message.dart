enum ChatMessageSender { user, support }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timeLabel,
  });

  final String id;
  final String text;
  final ChatMessageSender sender;
  final String timeLabel;

  bool get isFromUser => sender == ChatMessageSender.user;
}
