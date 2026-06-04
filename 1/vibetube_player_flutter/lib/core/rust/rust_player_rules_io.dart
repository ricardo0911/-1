import 'dart:ffi';
import 'dart:io';

typedef _NativeCanPlay = Uint8 Function(Uint8, Uint16);
typedef _DartCanPlay = int Function(int, int);
typedef _NativeAllowedMask = Uint8 Function(Uint16);
typedef _DartAllowedMask = int Function(int);

class RustRulesBridge {
  const RustRulesBridge();

  static final DynamicLibrary? _library = _openLibrary();
  static final _DartCanPlay? _canPlay = _bindCanPlay();
  static final _DartAllowedMask? _allowedMask = _bindAllowedMask();

  bool get isAvailable =>
      _library != null && _canPlay != null && _allowedMask != null;

  bool? canPlay(int libraryTypeCode, int minutesOfDay) {
    final call = _canPlay;
    if (call == null) {
      return null;
    }
    return call(libraryTypeCode, minutesOfDay) != 0;
  }

  int? allowedLibraryMask(int minutesOfDay) {
    final call = _allowedMask;
    if (call == null) {
      return null;
    }
    return call(minutesOfDay);
  }

  static _DartCanPlay? _bindCanPlay() {
    final library = _library;
    if (library == null) {
      return null;
    }
    try {
      return library.lookupFunction<_NativeCanPlay, _DartCanPlay>(
        'player_is_library_playable',
      );
    } catch (_) {
      return null;
    }
  }

  static _DartAllowedMask? _bindAllowedMask() {
    final library = _library;
    if (library == null) {
      return null;
    }
    try {
      return library.lookupFunction<_NativeAllowedMask, _DartAllowedMask>(
        'player_allowed_library_mask',
      );
    } catch (_) {
      return null;
    }
  }

  static DynamicLibrary? _openLibrary() {
    try {
      if (Platform.isAndroid || Platform.isLinux) {
        return DynamicLibrary.open('libplayer_rules.so');
      }
      if (Platform.isMacOS) {
        return DynamicLibrary.open('libplayer_rules.dylib');
      }
      if (Platform.isWindows) {
        return DynamicLibrary.open('player_rules.dll');
      }
    } catch (_) {
      return null;
    }

    return null;
  }
}
