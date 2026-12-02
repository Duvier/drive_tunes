import 'package:drive_tunes/features/library/presentation/ui/mocks/library_mock_data.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Molecule: cuadrícula de [DSCoverTile] para artistas, álbumes y playlists.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({required this.items, super.key});

  final List<LibraryMockItem> items;

  @override
  Widget build(BuildContext context) {
    const columns = 2;
    const horizontalPadding = DSSpacing.screenPadding;
    // Alto reservado para título y subtítulo bajo la portada cuadrada.
    const textBlockHeight = 56.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth =
            (constraints.maxWidth -
                horizontalPadding * 2 -
                DSSpacing.md * (columns - 1)) /
            columns;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            horizontalPadding,
            0,
            horizontalPadding,
            DSSpacing.md,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: DSSpacing.md,
            mainAxisSpacing: DSSpacing.md,
            mainAxisExtent: cellWidth + textBlockHeight,
          ),
          itemCount: items.length,
          itemBuilder: (_, index) {
            final item = items[index];
            return DSCoverTile(
              title: item.title,
              subtitle: item.subtitle,
              gradientColors: item.colors,
              placeholderIcon: item.icon,
            );
          },
        );
      },
    );
  }
}
