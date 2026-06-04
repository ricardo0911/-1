import '../rules/library_type.dart';

class PlayerVideo {
  const PlayerVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.coverUrl,
    required this.videoUrl,
    required this.hlsUrl,
    required this.videoUrl480p,
    required this.videoUrl720p,
    required this.videoUrl1080p,
    required this.duration,
    required this.tags,
    required this.libraryType,
    required this.sourceUrl,
    required this.sourceSite,
    required this.playCount,
  });

  final int id;
  final String title;
  final String description;
  final String coverUrl;
  final String videoUrl;
  final String hlsUrl;
  final String videoUrl480p;
  final String videoUrl720p;
  final String videoUrl1080p;
  final int duration;
  final String tags;
  final LibraryType libraryType;
  final String sourceUrl;
  final String sourceSite;
  final int playCount;

  factory PlayerVideo.fromJson(Map<String, dynamic> json) {
    return PlayerVideo(
      id: _toInt(json['id']),
      title: _toString(json['title']),
      description: _toString(json['description']),
      coverUrl: _toString(json['coverUrl']),
      videoUrl: _toString(json['videoUrl']),
      hlsUrl: _toString(json['hlsUrl']),
      videoUrl480p: _toString(json['videoUrl480p']),
      videoUrl720p: _toString(json['videoUrl720p']),
      videoUrl1080p: _toString(json['videoUrl1080p']),
      duration: _toInt(json['duration']),
      tags: _toString(json['tags']),
      libraryType: LibraryType.fromValue(json['libraryType']?.toString()),
      sourceUrl: _toString(json['sourceUrl']),
      sourceSite: _toString(json['sourceSite']),
      playCount: _toInt(json['playCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'coverUrl': coverUrl,
      'videoUrl': videoUrl,
      'hlsUrl': hlsUrl,
      'videoUrl480p': videoUrl480p,
      'videoUrl720p': videoUrl720p,
      'videoUrl1080p': videoUrl1080p,
      'duration': duration,
      'tags': tags,
      'libraryType': libraryType.value,
      'sourceUrl': sourceUrl,
      'sourceSite': sourceSite,
      'playCount': playCount,
    };
  }

  String get preferredVideoUrl {
    return preferredVideoUrls.isEmpty ? '' : preferredVideoUrls.first;
  }

  List<String> get preferredVideoUrls {
    for (final candidate in <String>[
      videoUrl480p,
      videoUrl720p,
      hlsUrl,
      videoUrl,
      videoUrl1080p,
    ]) {
      final normalized = candidate.trim();
      if (normalized.isNotEmpty) {
        return <String>[normalized];
      }
    }
    return const <String>[];
  }

  static int _toInt(Object? value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _toString(Object? value) {
    return value?.toString().trim() ?? '';
  }
}
