import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/audio_service.dart';

class AudioPlayerBar extends StatelessWidget {
  const AudioPlayerBar({super.key, required this.audio});

  final AudioService audio;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (audio.currentAudioFile.value.isEmpty) {
        return const SizedBox.shrink();
      }

      return Material(
        elevation: 16,
        color: Theme.of(context).colorScheme.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: audio.progress.value,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      tooltip: audio.isPlaying.value ? 'إيقاف مؤقت' : 'تشغيل',
                      onPressed: audio.isPlaying.value
                          ? audio.pause
                          : audio.resume,
                      icon: Icon(
                        audio.isPlaying.value
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    IconButton(
                      tooltip: 'إيقاف',
                      onPressed: audio.stop,
                      icon: const Icon(Icons.close_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        audio.currentTitle.value.isNotEmpty
                            ? audio.currentTitle.value
                            : audio.currentAudioFile.value.split('/').last,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _format(audio.position.value),
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
