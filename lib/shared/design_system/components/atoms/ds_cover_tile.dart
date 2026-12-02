import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Portada cuadrada (radio 12) con título y subtítulo.
///
/// Si no hay [image], pinta un degradado con [placeholderIcon].
class DSCoverTile extends StatelessWidget {
  const DSCoverTile({
    required this.title,
    this.subtitle,
    this.image,
    this.gradientColors = const [DSColors.primaryDeep, DSColors.elevated],
    this.placeholderIcon = Icons.music_note_rounded,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final ImageProvider? image;
  final List<Color> gradientColors;
  final IconData placeholderIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: DSRadius.cover,
                child: image != null
                    ? Image(image: image!, fit: BoxFit.cover)
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: gradientColors,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            placeholderIcon,
                            size: 48,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: DSSpacing.xs),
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
    );
  }
}
