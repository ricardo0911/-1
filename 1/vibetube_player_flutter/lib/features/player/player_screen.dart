import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../app/app_config.dart';
import '../../core/cache/player_feed_cache.dart';
import '../../core/models/player_video.dart';
import '../../core/network/player_api_client.dart';
import '../../core/rules/player_rules.dart';
import 'widgets/feed_video_page.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({required this.config, super.key});

  final AppConfig config;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final PlayerApiClient _apiClient = PlayerApiClient(
    config: widget.config,
  );
  late final PlayerFeedCache _feedCache = PlayerFeedCache();
  late final PageController _pageController = PageController();

  final Set<int> _playReportedIds = <int>{};

  List<PlayerVideo> _videos = const <PlayerVideo>[];
  Object? _error;
  bool _isLoading = true;
  int _currentIndex = 0;
  String _debugNow = '';
  DateTime? _lastWheelSwitchAt;

  bool get _showDebugPanel => widget.config.showDebugPanel;

  @override
  void initState() {
    super.initState();
    _debugNow = widget.config.debugNow;
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    if (_debugNow.isEmpty) {
      await _restoreCachedFeed();
    }
    await _loadFeed();
  }

  Future<void> _loadFeed({String? debugNow}) async {
    final nextDebugNow = debugNow ?? _debugNow;
    setState(() {
      _isLoading = true;
      if (_videos.isEmpty) {
        _error = null;
      }
    });

    try {
      final feed = await _apiClient.fetchFeed(debugNow: nextDebugNow);
      final effectiveTime = _resolveRuleTime(
        nextDebugNow,
        fallback: feed.currentTime,
      );
      final videos = PlayerRules.filterPlayableVideos(
        feed.videos,
        effectiveTime,
        allowedByBackend: feed.allowedLibraryTypes,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _videos = videos;
        _debugNow = nextDebugNow;
        _currentIndex = videos.isEmpty
            ? 0
            : _clampIndex(_currentIndex, videos.length - 1);
        _error = null;
        _isLoading = false;
      });

      if (nextDebugNow.isEmpty && !feed.debugOverrideApplied) {
        unawaited(_feedCache.save(feed));
      }

      if (_videos.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _recordCurrentVideoPlay();
          if (_pageController.hasClients &&
              _pageController.page?.round() != _currentIndex) {
            _pageController.jumpToPage(_currentIndex);
          }
        });
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _restoreCachedFeed() async {
    final cachedFeed = await _feedCache.load();
    if (!mounted || cachedFeed == null) {
      return;
    }

    final effectiveTime = _resolveRuleTime(
      _debugNow,
      fallback: cachedFeed.currentTime,
    );
    final videos = PlayerRules.filterPlayableVideos(
      cachedFeed.videos,
      effectiveTime,
      allowedByBackend: cachedFeed.allowedLibraryTypes,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _videos = videos;
      _currentIndex = videos.isEmpty
          ? 0
          : _clampIndex(_currentIndex, videos.length - 1);
      _error = null;
      _isLoading = false;
    });

    if (_videos.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        _recordCurrentVideoPlay();
        if (_pageController.hasClients &&
            _pageController.page?.round() != _currentIndex) {
          _pageController.jumpToPage(_currentIndex);
        }
      });
    }
  }

  DateTime _resolveRuleTime(String debugNow, {DateTime? fallback}) {
    final parsed = PlayerRules.parseDebugNow(debugNow);
    return parsed ?? fallback ?? DateTime.now();
  }

  void _recordCurrentVideoPlay() {
    if (_videos.isEmpty) {
      return;
    }

    final video = _videos[_currentIndex];
    if (_playReportedIds.add(video.id)) {
      unawaited(_apiClient.recordPlay(video.id, debugNow: _debugNow));
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    _recordCurrentVideoPlay();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || _videos.length < 2) {
      return;
    }

    final now = DateTime.now();
    if (_lastWheelSwitchAt != null &&
        now.difference(_lastWheelSwitchAt!) <
            const Duration(milliseconds: 420)) {
      return;
    }

    final direction = event.scrollDelta.dy > 0 ? 1 : -1;
    final targetIndex = _clampIndex(
      _currentIndex + direction,
      _videos.length - 1,
    );
    if (targetIndex == _currentIndex) {
      return;
    }

    _lastWheelSwitchAt = now;
    _pageController.animateToPage(
      targetIndex,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  int _clampIndex(int value, int max) {
    if (value < 0) {
      return 0;
    }
    if (value > max) {
      return max;
    }
    return value;
  }

  String _formatPositionLabel(int index, int total) {
    final width = total < 10 ? 2 : total.toString().length;
    final current = (index + 1).toString().padLeft(width, '0');
    return '$current/$total';
  }

  Future<void> _openDebugSheet() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xEE111111),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                title: const Text('Use device time'),
                onTap: () => Navigator.of(context).pop(''),
              ),
              for (final preset in PlayerRules.debugTimePresets)
                ListTile(
                  title: Text(preset),
                  subtitle: Text(PlayerRules.buildDebugNow(preset)),
                  onTap: () => Navigator.of(
                    context,
                  ).pop(PlayerRules.buildDebugNow(preset)),
                ),
            ],
          ),
        );
      },
    );

    if (selected == null) {
      return;
    }

    await _loadFeed(debugNow: selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Listener(onPointerSignal: _onPointerSignal, child: _buildBody()),
          if (_showDebugPanel)
            Positioned(
              top: 18,
              right: 14,
              child: SafeArea(
                child: GestureDetector(
                  onTap: () {
                    unawaited(_openDebugSheet());
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x66000000),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0x26FFFFFF)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Text(
                        _debugNow.isEmpty ? 'Now' : _debugNow.substring(11, 16),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _videos.isEmpty) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white70,
            ),
          ),
        ),
      );
    }

    if (_error != null && _videos.isEmpty) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(_loadFeed());
        },
        child: const ColoredBox(
          color: Colors.black,
          child: Center(
            child: Icon(Icons.refresh_rounded, color: Colors.white70, size: 28),
          ),
        ),
      );
    }

    if (_videos.isEmpty) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(_loadFeed());
        },
        child: const ColoredBox(
          color: Colors.black,
          child: Center(
            child: Icon(
              Icons.nights_stay_outlined,
              color: Colors.white38,
              size: 28,
            ),
          ),
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      onPageChanged: _onPageChanged,
      itemCount: _videos.length,
      itemBuilder: (context, index) {
        final video = _videos[index];
        return FeedVideoPage(
          key: ValueKey<int>(video.id),
          video: video,
          active: index == _currentIndex,
          shouldPrepare: index == _currentIndex,
          webMutedAutoplay: kIsWeb,
          positionLabel: _formatPositionLabel(index, _videos.length),
        );
      },
    );
  }
}
