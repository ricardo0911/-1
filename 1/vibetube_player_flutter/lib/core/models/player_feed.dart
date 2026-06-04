import '../rules/library_type.dart';
import 'player_video.dart';

class PlayerFeed {
  const PlayerFeed({
    required this.status,
    required this.currentTime,
    required this.debugOverrideApplied,
    required this.allowedLibraryTypes,
    required this.videos,
  });

  final String status;
  final DateTime? currentTime;
  final bool debugOverrideApplied;
  final Set<LibraryType> allowedLibraryTypes;
  final List<PlayerVideo> videos;

  factory PlayerFeed.fromJson(Map<String, dynamic> json) {
    final rawAllowed =
        json['allowedLibraryTypes'] as List<dynamic>? ?? const [];
    final rawVideos = json['videos'] as List<dynamic>? ?? const [];

    return PlayerFeed(
      status: json['status']?.toString() ?? 'unknown',
      currentTime: _parseDateTime(json['currentTime']?.toString()),
      debugOverrideApplied: json['debugOverrideApplied'] == true,
      allowedLibraryTypes: rawAllowed
          .map((item) => LibraryType.fromValue(item?.toString()))
          .where((item) => item != LibraryType.unknown)
          .toSet(),
      videos: rawVideos
          .whereType<Map<String, dynamic>>()
          .map(PlayerVideo.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'status': status,
      'currentTime': currentTime?.toIso8601String(),
      'debugOverrideApplied': debugOverrideApplied,
      'allowedLibraryTypes': allowedLibraryTypes
          .map((item) => item.value)
          .toList(growable: false),
      'videos': videos.map((item) => item.toJson()).toList(growable: false),
    };
  }

  static DateTime? _parseDateTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(value.trim().replaceFirst(' ', 'T'));
  }
}
