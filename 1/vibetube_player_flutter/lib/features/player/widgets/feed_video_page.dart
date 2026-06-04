import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/models/player_video.dart';

class FeedVideoPage extends StatefulWidget {
  const FeedVideoPage({
    required this.video,
    required this.active,
    required this.shouldPrepare,
    required this.webMutedAutoplay,
    required this.positionLabel,
    super.key,
  });

  final PlayerVideo video;
  final bool active;
  final bool shouldPrepare;
  final bool webMutedAutoplay;
  final String positionLabel;

  @override
  State<FeedVideoPage> createState() => _FeedVideoPageState();
}

class _FeedVideoPageState extends State<FeedVideoPage> {
  VideoPlayerController? _controller;
  Object? _error;
  bool _isLoading = false;
  bool _everInitialized = false;
  int _activeSourceIndex = 0;
  int _controllerEpoch = 0;

  @override
  void initState() {
    super.initState();
    if (widget.shouldPrepare) {
      unawaited(_ensureController());
    }
  }

  @override
  void didUpdateWidget(covariant FeedVideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.video.id != widget.video.id) {
      unawaited(_recreateController());
      return;
    }

    if (!widget.shouldPrepare && _isLoading) {
      _cancelPendingController();
    }

    if (widget.shouldPrepare && _controller == null && !_isLoading) {
      unawaited(_ensureController());
    }

    if (!widget.shouldPrepare && !widget.active && _controller != null) {
      unawaited(_disposeController());
    }

    if (widget.active) {
      unawaited(_play());
    } else {
      _controller?.pause();
    }
  }

  @override
  void dispose() {
    unawaited(_disposeController(updateState: false));
    super.dispose();
  }

  Future<void> _recreateController() async {
    await _disposeController();
    _activeSourceIndex = 0;
    if (widget.shouldPrepare) {
      await _ensureController();
    } else if (mounted) {
      setState(() {
        _error = null;
        _everInitialized = false;
      });
    }
  }

  void _cancelPendingController() {
    _controllerEpoch++;
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _disposeController({bool updateState = true}) async {
    _controllerEpoch++;
    final controller = _controller;
    _controller = null;
    if (updateState && mounted) {
      setState(() {
        _isLoading = false;
      });
    }
    if (controller != null) {
      await controller.dispose();
    }
  }

  Future<void> _ensureController() async {
    if (_controller != null || _isLoading || !widget.shouldPrepare) {
      return;
    }

    final candidates = widget.video.preferredVideoUrls;
    if (candidates.isEmpty) {
      return;
    }

    final requestEpoch = ++_controllerEpoch;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    Object? lastError;

    for (
      var sourceIndex = _activeSourceIndex;
      sourceIndex < candidates.length;
      sourceIndex++
    ) {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(candidates[sourceIndex]),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );

      try {
        await controller.initialize();
        await controller.setLooping(true);
        await controller.setVolume(widget.webMutedAutoplay ? 0 : 1);

        if (!mounted ||
            requestEpoch != _controllerEpoch ||
            !widget.shouldPrepare) {
          await controller.dispose();
          return;
        }

        _controller = controller;
        _activeSourceIndex = sourceIndex;
        _everInitialized = true;
        setState(() {
          _isLoading = false;
        });

        if (widget.active) {
          await _play();
        }
        return;
      } catch (error) {
        await controller.dispose();
        if (requestEpoch != _controllerEpoch) {
          return;
        }
        lastError = error;
      }
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _error = lastError;
      _isLoading = false;
    });
  }

  Future<void> _play() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    if (controller.value.isPlaying) {
      return;
    }

    try {
      await controller.play();
    } catch (_) {
      // Ignore autoplay failures. User tap can retry.
    }
  }

  Future<void> _togglePlayback() async {
    if (_controller == null) {
      await _ensureController();
      return;
    }

    final controller = _controller!;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isReady = controller?.value.isInitialized == true;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        unawaited(_togglePlayback());
      },
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (widget.video.coverUrl.isNotEmpty && !isReady)
              CachedNetworkImage(
                imageUrl: widget.video.coverUrl,
                fit: BoxFit.cover,
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
                placeholderFadeInDuration: Duration.zero,
                errorWidget: (context, url, error) => const SizedBox.shrink(),
              ),
            if (isReady) _buildVideo(controller!),
            if (_isLoading)
              const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white70,
                  ),
                ),
              ),
            if (_error != null && !_isLoading)
              const Center(
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white70,
                  size: 28,
                ),
              ),
            if (!_isLoading &&
                _error == null &&
                !_everInitialized &&
                widget.video.preferredVideoUrls.isEmpty)
              const Center(
                child: Icon(Icons.block, color: Colors.white38, size: 26),
              ),
            if (widget.positionLabel.isNotEmpty) _buildPositionLabel(),
          ],
        ),
      ),
    );
  }

  Widget _buildVideo(VideoPlayerController controller) {
    final size = controller.value.size;
    if (size.isEmpty) {
      return const SizedBox.shrink();
    }

    if (size.width > size.height) {
      return Center(
        child: AspectRatio(
          aspectRatio: size.width / size.height,
          child: VideoPlayer(controller),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }

  Widget _buildPositionLabel() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 18,
      child: SafeArea(
        top: false,
        child: IgnorePointer(
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  widget.positionLabel,
                  style: const TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
