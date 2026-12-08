import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class CarouselVideo extends StatefulWidget {
  const CarouselVideo({
    super.key,
    required this.path,
    required this.active,
  });

  final String path;
  final bool active;

  @override
  State<CarouselVideo> createState() => _CarouselVideoState();
}

class _CarouselVideoState extends State<CarouselVideo> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _initialize();
  }

  @override
  void didUpdateWidget(covariant CarouselVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _disposeController();
      _failed = false;
      if (widget.active) _initialize();
      return;
    }
    if (oldWidget.active != widget.active) {
      if (widget.active) {
        if (_controller == null) {
          _initialize();
        } else {
          _controller!.play();
        }
      } else {
        _controller?.pause();
      }
    }
  }

  Future<void> _initialize() async {
    final file = File(widget.path);
    if (!await file.exists()) {
      if (mounted) setState(() => _failed = true);
      return;
    }

    final controller = VideoPlayerController.file(file);
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      if (widget.active) await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      await controller.dispose();
      _controller = null;
      if (mounted) setState(() => _failed = true);
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const ColoredBox(
        color: Color(0xFF0D140F),
        child: Center(
          child: Icon(Icons.videocam_off_outlined, color: Colors.white38),
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(
        color: Color(0xFF0D140F),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Color(0xFFC9C94F)),
          ),
        ),
      );
    }

    final size = controller.value.size;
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
}
