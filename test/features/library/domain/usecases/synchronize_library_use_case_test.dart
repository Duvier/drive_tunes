import 'package:drive_tunes/core/app_failures.dart';
import 'package:drive_tunes/core/logger/app_logger.dart';
import 'package:drive_tunes/core/result.dart';
import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/domain/repositories/library_repository.dart';
import 'package:drive_tunes/features/library/domain/repositories/media_library_repository.dart';
import 'package:drive_tunes/features/library/domain/services/library_synchronizer_service.dart';
import 'package:drive_tunes/features/library/domain/usecases/synchronize_library_use_case.dart';
import 'package:drive_tunes/features/library/domain/value_objects/synchronization_result_value_object.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song(int id) => Song(
  id: id,
  title: 'Song $id',
  duration: const Duration(seconds: 90),
  source: Uri.parse('file:///song-$id.mp3'),
);

final class _FakeMediaLibraryRepository implements MediaLibraryRepository {
  Result<List<Song>>? resultToReturn;
  int scanCalls = 0;

  @override
  Future<Result<List<Song>>> scanMediaLibrary() async {
    scanCalls++;
    return resultToReturn ?? SuccessResult([]);
  }
}

final class _FakeLibraryRepository implements LibraryRepository {
  Result<List<Song>>? getSongsResult;
  Result<void>? synchronizeResult;
  SynchronizationResultValueObject? synchronizeCalledWith;

  @override
  Future<Result<List<Song>>> getSongs() async =>
      getSongsResult ?? SuccessResult([]);

  @override
  Future<Result<void>> synchronize(
    SynchronizationResultValueObject changes,
  ) async {
    synchronizeCalledWith = changes;
    return synchronizeResult ?? SuccessResult(null);
  }

  @override
  Future<Result<void>> deleteSongs(List<String> ids) async => SuccessResult(null);

  @override
  Future<Result<Song?>> getSong(String id) async => SuccessResult(null);

  @override
  Future<Result<void>> saveSongs(List<Song> songs) async => SuccessResult(null);

  @override
  Future<Result<List<Song>>> searchSong(String query) async => SuccessResult([]);
}

final class _FakeAppLogger implements AppLogger {
  final List<String> infoMessages = [];

  @override
  void debug(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void info(String message, {Object? error, StackTrace? stackTrace}) {
    infoMessages.add(message);
  }

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {}
}

void main() {
  group('SynchronizeLibraryUseCase', () {
    late _FakeMediaLibraryRepository mediaLibraryRepository;
    late _FakeLibraryRepository libraryRepository;
    late LibrarySynchronizerService librarySynchronizer;
    late _FakeAppLogger logger;
    late SynchronizeLibraryUseCase useCase;

    setUp(() {
      mediaLibraryRepository = _FakeMediaLibraryRepository();
      libraryRepository = _FakeLibraryRepository();
      librarySynchronizer = LibrarySynchronizerService();
      logger = _FakeAppLogger();
      useCase = SynchronizeLibraryUseCase(
        mediaLibraryRepository: mediaLibraryRepository,
        libraryRepository: libraryRepository,
        librarySynchronizer: librarySynchronizer,
        logger: logger,
      );
    });

    test(
      'should return FailureResult without calling libraryRepository when mediaLibraryRepository.scanMediaLibrary fails',
      () async {
        final failure = FileSystemFailure();
        mediaLibraryRepository.resultToReturn = FailureResult(failure);

        final result = await useCase();

        expect(result, isA<FailureResult<void>>());
        expect((result as FailureResult<void>).failure, equals(failure));
        expect(libraryRepository.synchronizeCalledWith, isNull);
      },
    );

    test(
      'should return FailureResult when libraryRepository.getSongs fails after a successful scan',
      () async {
        mediaLibraryRepository.resultToReturn = SuccessResult([_song(1)]);
        final failure = UnknownFailure();
        libraryRepository.getSongsResult = FailureResult(failure);

        final result = await useCase();

        expect(result, isA<FailureResult<void>>());
        expect((result as FailureResult<void>).failure, equals(failure));
        expect(libraryRepository.synchronizeCalledWith, isNull);
      },
    );

    test(
      'should call librarySynchronizer.compare with scanned and stored songs and forward the result to libraryRepository.synchronize',
      () async {
        final scanned = [_song(1), _song(2)];
        final stored = [_song(1)];
        mediaLibraryRepository.resultToReturn = SuccessResult(scanned);
        libraryRepository.getSongsResult = SuccessResult(stored);

        await useCase();

        final forwarded = libraryRepository.synchronizeCalledWith;
        expect(forwarded, isNotNull);
        expect(forwarded!.newSongs, equals([_song(2)]));
        expect(forwarded.updatedSongs, equals([_song(1)]));
        expect(forwarded.deletedSongIds, isEmpty);
      },
    );

    test('should return SuccessResult when synchronize succeeds', () async {
      mediaLibraryRepository.resultToReturn = SuccessResult([_song(1)]);
      libraryRepository.getSongsResult = SuccessResult([]);
      libraryRepository.synchronizeResult = SuccessResult(null);

      final result = await useCase();

      expect(result, isA<SuccessResult<void>>());
      expect(logger.infoMessages, isNotEmpty);
    });

    test('should return FailureResult when synchronize fails', () async {
      mediaLibraryRepository.resultToReturn = SuccessResult([_song(1)]);
      libraryRepository.getSongsResult = SuccessResult([]);
      final failure = SynchronizationFailure();
      libraryRepository.synchronizeResult = FailureResult(failure);

      final result = await useCase();

      expect(result, isA<FailureResult<void>>());
      expect((result as FailureResult<void>).failure, equals(failure));
    });

    test('should not throw when logger is null', () async {
      final useCaseWithoutLogger = SynchronizeLibraryUseCase(
        mediaLibraryRepository: mediaLibraryRepository,
        libraryRepository: libraryRepository,
        librarySynchronizer: librarySynchronizer,
      );
      mediaLibraryRepository.resultToReturn = SuccessResult([_song(1)]);
      libraryRepository.getSongsResult = SuccessResult([]);

      final result = await useCaseWithoutLogger();

      expect(result, isA<SuccessResult<void>>());
    });
  });
}
