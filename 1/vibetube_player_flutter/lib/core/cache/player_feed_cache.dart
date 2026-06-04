import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_feed.dart';

class PlayerFeedCache {
  static const String _feedKey = 'player.feed.cache.v1';

  Future<PlayerFeed?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_feedKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return PlayerFeed.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(PlayerFeed feed) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_feedKey, jsonEncode(feed.toJson()));
  }
}
