import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Molecule: lista de [DSSongTile] para las canciones de la biblioteca.
class LibrarySongList extends StatelessWidget {
  const LibrarySongList({required this.songs, super.key});

  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: DSSpacing.screenPadding),
      itemCount: songs.length,
      itemBuilder: (_, index) {
        final song = songs[index];
        return DSSongTile(title: song.title, subtitle: _format(song.duration));
      },
    );
  }

  static String _format(Duration d) {
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '${d.inMinutes}:$seconds';
  }
}
