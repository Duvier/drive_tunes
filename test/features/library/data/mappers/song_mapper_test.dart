import 'package:drive_tunes/features/library/data/mappers/song_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SongMapper', () {
    test('should map all fields when the map is complete', () {
      final song = SongMapper.fromMap({
        'id': 42,
        'title': 'Complete Song',
        'source': 'file:///complete.mp3',
        'duration': 180000,
        'artistIds': ['artist-1', 'artist-2'],
        'albumId': 'album-1',
        'artwork': 'file:///artwork.png',
      });

      expect(song.id, equals(42));
      expect(song.title, equals('Complete Song'));
      expect(song.source, equals(Uri.parse('file:///complete.mp3')));
      expect(song.duration, equals(const Duration(milliseconds: 180000)));
      expect(song.artistIds, equals(['artist-1', 'artist-2']));
      expect(song.albumId, equals('album-1'));
      expect(song.artwork, equals(Uri.parse('file:///artwork.png')));
    });

    test('should default artwork and albumId to null when absent', () {
      final song = SongMapper.fromMap({
        'id': 1,
        'title': 'No Extras',
        'source': 'file:///song.mp3',
        'duration': 1000,
      });

      expect(song.albumId, isNull);
      expect(song.artwork, isNull);
    });

    test(
      'should coerce a string artistIds value into a single-element list',
      () {
        final song = SongMapper.fromMap({
          'id': 1,
          'title': 'Single Artist',
          'source': 'file:///song.mp3',
          'duration': 1000,
          'artistIds': 'artist-1',
        });

        expect(song.artistIds, equals(['artist-1']));
      },
    );

    test('should default duration to zero when missing', () {
      final song = SongMapper.fromMap({
        'id': 1,
        'title': 'No Duration',
        'source': 'file:///song.mp3',
      });

      expect(song.duration, equals(Duration.zero));
    });

    test('should default id to 0 when the raw id is unparsable', () {
      final song = SongMapper.fromMap({
        'id': 'not-a-number',
        'title': 'Bad Id',
        'source': 'file:///song.mp3',
        'duration': 1000,
      });

      expect(song.id, equals(0));
    });
  });
}
