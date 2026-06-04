import 'package:flutter_test/flutter_test.dart';
import 'package:vibetube_player_flutter/core/models/player_feed.dart';
import 'package:vibetube_player_flutter/core/models/player_video.dart';
import 'package:vibetube_player_flutter/core/rules/library_type.dart';

void main() {
  group('PlayerFeed serialization', () {
    test('round-trips through json without losing videos', () {
      const video = PlayerVideo(
        id: 7,
        title: 'demo',
        description: 'desc',
        coverUrl: 'http://example.com/cover.jpg',
        videoUrl: 'http://example.com/default.mp4',
        hlsUrl: 'http://example.com/hls/playlist.m3u8',
        videoUrl480p: 'http://example.com/480.mp4',
        videoUrl720p: 'http://example.com/720.mp4',
        videoUrl1080p: 'http://example.com/1080.mp4',
        duration: 12,
        tags: 'tag',
        libraryType: LibraryType.study,
        sourceUrl: 'http://example.com/source',
        sourceSite: 'bilibili',
        playCount: 3,
      );

      final original = PlayerFeed(
        status: 'ok',
        currentTime: DateTime(2026, 6, 4, 9, 30),
        debugOverrideApplied: false,
        allowedLibraryTypes: const <LibraryType>{LibraryType.study},
        videos: const <PlayerVideo>[video],
      );

      final restored = PlayerFeed.fromJson(original.toJson());

      expect(restored.status, 'ok');
      expect(restored.currentTime, DateTime(2026, 6, 4, 9, 30));
      expect(restored.allowedLibraryTypes, contains(LibraryType.study));
      expect(restored.videos, hasLength(1));
      expect(restored.videos.first.title, 'demo');
      expect(
        restored.videos.first.preferredVideoUrl,
        'http://example.com/480.mp4',
      );
    });
  });
}
