import 'package:flutter_test/flutter_test.dart';
import 'package:vibetube_player_flutter/core/rules/library_type.dart';
import 'package:vibetube_player_flutter/core/rules/player_rules.dart';

void main() {
  group('PlayerRules.canPlay', () {
    test('study is always playable', () {
      expect(
        PlayerRules.canPlay(LibraryType.study, DateTime(2026, 6, 2, 23, 30)),
        isTrue,
      );
    });

    test('sport is playable before 07:00', () {
      expect(
        PlayerRules.canPlay(LibraryType.sport, DateTime(2026, 6, 2, 6, 59)),
        isTrue,
      );
    });

    test('sport is playable between 17:00 and 18:00', () {
      expect(
        PlayerRules.canPlay(LibraryType.sport, DateTime(2026, 6, 2, 17, 30)),
        isTrue,
      );
    });

    test('sport stops exactly at boundary times', () {
      expect(
        PlayerRules.canPlay(LibraryType.sport, DateTime(2026, 6, 2, 7, 0)),
        isFalse,
      );
      expect(
        PlayerRules.canPlay(LibraryType.sport, DateTime(2026, 6, 2, 18, 0)),
        isFalse,
      );
    });
  });
}
