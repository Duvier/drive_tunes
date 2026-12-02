import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Fila de lista para una canción: portada, título, metadato y play.
class DSSongTile extends StatelessWidget {
  const DSSongTile({
    required this.title,
    this.subtitle,
    this.image,
    this.onTap,
    this.onPlay,
    super.key,
  });

  final String title;
  final String? subtitle;
  final ImageProvider? image;
  final VoidCallback? onTap;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final initial = title.isEmpty ? '♪' : title.substring(0, 1).toUpperCase();
    return InkWell(
      onTap: onTap,
      borderRadius: DSRadius.button,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DSSpacing.xs),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: DSRadius.cover,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: image != null
                      ? Image(image: image!, fit: BoxFit.cover)
                      : DecoratedBox(
                          decoration: const BoxDecoration(
                            color: DSColors.elevated,
                          ),
                          child: Center(
                            child: Text(initial, style: DSTypography.bodyStrong),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: DSSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DSTypography.bodyStrong,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DSTypography.caption,
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onPlay,
                tooltip: 'Play',
                iconSize: 32,
                color: DSColors.glow,
                disabledColor: DSColors.textMuted,
                icon: const Icon(Icons.play_circle_fill),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
