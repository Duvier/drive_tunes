import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/domain/services/library_synchronizer_service.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song(int id, {String title = 'Song'}) => Song(
  id: id,
  title: title,
  duration: const Duration(seconds: 120),
  source: Uri.parse('file:///song-$id.mp3'),
);

void main() {
  group('LibrarySynchronizerService', () {
    late LibrarySynchronizerService service;

    setUp(() {
      service = LibrarySynchronizerService();
    });

    test(
      'should mark every scanned song as new when the library is empty',
      () {
        final scanned = [_song(1), _song(2)];

        final result = service.compare(scannedSongs: scanned, librarySongs: []);

        expect(result.newSongs, equals(scanned));
        expect(result.updatedSongs, isEmpty);
        expect(result.deletedSongIds, isEmpty);
      },
    );

    test(
      'should mark songs present in both lists as updated, not new',
      () {
        final shared = _song(1);
        final scanned = [shared, _song(2)];
        final library = [shared];

        final result = service.compare(
          scannedSongs: scanned,
          librarySongs: library,
        );

        expect(result.updatedSongs, equals([shared]));
        expect(result.newSongs, equals([_song(2)]));
      },
    );

    test('should mark library-only songs as deletedSongIds', () {
      final library = [_song(1), _song(2)];
      final scanned = [_song(1)];

      final result = service.compare(
        scannedSongs: scanned,
        librarySongs: library,
      );

      expect(result.deletedSongIds, equals([2]));
    });

    test('should return an empty result when both lists are empty', () {
      final result = service.compare(scannedSongs: [], librarySongs: []);

      expect(result.newSongs, isEmpty);
      expect(result.updatedSongs, isEmpty);
      expect(result.deletedSongIds, isEmpty);
    });

    test(
      'should treat songs with the same id as a match regardless of other field differences',
      () {
        final library = [_song(1, title: 'Old Title')];
        final scanned = [_song(1, title: 'New Title')];

        final result = service.compare(
          scannedSongs: scanned,
          librarySongs: library,
        );

        expect(result.updatedSongs, equals([_song(1, title: 'New Title')]));
        expect(result.newSongs, isEmpty);
        expect(result.deletedSongIds, isEmpty);
      },
    );
  });
}
