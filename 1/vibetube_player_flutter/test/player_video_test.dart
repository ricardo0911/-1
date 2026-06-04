import 'package:flutter_test/flutter_test.dart';
import 'package:vibetube_player_flutter/core/models/player_video.dart';
import 'package:vibetube_player_flutter/core/rules/library_type.dart';

void main() {
  group('PlayerVideo.preferredVideoUrl', () {
    test('prefers low bitrate mp4 for steadier mobile playback', () {
      const video = PlayerVideo(
        id: 1,
        title: 'demo',
        description: '',
        coverUrl: '',
        videoUrl: 'http://example.com/default.mp4',
        hlsUrl: 'http://example.com/hls/playlist.m3u8',
        videoUrl480p: 'http://example.com/480.mp4',
        videoUrl720p: 'http://example.com/720.mp4',
        videoUrl1080p: 'http://example.com/1080.mp4',
        duration: 10,
        tags: '',
        libraryType: LibraryType.study,
        sourceUrl: '',
        sourceSite: '',
        playCount: 0,
      );

      expect(video.preferredVideoUrl, 'http://example.com/480.mp4');
      expect(video.preferredVideoUrls, <String>['http://example.com/480.mp4']);
    });

    test('falls back to lower bitrate mp4 when hls is unavailable', () {
      const video = PlayerVideo(
        id: 2,
        title: 'demo',
        description: '',
        coverUrl: '',
        videoUrl: 'http://example.com/default.mp4',
        hlsUrl: '',
        videoUrl480p: 'http://example.com/480.mp4',
        videoUrl720p: '',
        videoUrl1080p: 'http://example.com/1080.mp4',
        duration: 10,
        tags: '',
        libraryType: LibraryType.study,
        sourceUrl: '',
        sourceSite: '',
        playCount: 0,
      );

      expect(video.preferredVideoUrl, 'http://example.com/480.mp4');
    });

    test('uses a single fallback source to avoid repeated player rebuilds', () {
      const video = PlayerVideo(
        id: 3,
        title: 'demo',
        description: '',
        coverUrl: '',
        videoUrl: 'http://example.com/default.mp4',
        hlsUrl: 'http://example.com/hls/playlist.m3u8',
        videoUrl480p: '',
        videoUrl720p: '',
        videoUrl1080p: 'http://example.com/1080.mp4',
        duration: 10,
        tags: '',
        libraryType: LibraryType.study,
        sourceUrl: '',
        sourceSite: '',
        playCount: 0,
      );

      expect(video.preferredVideoUrls, <String>[
        'http://example.com/hls/playlist.m3u8',
      ]);
    });
  });
}
