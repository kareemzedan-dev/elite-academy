import 'package:elite_academy/core/config/bunny_stream_config.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_playback_source.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_video_url.dart';

/// Builds a [LessonPlaybackSource] from the lesson `videoUrl` (and optional
/// Bunny fields if the API ever includes them).
///
/// From a CDN URL such as:
/// `https://vz-….b-cdn.net/{videoGuid}/playlist.m3u8`
/// we derive [videoGuid] and play via Bunny Stream Player. Library id cannot
/// be derived from the CDN host; when [BunnyStreamConfig.libraryId] is set we
/// use the official iframe embed, otherwise HLS inside Bunny's player origin
/// (required because the CDN enforces Referer hotlink protection).
LessonPlaybackSource resolveLessonPlayback({
  String? videoUrl,
  Map<String, dynamic>? lessonJson,
  int? bunnyLibraryId,
  String? bunnyVideoId,
  String? playbackToken,
  int? expires,
  String? embedUrl,
}) {
  final json = lessonJson ?? const <String, dynamic>{};
  final videoMap = _asMap(json['video']);
  final bunnyMap = _asMap(json['bunny'] ?? json['bunnyStream']);

  final resolvedDirect = resolveLessonVideoUrl(
    _firstNonEmpty([
      videoMap?['signedPlaylistUrl']?.toString(),
      videoMap?['playlistUrl']?.toString(),
      json['signedPlaylistUrl']?.toString(),
      json['playlistUrl']?.toString(),
      videoUrl,
      videoMap?['url']?.toString(),
    ]),
  );

  final resolvedEmbed = _firstNonEmpty([
    embedUrl,
    videoMap?['embedUrl']?.toString(),
    json['embedUrl']?.toString(),
    json['playbackEmbedUrl']?.toString(),
    json['bunnyEmbedUrl']?.toString(),
    bunnyMap?['embedUrl']?.toString(),
  ]);

  final resolvedVideoId = _firstNonEmpty([
    bunnyVideoId,
    videoMap?['videoId']?.toString(),
    videoMap?['videoGuid']?.toString(),
    videoMap?['id']?.toString(),
    json['bunnyVideoId']?.toString(),
    json['videoGuid']?.toString(),
    json['videoId']?.toString(),
    json['bunny_video_id']?.toString(),
    bunnyMap?['videoId']?.toString(),
    bunnyMap?['id']?.toString(),
    extractBunnyVideoIdFromUrl(resolvedDirect),
    extractBunnyVideoIdFromUrl(videoUrl),
    extractBunnyVideoIdFromUrl(resolvedEmbed),
  ]);

  final resolvedLibraryId = _firstPositiveInt([
    bunnyLibraryId,
    videoMap?['libraryId'],
    json['bunnyLibraryId'],
    json['libraryId'],
    json['bunny_library_id'],
    bunnyMap?['libraryId'],
    BunnyStreamConfig.libraryId,
    extractBunnyLibraryIdFromEmbedUrl(resolvedEmbed),
  ]);

  final resolvedToken = _firstNonEmpty([
    playbackToken,
    videoMap?['playbackToken']?.toString(),
    videoMap?['token']?.toString(),
    json['playbackToken']?.toString(),
    json['embedToken']?.toString(),
    bunnyMap?['token']?.toString(),
    bunnyMap?['playbackToken']?.toString(),
  ]);

  final resolvedExpires = _firstPositiveInt([
    expires,
    videoMap?['expires'],
    videoMap?['tokenExpires'],
    json['expires'],
    json['tokenExpires'],
    json['playbackExpires'],
    bunnyMap?['expires'],
  ]);

  final isBunnyCdn = resolvedDirect != null && isBunnyStreamUrl(resolvedDirect);

  BunnyEmbedPlayback? bunny;
  if (resolvedEmbed != null ||
      isBunnyCdn ||
      (resolvedVideoId != null && resolvedLibraryId != null)) {
    bunny = BunnyEmbedPlayback(
      videoId: resolvedVideoId ?? '',
      libraryId: resolvedLibraryId ?? 0,
      token: resolvedToken,
      expires: resolvedExpires,
      embedUrl: resolvedEmbed,
      playlistUrl: isBunnyCdn ? resolvedDirect : null,
    );
    if (!bunny.isPlayable) {
      bunny = null;
    }
  }

  // Bunny CDN streams go through the Bunny player WebView — not ExoPlayer.
  final directForVideoPlayer =
      (bunny != null || isBunnyCdn) ? null : resolvedDirect;

  return LessonPlaybackSource(
    bunny: bunny,
    directUrl: directForVideoPlayer,
  );
}

/// Extracts Bunny video GUID from CDN or embed URLs.
String? extractBunnyVideoIdFromUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null) return null;

  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return null;

  // iframe.mediadelivery.net/embed/{libraryId}/{videoId}
  if (uri.host.toLowerCase().contains('mediadelivery.net') &&
      segments.length >= 3 &&
      (segments.first.toLowerCase() == 'embed' ||
          segments.first.toLowerCase() == 'play')) {
    final id = segments[2];
    return _looksLikeGuid(id) ? id : null;
  }

  // vz-*.b-cdn.net/{videoId}/playlist.m3u8
  if (_isBunnyCdnHost(uri.host)) {
    final id = segments.first;
    return _looksLikeGuid(id) ? id : null;
  }

  return null;
}

int? extractBunnyLibraryIdFromEmbedUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null) return null;
  if (!uri.host.toLowerCase().contains('mediadelivery.net')) return null;
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length < 2) return null;
  final kind = segments.first.toLowerCase();
  if (kind != 'embed' && kind != 'play') return null;
  return int.tryParse(segments[1]);
}

bool isBunnyStreamUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return false;
  final uri = Uri.tryParse(value);
  if (uri == null) return false;
  final host = uri.host.toLowerCase();
  return _isBunnyCdnHost(host) || host.contains('mediadelivery.net');
}

bool isUnsignedBunnyHlsUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  if (!_isBunnyCdnHost(uri.host)) return false;
  final path = uri.path.toLowerCase();
  if (!path.endsWith('.m3u8') && !path.contains('playlist')) return false;
  final q = uri.queryParameters;
  if (q.containsKey('token') ||
      q.containsKey('expires') ||
      q.containsKey('bcdn_token')) {
    return false;
  }
  return true;
}

bool _isBunnyCdnHost(String host) {
  final h = host.toLowerCase();
  return h.endsWith('.b-cdn.net');
}

bool _looksLikeGuid(String value) {
  final v = value.trim();
  return RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(v) ||
      RegExp(r'^[0-9a-fA-F-]{20,}$').hasMatch(v);
}

String? _firstNonEmpty(List<String?> values) {
  for (final value in values) {
    final trimmed = value?.trim();
    if (trimmed != null &&
        trimmed.isNotEmpty &&
        trimmed.toLowerCase() != 'null') {
      return trimmed;
    }
  }
  return null;
}

int? _firstPositiveInt(List<dynamic> values) {
  for (final value in values) {
    if (value == null) continue;
    final parsed = value is int
        ? value
        : value is num
            ? value.toInt()
            : int.tryParse(value.toString());
    if (parsed != null && parsed > 0) return parsed;
  }
  return null;
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

/// Bunny Stream poster: `{cdn}/{videoGuid}/thumbnail.jpg`.
String? deriveBunnyThumbnailUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme) return null;
  final host = uri.host.toLowerCase();
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return null;

  if (host.contains('mediadelivery.net') &&
      segments.length >= 3 &&
      (segments.first.toLowerCase() == 'embed' ||
          segments.first.toLowerCase() == 'play')) {
    return uri
        .replace(
          path: '/${segments[1]}/${segments[2]}/thumbnail.jpg',
          queryParameters: const <String, String>{},
        )
        .toString()
        .replaceFirst(RegExp(r'\?$'), '');
  }

  if (_isBunnyCdnHost(host) && _looksLikeGuid(segments.first)) {
    return uri
        .replace(
          path: '/${segments.first}/thumbnail.jpg',
          queryParameters: const <String, String>{},
        )
        .toString()
        .replaceFirst(RegExp(r'\?$'), '');
  }
  return null;
}

/// API poster, then Bunny CDN poster, then [fallbackAsset].
String resolveVideoThumbnail({
  String? apiThumbnail,
  String? videoUrl,
  String? bunnyVideoId,
  int? bunnyLibraryId,
  String? embedUrl,
  String fallbackAsset = 'assets/icons/video_thum.png',
}) {
  final api = apiThumbnail?.trim();
  if (api != null && api.isNotEmpty && api.toLowerCase() != 'null') {
    return resolveLessonVideoUrl(api) ?? api;
  }

  final derived =
      deriveBunnyThumbnailUrl(videoUrl) ?? deriveBunnyThumbnailUrl(embedUrl);
  if (derived != null) return derived;

  final guid = (bunnyVideoId ?? '').trim();
  final library = bunnyLibraryId ?? 0;
  if (guid.isNotEmpty && library > 0) {
    return 'https://iframe.mediadelivery.net/$library/$guid/thumbnail.jpg';
  }

  return fallbackAsset;
}

/// Reads lesson JSON (flat or nested `video` / `lesson`) and always returns a poster src.
String parseLessonThumbnailFromMap(Map<String, dynamic>? json) {
  if (json == null || json.isEmpty) {
    return resolveVideoThumbnail();
  }
  final videoMap = _asMap(json['video']);
  final nestedLesson = _asMap(json['lesson']);
  final bunnyMap = _asMap(json['bunny'] ?? json['bunnyStream']);
  return resolveVideoThumbnail(
    apiThumbnail: _firstNonEmpty([
      json['thumbnailUrl']?.toString(),
      json['posterUrl']?.toString(),
      json['poster']?.toString(),
      videoMap?['thumbnailUrl']?.toString(),
      videoMap?['thumbnail']?.toString(),
      videoMap?['poster']?.toString(),
      bunnyMap?['thumbnailUrl']?.toString(),
      bunnyMap?['thumbnail']?.toString(),
      nestedLesson?['thumbnailUrl']?.toString(),
    ]),
    videoUrl: _firstNonEmpty([
      json['videoUrl']?.toString(),
      json['video_url']?.toString(),
      videoMap?['signedPlaylistUrl']?.toString(),
      videoMap?['playlistUrl']?.toString(),
      videoMap?['url']?.toString(),
      nestedLesson?['videoUrl']?.toString(),
    ]),
    bunnyVideoId: _firstNonEmpty([
      json['bunnyVideoId']?.toString(),
      videoMap?['videoId']?.toString(),
      videoMap?['videoGuid']?.toString(),
      bunnyMap?['videoId']?.toString(),
      nestedLesson?['bunnyVideoId']?.toString(),
    ]),
    bunnyLibraryId: _firstPositiveInt([
      json['bunnyLibraryId'],
      videoMap?['libraryId'],
      bunnyMap?['libraryId'],
    ]),
    embedUrl: _firstNonEmpty([
      json['embedUrl']?.toString(),
      videoMap?['embedUrl']?.toString(),
      bunnyMap?['embedUrl']?.toString(),
      nestedLesson?['embedUrl']?.toString(),
    ]),
  );
}
