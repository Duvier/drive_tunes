// How to run this test:
// flutter test integration_test/features/library/library_sync_flow_test.dart --flavor dev
// Requires a running emulator/simulator or connected device.
//
// This flow validates that tapping the sync (refresh) action on the Library
// page triggers SynchronizeLibraryUseCase and that the Songs tab reflects the
// synchronized result afterwards.
//
// The LibraryRepository and MediaLibraryRepository are overridden in GetIt
// with in-memory fakes, so this test is isolated from the real on-device
// media library and the local Isar database. The fake MediaLibraryRepository
// returns a changed song set on scan, and the fake LibraryRepository updates
// its stored songs when `synchronize` is called, emulating persistence.

import 'package:drive_tunes/app/app.dart';
import 'package:drive_tunes/app/initializer.dart';
import 'package:drive_tunes/core/dependency_injector.dart';
import 'package:drive_tunes/core/result.dart';
import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/domain/repositories/library_repository.dart';
import 'package:drive_tunes/features/library/domain/repositories/media_library_repository.dart';
import 'package:drive_tunes/features/library/domain/value_objects/synchronization_result_value_object.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

final _initialSongs = [
  Song(
    id: 1,
    title: 'Before Sync Song',
    duration: const Duration(minutes: 2),
    source: Uri.parse('file:///before-sync.mp3'),
  ),
];

final _scannedSongsAfterSync = [
  Song(
    id: 1,
    title: 'Before Sync Song',
    duration: const Duration(minutes: 2),
    source: Uri.parse('file:///before-sync.mp3'),
  ),
  Song(
    id: 2,
    title: 'After Sync Song',
    duration: const Duration(minutes: 3, seconds: 30),
    source: Uri.parse('file:///after-sync.mp3'),
  ),
];

final class _FakeLibraryRepository implements LibraryRepository {
  List<Song> storedSongs = List.of(_initialSongs);

  @override
  Future<Result<List<Song>>> getSongs() async => SuccessResult(storedSongs);

  @override
  Future<Result<void>> synchronize(
    SynchronizationResultValueObject changes,
  ) async {
    final merged = [...storedSongs, ...changes.newSongs];
    storedSongs = merged
        .where((song) => !changes.deletedSongIds.contains(song.id))
        .toList();
    return SuccessResult(null);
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

final class _FakeMediaLibraryRepository implements MediaLibraryRepository {
  @override
  Future<Result<List<Song>>> scanMediaLibrary() async =>
      SuccessResult(_scannedSongsAfterSync);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AppInitializer().initialize();
    serviceContainer.allowReassignment = true;
    // Share one instance: the repository is resolved separately by GetSongsUseCase
    // and SynchronizeLibraryUseCase, and the fake keeps the stored songs in memory.
    final libraryRepository = _FakeLibraryRepository();
    serviceContainer.registerSingleton<LibraryRepository>(libraryRepository);
    serviceContainer.registerFactory<MediaLibraryRepository>(
      () => _FakeMediaLibraryRepository(),
    );
  });

  tearDown(() async {
    await serviceContainer.reset();
  });

  group('Library sync flow', () {
    testWidgets(
      'user taps the sync action and the Songs tab reflects the synchronized result',
      (tester) async {
        await tester.pumpWidget(const DriveTunesApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Songs'));
        await tester.pumpAndSettle();

        expect(find.text('Before Sync Song'), findsOneWidget);
        expect(find.text('After Sync Song'), findsNothing);

        await tester.tap(find.byIcon(Icons.refresh));
        await tester.pumpAndSettle();

        expect(find.text('Before Sync Song'), findsOneWidget);
        expect(find.text('After Sync Song'), findsOneWidget);
      },
    );
  });
}
