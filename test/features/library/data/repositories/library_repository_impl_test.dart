import 'package:drive_tunes/core/result.dart';
import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/data/datasources/datasource_abstracts.dart';
import 'package:drive_tunes/features/library/data/repositories/library_repository_impl.dart';
import 'package:drive_tunes/features/library/domain/value_objects/synchronization_result_value_object.dart';
import 'package:flutter_test/flutter_test.dart';

final _song = Song(
  id: 1,
  title: 'Test Song',
  duration: const Duration(seconds: 120),
  source: Uri.parse('file:///test.mp3'),
);

final _changes = SynchronizationResultValueObject(
  newSongs: [_song],
  updatedSongs: const [],
  deletedSongIds: const [],
);

final class _FakeLibraryDatasource implements LibraryDatasource {
  Object? exceptionToThrow;
  List<Song>? songsToReturn;
  Song? songToReturn;
  List<String>? deleteSongsCalledWith;
  SynchronizationResultValueObject? synchronizeCalledWith;

  @override
  Future<void> saveSongs(List<Song> songs) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
  }

  @override
  Future<void> deleteSongs(List<String> ids) async {
    deleteSongsCalledWith = ids;
    if (exceptionToThrow != null) throw exceptionToThrow!;
  }

  @override
  Future<List<Song>> getSongs() async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return songsToReturn ?? [];
  }

  @override
  Future<Song?> getSong(String id) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return songToReturn;
  }

  @override
  Future<List<Song>> searchSong(String query) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return songsToReturn ?? [];
  }

  @override
  Future<void> synchronize(SynchronizationResultValueObject changes) async {
    synchronizeCalledWith = changes;
    if (exceptionToThrow != null) throw exceptionToThrow!;
  }
}

void main() {
  group('LibraryRepositoryImpl', () {
    late _FakeLibraryDatasource dataSource;
    late LibraryRepositoryImpl repository;

    setUp(() {
      dataSource = _FakeLibraryDatasource();
      repository = LibraryRepositoryImpl(dataSource: dataSource);
    });

    group('saveSongs', () {
      test('should return SuccessResult(null) when datasource succeeds', () async {
        final result = await repository.saveSongs([_song]);

        expect(result, isA<SuccessResult<void>>());
      });

      test(
        'should return FailureResult(UnknownFailure) when datasource throws',
        () async {
          dataSource.exceptionToThrow = Exception('boom');

          final result = await repository.saveSongs([_song]);

          expect(result, isA<FailureResult<void>>());
        },
      );
    });

    group('getSongs', () {
      test(
        'should return SuccessResult with songs when datasource succeeds',
        () async {
          dataSource.songsToReturn = [_song];

          final result = await repository.getSongs();

          expect(result, isA<SuccessResult<List<Song>>>());
          expect((result as SuccessResult<List<Song>>).data, equals([_song]));
        },
      );

      test('should return FailureResult when datasource throws', () async {
        dataSource.exceptionToThrow = Exception('boom');

        final result = await repository.getSongs();

        expect(result, isA<FailureResult<List<Song>>>());
      });
    });

    group('deleteSongs', () {
      test('should return SuccessResult(null) when datasource succeeds', () async {
        final result = await repository.deleteSongs(['1']);

        expect(result, isA<SuccessResult<void>>());
        expect(dataSource.deleteSongsCalledWith, equals(['1']));
      });

      test('should return FailureResult when datasource throws', () async {
        dataSource.exceptionToThrow = Exception('boom');

        final result = await repository.deleteSongs(['1']);

        expect(result, isA<FailureResult<void>>());
      });
    });

    test('getSong should return SuccessResult with a nullable song', () async {
      dataSource.songToReturn = null;

      final result = await repository.getSong('1');

      expect(result, isA<SuccessResult<Song?>>());
      expect((result as SuccessResult<Song?>).data, isNull);
    });

    test('searchSong should return SuccessResult with matching songs', () async {
      dataSource.songsToReturn = [_song];

      final result = await repository.searchSong('Test');

      expect(result, isA<SuccessResult<List<Song>>>());
      expect((result as SuccessResult<List<Song>>).data, equals([_song]));
    });

    group('synchronize', () {
      test('should return SuccessResult(null) when datasource succeeds', () async {
        final result = await repository.synchronize(_changes);

        expect(result, isA<SuccessResult<void>>());
        expect(dataSource.synchronizeCalledWith, equals(_changes));
      });

      test('should return FailureResult when datasource throws', () async {
        dataSource.exceptionToThrow = Exception('boom');

        final result = await repository.synchronize(_changes);

        expect(result, isA<FailureResult<void>>());
      });
    });
  });
}
