/// Public Bunny Stream app settings.
///
/// Library ID is **not** a secret (it appears in every public embed URL).
/// Never put Bunny Library API keys / token security keys here.
class BunnyStreamConfig {
  BunnyStreamConfig._();

  /// Optional public library id: `--dart-define=BUNNY_LIBRARY_ID=123456`.
  /// When set, the official iframe embed player is preferred.
  static final int? libraryId = _parseLibraryId();

  /// Origin used as WebView [baseUrl] / Referer so Bunny CDN hotlink
  /// protection allows playlist + segment requests.
  static const String playerOrigin = 'https://iframe.mediadelivery.net';

  static int? _parseLibraryId() {
    const raw = String.fromEnvironment('BUNNY_LIBRARY_ID');
    if (raw.trim().isEmpty) return null;
    final parsed = int.tryParse(raw.trim());
    return (parsed != null && parsed > 0) ? parsed : null;
  }
}
