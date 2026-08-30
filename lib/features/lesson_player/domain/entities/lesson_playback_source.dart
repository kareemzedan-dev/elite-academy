/// How a lesson video should be played in the app.
///
/// Bunny Stream CDN playlists are played through [BunnyStreamEmbedPlayer]
/// (official iframe when libraryId is known, otherwise HLS inside Bunny's
/// player origin so Referer hotlink rules allow the stream).
/// Never put Bunny Library API keys in the app.
class LessonPlaybackSource {
  const LessonPlaybackSource({
    this.bunny,
    this.directUrl,
  });

  final BunnyEmbedPlayback? bunny;

  /// Absolute http(s) URL for [video_player] (non-Bunny media).
  final String? directUrl;

  bool get usesBunnyPlayer => bunny != null && bunny!.isPlayable;

  bool get usesDirectPlayer =>
      !usesBunnyPlayer && directUrl != null && directUrl!.isNotEmpty;

  bool get isUnavailable => !usesBunnyPlayer && !usesDirectPlayer;

  bool get isMissingUrl => isUnavailable;
}

class BunnyEmbedPlayback {
  const BunnyEmbedPlayback({
    this.videoId = '',
    this.libraryId = 0,
    this.token,
    this.expires,
    this.embedUrl,
    this.playlistUrl,
  });

  /// Bunny Stream video GUID (derived from CDN path when possible).
  final String videoId;

  /// Bunny Stream library id (public; from config/API when available).
  final int libraryId;

  /// Optional embed view token from backend.
  final String? token;

  /// Unix seconds expiration for [token].
  final int? expires;

  /// Fully built embed URL (optional).
  final String? embedUrl;

  /// Bunny CDN HLS playlist (e.g. `…/playlist.m3u8`).
  final String? playlistUrl;

  bool get hasOfficialEmbed =>
      (embedUrl != null && embedUrl!.trim().isNotEmpty) ||
      (videoId.isNotEmpty && libraryId > 0);

  bool get hasPlaylist =>
      playlistUrl != null && playlistUrl!.trim().isNotEmpty;

  bool get isPlayable => hasOfficialEmbed || hasPlaylist;

  /// Prefer official iframe embed when library id / embed URL is available.
  bool get preferOfficialEmbed => hasOfficialEmbed;

  /// Official Bunny Stream iframe embed URL.
  String resolveEmbedUrl({double? startSeconds}) {
    final prebuilt = embedUrl?.trim();
    if (prebuilt != null && prebuilt.isNotEmpty) {
      return _withStartTime(prebuilt, startSeconds);
    }

    final uri = Uri.https(
      'iframe.mediadelivery.net',
      '/embed/$libraryId/$videoId',
      <String, String>{
        'autoplay': 'false',
        'preload': 'true',
        'responsive': 'true',
        if (token != null && token!.isNotEmpty) 'token': token!,
        if (expires != null && expires! > 0) 'expires': '$expires',
        if (startSeconds != null && startSeconds > 0)
          't': '${startSeconds.round()}s',
      },
    );
    return uri.toString();
  }

  static String _withStartTime(String url, double? startSeconds) {
    if (startSeconds == null || startSeconds <= 0) return url;
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    final params = Map<String, String>.from(uri.queryParameters);
    params.putIfAbsent('t', () => '${startSeconds.round()}s');
    return uri.replace(queryParameters: params).toString();
  }
}
