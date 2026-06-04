import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../app/app_config.dart';
import '../models/player_feed.dart';

class PlayerApiClient {
  PlayerApiClient({required this.config, http.Client? client})
    : _client = client ?? http.Client();

  final AppConfig config;
  final http.Client _client;

  Future<PlayerFeed> fetchFeed({String? debugNow}) async {
    final uri = config.buildUri('/player/feed', debugNow: debugNow);
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 30));
    final body = _decodeJson(response.bodyBytes);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw PlayerApiException(
        'Feed request failed with ${response.statusCode}.',
      );
    }

    if (body['success'] == false) {
      throw PlayerApiException(
        body['message']?.toString() ?? 'Feed request failed.',
      );
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const PlayerApiException('Feed payload is invalid.');
    }

    return PlayerFeed.fromJson(data);
  }

  Future<void> recordPlay(int videoId, {String? debugNow}) async {
    final uri = config.buildUri(
      '/player/videos/$videoId/play',
      debugNow: debugNow,
    );
    try {
      await _client.post(uri).timeout(const Duration(seconds: 10));
    } catch (_) {
      // Play count is best effort.
    }
  }

  Map<String, dynamic> _decodeJson(List<int> bytes) {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, dynamic>) {
      throw const PlayerApiException('Server response is invalid.');
    }
    return decoded;
  }
}

class PlayerApiException implements Exception {
  const PlayerApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
