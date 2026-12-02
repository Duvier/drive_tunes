import 'package:flutter/material.dart';

/// Elemento de muestra para las cuadrículas de la biblioteca.
class LibraryMockItem {
  const LibraryMockItem({
    required this.title,
    required this.subtitle,
    required this.colors,
    this.icon = Icons.music_note_rounded,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
}

/// Datos mock mientras no existan artistas, álbumes y playlists reales.
abstract final class LibraryMockData {
  static const artists = <LibraryMockItem>[
    LibraryMockItem(
      title: 'Ray Charles',
      subtitle: '42 songs',
      colors: [Color(0xFF3F3F46), Color(0xFF121214)],
      icon: Icons.person_rounded,
    ),
    LibraryMockItem(
      title: 'Night Rides',
      subtitle: '18 songs',
      colors: [Color(0xFF6B21A8), Color(0xFFF43F5E)],
      icon: Icons.person_rounded,
    ),
    LibraryMockItem(
      title: 'Sonny Rhodes',
      subtitle: '27 songs',
      colors: [Color(0xFFE4E4E7), Color(0xFF52525B)],
      icon: Icons.person_rounded,
    ),
    LibraryMockItem(
      title: 'Back Mock',
      subtitle: '12 songs',
      colors: [Color(0xFF27272A), Color(0xFF71717A)],
      icon: Icons.person_rounded,
    ),
    LibraryMockItem(
      title: 'Alan Moore',
      subtitle: '9 songs',
      colors: [Color(0xFF52525B), Color(0xFFD4D4D8)],
      icon: Icons.person_rounded,
    ),
    LibraryMockItem(
      title: 'Soul Ember',
      subtitle: '31 songs',
      colors: [Color(0xFFBE123C), Color(0xFFF59E0B)],
      icon: Icons.person_rounded,
    ),
  ];

  static const albums = <LibraryMockItem>[
    LibraryMockItem(
      title: 'Genius Loves',
      subtitle: 'Ray Charles',
      colors: [Color(0xFF6B21A8), Color(0xFF121214)],
      icon: Icons.album_rounded,
    ),
    LibraryMockItem(
      title: 'Midnight Drive',
      subtitle: 'Night Rides',
      colors: [Color(0xFF1E1B4B), Color(0xFFA855F7)],
      icon: Icons.album_rounded,
    ),
    LibraryMockItem(
      title: 'Blue Hours',
      subtitle: 'Sonny Rhodes',
      colors: [Color(0xFF0E7490), Color(0xFF1E1E22)],
      icon: Icons.album_rounded,
    ),
    LibraryMockItem(
      title: 'Static',
      subtitle: 'Back Mock',
      colors: [Color(0xFF3F3F46), Color(0xFF9333EA)],
      icon: Icons.album_rounded,
    ),
  ];

  static const playlists = <LibraryMockItem>[
    LibraryMockItem(
      title: 'Road Trip',
      subtitle: '24 songs',
      colors: [Color(0xFF9333EA), Color(0xFF6B21A8)],
      icon: Icons.queue_music_rounded,
    ),
    LibraryMockItem(
      title: 'Late Night',
      subtitle: '15 songs',
      colors: [Color(0xFF1E1B4B), Color(0xFF2C2C30)],
      icon: Icons.queue_music_rounded,
    ),
    LibraryMockItem(
      title: 'Focus',
      subtitle: '30 songs',
      colors: [Color(0xFF166534), Color(0xFF1E1E22)],
      icon: Icons.queue_music_rounded,
    ),
    LibraryMockItem(
      title: 'Classics',
      subtitle: '52 songs',
      colors: [Color(0xFFB45309), Color(0xFF1E1E22)],
      icon: Icons.queue_music_rounded,
    ),
  ];
}
