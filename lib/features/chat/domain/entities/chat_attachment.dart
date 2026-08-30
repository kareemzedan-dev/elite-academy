enum ChatAttachmentKind { image, video, document, audio, voice }

class ChatAttachment {
  const ChatAttachment({
    required this.kind,
    required this.url,
    this.fileName,
    this.fileSizeKB,
    this.mimeType,
    this.durationSeconds,
  });

  final ChatAttachmentKind kind;
  final String url;
  final String? fileName;
  final int? fileSizeKB;
  final String? mimeType;
  final double? durationSeconds;

  bool get isImage => kind == ChatAttachmentKind.image;
  bool get isVideo => kind == ChatAttachmentKind.video;
  bool get isDocument => kind == ChatAttachmentKind.document;
  bool get isAudio => kind == ChatAttachmentKind.audio;
  bool get isVoice => kind == ChatAttachmentKind.voice;
  bool get isPlayableAudio => isAudio || isVoice;

  ChatAttachment copyWith({
    ChatAttachmentKind? kind,
    String? url,
    String? fileName,
    int? fileSizeKB,
    String? mimeType,
    double? durationSeconds,
  }) {
    return ChatAttachment(
      kind: kind ?? this.kind,
      url: url ?? this.url,
      fileName: fileName ?? this.fileName,
      fileSizeKB: fileSizeKB ?? this.fileSizeKB,
      mimeType: mimeType ?? this.mimeType,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }
}
