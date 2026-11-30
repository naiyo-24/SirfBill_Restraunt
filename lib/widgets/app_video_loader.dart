import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Cross-platform video loader that plays `assets/Loader.mp4` on loop.
/// Fully responsive and adaptive for Windows (.exe), Web, and Mobile (Android / iOS).
class AppVideoLoader extends StatefulWidget {
  final double? size;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const AppVideoLoader({
    super.key,
    this.size,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.contain,
  });

  @override
  State<AppVideoLoader> createState() => _AppVideoLoaderState();
}

class _AppVideoLoaderState extends State<AppVideoLoader> with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _isInit = false;
  bool _hasError = false;
  AnimationController? _fallbackAnimController;

  @override
  void initState() {
    super.initState();
    _fallbackAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final controller = VideoPlayerController.asset('assets/Loader.mp4');
      _controller = controller;

      await controller.initialize();
      if (!mounted) return;

      // Web browsers mandate volume = 0 to allow video autoplay
      await controller.setVolume(0.0);
      await controller.setLooping(true);
      await controller.play();

      if (mounted) {
        setState(() => _isInit = true);
      }
    } catch (e) {
      debugPrint('[AppVideoLoader] Error initializing Loader.mp4: $e');
      if (mounted) {
        setState(() => _hasError = true);
      }
    }
  }

  @override
  void dispose() {
    _fallbackAnimController?.dispose();
    final ctrl = _controller;
    _controller = null;
    if (ctrl != null) {
      if (_isInit) {
        try {
          ctrl.pause();
        } catch (_) {}
      }
      try {
        ctrl.dispose();
      } catch (_) {}
    }
    super.dispose();
  }

  Widget _buildBrandedFallback(double s) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/LOGO.png',
            width: s * 0.75,
            height: (s * 0.75) * (175 / 346),
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              color: Color(0xFF10B981),
              strokeWidth: 2.8,
              strokeCap: StrokeCap.round,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width ?? widget.size ?? 300.0;
    final h = widget.height ?? widget.size ?? 300.0;

    Widget content;
    final ctrl = _controller;
    if (_isInit && !_hasError && ctrl != null && ctrl.value.isInitialized) {
      final videoAspect = ctrl.value.aspectRatio > 0 ? ctrl.value.aspectRatio : 1.0;

      content = FittedBox(
        fit: widget.fit,
        child: SizedBox(
          width: w,
          height: h,
          child: AspectRatio(
            aspectRatio: videoAspect,
            child: VideoPlayer(ctrl),
          ),
        ),
      );
    } else {
      content = _buildBrandedFallback(w);
    }

    if (widget.borderRadius != null) {
      content = ClipRRect(
        borderRadius: widget.borderRadius!,
        child: content,
      );
    }

    return SizedBox(
      width: w,
      height: h,
      child: content,
    );
  }
}
