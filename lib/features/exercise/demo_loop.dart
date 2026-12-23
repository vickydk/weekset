import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/secondary_button.dart';
import 'movement.dart';

/// How a movement looks: the picture first, then a loop without sound. With
/// Reduce Motion on, it waits for Play. Without a loop, the trainer's tip.
class DemoLoop extends StatefulWidget {
  const DemoLoop({required this.movement, super.key});

  final Movement movement;

  @override
  State<DemoLoop> createState() => _DemoLoopState();
}

class _DemoLoopState extends State<DemoLoop> {
  VideoPlayerController? _video;
  bool _started = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      unawaited(_video?.pause());
    } else if (!_started && widget.movement.hasLoop) {
      _play();
    }
  }

  @override
  void didUpdateWidget(DemoLoop old) {
    super.didUpdateWidget(old);
    if (old.movement.loopUrl == widget.movement.loopUrl) return;
    unawaited(_video?.dispose());
    _video = null;
    _started = false;
    _failed = false;
    if (!MediaQuery.disableAnimationsOf(context) && widget.movement.hasLoop) {
      _play();
    }
  }

  @override
  void dispose() {
    unawaited(_video?.dispose());
    super.dispose();
  }

  Future<void> _play() async {
    _started = true;
    final ready = _video;
    if (ready != null) {
      ready.value.isPlaying ? await ready.pause() : await ready.play();
      if (mounted) setState(() {});
      return;
    }
    final video = VideoPlayerController.networkUrl(
      Uri.parse(widget.movement.loopUrl),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _video = video;
    try {
      await video.initialize();
      await video.setVolume(0);
      await video.setLooping(true);
      await video.play();
    } on Object {
      if (identical(_video, video)) _failed = true;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final movement = widget.movement;
    final cue = movement.cue(l10n.localeName);
    if (!movement.hasLoop || _failed) {
      if (cue.isEmpty) return const SizedBox.shrink();
      return ValueRow(label: l10n.tip, value: cue);
    }
    final video = _video;
    final playing = video != null && video.value.isInitialized;
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          image: true,
          label: l10n.loopOf(movement.name),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: AspectRatio(
              aspectRatio: playing ? video.value.aspectRatio : 16 / 9,
              child: ColoredBox(
                color: AppColors.card,
                child: playing
                    ? VideoPlayer(video)
                    : movement.hasPoster
                    ? Image.network(
                        movement.posterUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.silentLoop, style: rowQuiet),
        if (cue.isNotEmpty) Text(cue, style: rowQuiet),
        if (still)
          SecondaryButton(
            label: playing && video.value.isPlaying
                ? l10n.pauseLoop
                : l10n.playLoop,
            onPressed: _play,
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
