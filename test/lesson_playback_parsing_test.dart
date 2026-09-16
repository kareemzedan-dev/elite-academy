import 'package:elite_academy/features/learning/data/models/lesson_model.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Lesson playback from Bunny CDN URL', () {
    test('derives videoId and plays via Bunny player (no blocking)', () {
      const url =
          'https://vz-fc06ff8f-bd5.b-cdn.net/56684917-7ce9-4b3e-9b56-c57aae8f388f/playlist.m3u8';

      expect(
        extractBunnyVideoIdFromUrl(url),
        '56684917-7ce9-4b3e-9b56-c57aae8f388f',
      );

      final playback = resolveLessonPlayback(videoUrl: url);
      expect(playback.usesBunnyPlayer, isTrue);
      expect(playback.bunny!.videoId, '56684917-7ce9-4b3e-9b56-c57aae8f388f');
      expect(playback.bunny!.playlistUrl, url);
      expect(playback.usesDirectPlayer, isFalse);
      expect(playback.isUnavailable, isFalse);
    });

    test('uses playlistUrl nested on video when videoUrl is absent', () {
      final lesson = LessonModel.fromJson({
        '_id': 'l2',
        'title': 'Intro',
        'video': {
          'playlistUrl':
              'https://vz-fc06ff8f-bd5.b-cdn.net/56684917-7ce9-4b3e-9b56-c57aae8f388f/playlist.m3u8',
        },
      });
      expect(lesson.videoUrl, contains('playlist.m3u8'));
      final playback = resolveLessonPlayback(videoUrl: lesson.videoUrl);
      expect(playback.usesBunnyPlayer, isTrue);
    });

    test('parses nested video object when provided', () {
      final lesson = LessonModel.fromJson({
        '_id': 'l1',
        'title': 'Intro',
        'videoUrl':
            'https://vz-fc06ff8f-bd5.b-cdn.net/56684917-7ce9-4b3e-9b56-c57aae8f388f/playlist.m3u8',
        'video': {
          'provider': 'bunny',
          'videoId': '56684917-7ce9-4b3e-9b56-c57aae8f388f',
          'libraryId': '459123',
          'embedUrl':
              'https://iframe.mediadelivery.net/embed/459123/56684917-7ce9-4b3e-9b56-c57aae8f388f',
        },
      });

      final playback = resolveLessonPlayback(
        videoUrl: lesson.videoUrl,
        bunnyVideoId: lesson.bunnyVideoId,
        bunnyLibraryId: lesson.bunnyLibraryId,
        embedUrl: lesson.embedUrl,
      );

      expect(playback.usesBunnyPlayer, isTrue);
      expect(playback.bunny!.preferOfficialEmbed, isTrue);
      expect(playback.bunny!.libraryId, 459123);
    });

    test('every video URL yields a thumbnail src', () {
      const url =
          'https://vz-fc06ff8f-bd5.b-cdn.net/56684917-7ce9-4b3e-9b56-c57aae8f388f/playlist.m3u8';
      expect(
        deriveBunnyThumbnailUrl(url),
        'https://vz-fc06ff8f-bd5.b-cdn.net/56684917-7ce9-4b3e-9b56-c57aae8f388f/thumbnail.jpg',
      );
      expect(resolveVideoThumbnail(videoUrl: url), contains('thumbnail.jpg'));
      expect(
        parseLessonThumbnailFromMap({'title': 'No video'}),
        isNotEmpty,
      );
    });
  });
}
