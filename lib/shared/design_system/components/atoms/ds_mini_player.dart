import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Mini-player: avatar circular, título, artista y controles.
class DSMiniPlayer extends StatelessWidget {
  const DSMiniPlayer({
    required this.title,
    required this.artist,
    this.image,
    this.isPlaying = true,
    this.onTap,
    this.onPrevious,
    this.onPlayPause,
    this.onNext,
    super.key,
  });

  final String title;
  final String artist;
  final ImageProvider? image;
  final bool isPlaying;
  final VoidCallback? onTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DSColors.surface,
      borderRadius: DSRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DSSpacing.sm,
            vertical: DSSpacing.xs,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: DSColors.elevated,
                backgroundImage: image,
                child: image == null
                    ? const Icon(
                        Icons.music_note_rounded,
                        size: 20,
                        color: DSColors.textSecondary,
                      )
                    : null,
              ),
              const SizedBox(width: DSSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DSTypography.bodyStrong,
                    ),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DSTypography.caption,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onPrevious,
                tooltip: 'Previous',
                color: DSColors.glow,
                icon: const Icon(Icons.fast_rewind_rounded),
              ),
              IconButton(
                onPressed: onPlayPause,
                tooltip: isPlaying ? 'Pause' : 'Play',
                iconSize: 32,
                color: DSColors.glow,
                icon: Icon(
                  isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
              IconButton(
                onPressed: onNext,
                tooltip: 'Next',
                color: DSColors.glow,
                icon: const Icon(Icons.fast_forward_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
