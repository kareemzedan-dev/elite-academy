import 'package:elite_academy/core/widgets/in_app_attachment_open.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('classifies attachment kinds from name and url', () {
    expect(
      InAppAttachmentOpen.kindOf(fileName: 'a.png', url: 'https://x/a.png'),
      InAppAttachmentKind.image,
    );
    expect(
      InAppAttachmentOpen.kindOf(fileName: 'clip.mp4', url: 'https://x/clip.mp4'),
      InAppAttachmentKind.video,
    );
    expect(
      InAppAttachmentOpen.kindOf(
        fileName: 'voice.m4a',
        url: 'https://x/voice.m4a',
      ),
      InAppAttachmentKind.audio,
    );
    expect(
      InAppAttachmentOpen.kindOf(
        fileName: 'notes.pdf',
        url: 'https://x/notes.pdf',
      ),
      InAppAttachmentKind.pdf,
    );
    expect(
      InAppAttachmentOpen.kindOf(
        fileName: 'CERT.pdf',
        url: 'https://res.cloudinary.com/demo/image/upload/v1/certificates/CERT.pdf',
      ),
      InAppAttachmentKind.pdf,
    );
    expect(
      InAppAttachmentOpen.kindOf(
        fileName: 'brief.docx',
        url: 'https://x/brief.docx',
      ),
      InAppAttachmentKind.document,
    );
  });
}
