class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.debugNow,
    required this.showDebugPanel,
  });

  static const String _defaultApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://23.254.248.77:5002',
  );
  static const String _defaultDebugNow = String.fromEnvironment(
    'PLAYER_DEBUG_NOW',
    defaultValue: '',
  );
  static const bool _defaultShowDebugPanel = bool.fromEnvironment(
    'PLAYER_SHOW_DEBUG_PANEL',
    defaultValue: false,
  );

  final String apiBaseUrl;
  final String debugNow;
  final bool showDebugPanel;

  factory AppConfig.fromEnvironment() {
    final uri = Uri.base;
    final queryApiBaseUrl = uri.queryParameters['apiBaseUrl']?.trim() ?? '';
    final queryDebugNow = uri.queryParameters['debugNow']?.trim() ?? '';
    final showDebugPanel =
        _defaultShowDebugPanel || uri.queryParameters['debug'] == '1';

    return AppConfig(
      apiBaseUrl: _normalizeBaseUrl(
        queryApiBaseUrl.isNotEmpty ? queryApiBaseUrl : _defaultApiBaseUrl,
      ),
      debugNow: queryDebugNow.isNotEmpty ? queryDebugNow : _defaultDebugNow,
      showDebugPanel: showDebugPanel,
    );
  }

  Uri buildUri(String path, {String? debugNow}) {
    final resolved = debugNow ?? this.debugNow;
    final baseUri = Uri.parse(apiBaseUrl);
    final nextPath = path.startsWith('/') ? path : '/$path';
    final queryParameters = <String, String>{
      ...baseUri.queryParameters,
      if (resolved.trim().isNotEmpty) 'debugNow': resolved.trim(),
    };

    return baseUri.replace(
      path: '${baseUri.path.replaceFirst(RegExp(r'/$'), '')}$nextPath',
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
  }

  static String _normalizeBaseUrl(String value) {
    return value.trim().replaceFirst(RegExp(r'/$'), '');
  }
}
