import '../models/player_video.dart';
import '../rust/rust_player_rules.dart';
import 'library_type.dart';

class PlayerRules {
  PlayerRules._();

  static const List<String> debugTimePresets = <String>[
    '06:59',
    '07:00',
    '16:59',
    '17:00',
    '17:59',
    '18:00',
  ];

  static const RustRulesBridge _rust = RustRulesBridge();

  static bool canPlay(LibraryType type, DateTime at) {
    final minutes = minutesOfDay(at);
    return _rust.canPlay(type.code, minutes) ?? _canPlayPure(type, minutes);
  }

  static List<LibraryType> allowedLibraries(DateTime at) {
    final minutes = minutesOfDay(at);
    final mask = _rust.allowedLibraryMask(minutes);
    if (mask != null) {
      return LibraryType.values
          .where((type) {
            if (type == LibraryType.unknown) {
              return false;
            }
            return (mask & (1 << type.code)) != 0;
          })
          .toList(growable: false);
    }

    return LibraryType.values
        .where((type) {
          return type != LibraryType.unknown && _canPlayPure(type, minutes);
        })
        .toList(growable: false);
  }

  static List<PlayerVideo> filterPlayableVideos(
    List<PlayerVideo> videos,
    DateTime at, {
    Set<LibraryType>? allowedByBackend,
  }) {
    return videos
        .where((video) {
          final allowedInApp = canPlay(video.libraryType, at);
          final allowedByServer =
              allowedByBackend == null ||
              allowedByBackend.contains(video.libraryType);
          return allowedInApp && allowedByServer;
        })
        .toList(growable: false);
  }

  static int minutesOfDay(DateTime at) {
    return at.hour * 60 + at.minute;
  }

  static DateTime? parseDebugNow(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return null;
    }
    return DateTime.tryParse(normalized);
  }

  static String buildDebugNow(String time, {String date = '2026-06-02'}) {
    return '${date}T$time:00';
  }

  static bool _canPlayPure(LibraryType type, int minutes) {
    switch (type) {
      case LibraryType.study:
      case LibraryType.sleep:
        return true;
      case LibraryType.sport:
        final inMorningWindow = minutes >= 0 && minutes < 7 * 60;
        final inEveningWindow = minutes >= 17 * 60 && minutes < 18 * 60;
        return inMorningWindow || inEveningWindow;
      case LibraryType.unknown:
        return false;
    }
  }
}
