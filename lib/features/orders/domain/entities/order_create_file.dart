/// Local file to send with service order create as multipart `file`.
class OrderCreateFile {
  const OrderCreateFile({
    required this.path,
    required this.filename,
    this.fieldKey = 'file',
  });

  final String path;
  final String filename;
  final String fieldKey;
}
