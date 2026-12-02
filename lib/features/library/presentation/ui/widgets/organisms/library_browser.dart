import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/presentation/ui/mocks/library_mock_data.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_cover_grid.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_song_list.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

enum LibraryTab { artists, albums, playlists, songs }

/// Organism: selector de pestañas y contenido de la biblioteca.
class LibraryBrowser extends StatelessWidget {
  const LibraryBrowser({
    required this.tab,
    required this.onTabChanged,
    required this.songs,
    super.key,
  });

  final LibraryTab tab;
  final ValueChanged<LibraryTab> onTabChanged;
  final AsyncValue<List<Song>> songs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DSSpacing.screenPadding,
            DSSpacing.xs,
            DSSpacing.screenPadding,
            DSSpacing.md,
          ),
          child: DSSegmentedControl<LibraryTab>(
            segments: const {
              LibraryTab.artists: 'Artists',
              LibraryTab.albums: 'Albums',
              LibraryTab.playlists: 'Playlists',
              LibraryTab.songs: 'Songs',
            },
            selected: tab,
            onChanged: onTabChanged,
          ),
        ),
        Expanded(
          child: switch (tab) {
            LibraryTab.artists => const LibraryCoverGrid(
              items: LibraryMockData.artists,
            ),
            LibraryTab.albums => const LibraryCoverGrid(
              items: LibraryMockData.albums,
            ),
            LibraryTab.playlists => const LibraryCoverGrid(
              items: LibraryMockData.playlists,
            ),
            LibraryTab.songs => songs.when(
              skipError: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => const SizedBox.shrink(),
              data: (data) => LibrarySongList(songs: data),
            ),
          },
        ),
      ],
    );
  }
}
