import 'package:drive_tunes/core/app_failures.dart';
import 'package:drive_tunes/core/errors/ui_error.dart';
import 'package:drive_tunes/core/errors/ui_error_bus.dart';
import 'package:drive_tunes/core/result.dart';
import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/domain/repositories/library_repository.dart';
import 'package:drive_tunes/features/library/domain/repositories/media_library_repository.dart';
import 'package:drive_tunes/features/library/domain/services/library_synchronizer_service.dart';
import 'package:drive_tunes/features/library/domain/usecases/get_songs_use_case.dart';
import 'package:drive_tunes/features/library/domain/usecases/synchronize_library_use_case.dart';
import 'package:drive_tunes/features/library/domain/value_objects/synchronization_result_value_object.dart';
import 'package:drive_tunes/features/library/presentation/providers/library_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

Song _song(int id) => Song(
  id: id,
  title: 'Song $id',
  duration: const Duration(seconds: 60),
  source: Uri.parse('file:///song-$id.mp3'),
);

final class _FakeLibraryRepository implements LibraryRepository {
  Result<List<Song>>? getSongsResult;
  Result<void>? synchronizeResult;
  int getSongsCallCount = 0;

  @override
  Future<Result<List<Song>>> getSongs() async {
    getSongsCallCount++;
    return getSongsResult ?? SuccessResult([]);
  }

  @override
  Future<Result<void>> synchronize(
    SynchronizationResultValueObject changes,
  ) async => synchronizeResult ?? SuccessResult(null);

  @override
  Future<Result<void>> deleteSongs(List<String> ids) async => SuccessResult(null);

  @override
  Future<Result<Song?>> getSong(String id) async => SuccessResult(null);

  @override
  Future<Result<void>> saveSongs(List<Song> songs) async => SuccessResult(null);

  @override
  Future<Result<List<Song>>> searchSong(String query) async => SuccessResult([]);
}

final class _FakeMediaLibraryRepository implements MediaLibraryRepository {
  Result<List<Song>>? scanResult;
  Object? throwOnScan;
  int scanCallCount = 0;

  @override
  Future<Result<List<Song>>> scanMediaLibrary() async {
    scanCallCount++;
    if (throwOnScan != null) throw throwOnScan!;
    return scanResult ?? SuccessResult([]);
  }
}

final class _EmittedError {
  _EmittedError(this.error, this.feature, this.action);
  final Object error;
  final String? feature;
  final VoidCallback? action;
}

final class _FakeUiErrorBus implements UiErrorBus {
  final List<_EmittedError> emitted = [];

  @override
  void emitMapped(
    Object error, {
    StackTrace? stackTrace,
    String? feature,
    VoidCallback? action,
    UiErrorSeverity? severity,
  }) {
    emitted.add(_EmittedError(error, feature, action));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('LibraryNotifier', () {
    late _FakeLibraryRepository libraryRepository;
    late _FakeMediaLibraryRepository mediaLibraryRepository;
    late _FakeUiErrorBus uiErrorBus;
    late ProviderContainer container;

    ProviderContainer buildContainer() {
      libraryRepository = _FakeLibraryRepository();
      mediaLibraryRepository = _FakeMediaLibraryRepository();
      uiErrorBus = _FakeUiErrorBus();

      return ProviderContainer(
        overrides: [
          libraryProvider.overrideWith(
            () => LibraryNotifier(
              getSongsUseCase: GetSongsUseCase(
                libraryRepository: libraryRepository,
              ),
              synchronizeLibraryUseCase: SynchronizeLibraryUseCase(
                mediaLibraryRepository: mediaLibraryRepository,
                libraryRepository: libraryRepository,
                librarySynchronizer: LibrarySynchronizerService(),
              ),
              uiErrorBus: uiErrorBus,
            ),
          ),
        ],
      );
    }

    tearDown(() => container.dispose());

    test(
      'build() should resolve to the songs returned by getSongsUseCase on success',
      () async {
        container = buildContainer();
        libraryRepository.getSongsResult = SuccessResult([_song(1), _song(2)]);

        final songs = await container.read(libraryProvider.future);

        expect(songs, equals([_song(1), _song(2)]));
      },
    );

    test(
      'build() should emit AsyncError and call uiErrorBus.emitMapped when getSongsUseCase fails',
      () async {
        container = buildContainer();
        final failure = UnknownFailure();
        libraryRepository.getSongsResult = FailureResult(failure);

        // NOTE: Riverpod's AsyncNotifier retries a failing build() with an
        // exponential backoff by default, so the provider never leaves the
        // `loading` flag even though it carries an error — awaiting
        // `provider.future` would hang until the retries are exhausted (they
        // never are within a reasonable test timeout). Listening and
        // inspecting the AsyncValue right after the first build avoids that.
        final subscription = container.listen(libraryProvider, (_, __) {});
        addTearDown(subscription.close);
        await Future.delayed(Duration.zero);

        final state = subscription.read();
        expect(state.hasError, isTrue);
        expect(state.error, equals(failure));
        expect(uiErrorBus.emitted, isNotEmpty);
        expect(uiErrorBus.emitted.first.error, equals(failure));
        expect(uiErrorBus.emitted.first.feature, equals('library'));

        // Invoking the retry action calls ref.invalidateSelf(), which
        // forces build() to run again on the next read.
        final callsBeforeRetry = libraryRepository.getSongsCallCount;
        uiErrorBus.emitted.first.action!();
        libraryRepository.getSongsResult = SuccessResult([_song(1)]);
        final songs = await container.read(libraryProvider.future);
        expect(songs, equals([_song(1)]));
        expect(libraryRepository.getSongsCallCount, greaterThan(callsBeforeRetry));
      },
    );

    test(
      'synchronize() should trigger a rebuild when the use case succeeds',
      () async {
        container = buildContainer();
        libraryRepository.getSongsResult = SuccessResult([_song(1)]);
        await container.read(libraryProvider.future);

        libraryRepository.getSongsResult = SuccessResult([_song(1), _song(2)]);
        mediaLibraryRepository.scanResult = SuccessResult([_song(1), _song(2)]);

        await container.read(libraryProvider.notifier).synchronize();
        final songs = await container.read(libraryProvider.future);

        expect(songs, equals([_song(1), _song(2)]));
      },
    );

    test(
      'synchronize() should call uiErrorBus.emitMapped with a retry action when the use case returns FailureResult',
      () async {
        container = buildContainer();
        libraryRepository.getSongsResult = SuccessResult([_song(1)]);
        await container.read(libraryProvider.future);

        final failure = SynchronizationFailure();
        libraryRepository.synchronizeResult = FailureResult(failure);

        await container.read(libraryProvider.notifier).synchronize();

        expect(uiErrorBus.emitted, hasLength(1));
        expect(uiErrorBus.emitted.single.error, equals(failure));
        expect(uiErrorBus.emitted.single.action, isNotNull);

        // The retry action calls synchronize() again.
        final scansBeforeRetry = mediaLibraryRepository.scanCallCount;
        uiErrorBus.emitted.single.action!();
        await Future.delayed(Duration.zero);
        expect(mediaLibraryRepository.scanCallCount, greaterThan(scansBeforeRetry));
      },
    );

    test(
      'synchronize() should call uiErrorBus.emitMapped when the use case throws synchronously',
      () async {
        container = buildContainer();
        libraryRepository.getSongsResult = SuccessResult([_song(1)]);
        await container.read(libraryProvider.future);

        mediaLibraryRepository.throwOnScan = Exception('scan crashed');

        await container.read(libraryProvider.notifier).synchronize();

        expect(uiErrorBus.emitted, hasLength(1));
        expect(uiErrorBus.emitted.single.action, isNotNull);

        // The retry action calls synchronize() again, which throws
        // synchronously once more and re-emits through the same catch path.
        mediaLibraryRepository.throwOnScan = null;
        uiErrorBus.emitted.single.action!();
        await Future.delayed(Duration.zero);
        expect(mediaLibraryRepository.scanCallCount, greaterThan(1));
      },
    );
  });
}
