// How to run this test:
// flutter test integration_test/features/library/library_tabs_navigation_flow_test.dart --flavor dev
// Requires a running emulator/simulator or connected device.
//
// This flow validates that a user who opens the app (which boots directly
// into the Library tab, see lib/app/router.dart `initialLocation: '/library'`)
// can switch across the Artists, Albums, Playlists and Songs tabs and see
// the expected content for each one.
//
// The LibraryRepository and MediaLibraryRepository are overridden in GetIt
// with in-memory fakes exposing a fixed set of songs, so this test is
// isolated from the real on-device media library and the local Isar
// database.

import 'package:drive_tunes/app/app.dart';
import 'package:drive_tunes/app/initializer.dart';
import 'package:drive_tunes/core/dependency_injector.dart';
import 'package:drive_tunes/core/result.dart';
import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/domain/repositories/library_repository.dart';
import 'package:drive_tunes/features/library/domain/repositories/media_library_repository.dart';
import 'package:drive_tunes/features/library/domain/value_objects/synchronization_result_value_object.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_cover_grid.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_song_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

final _fixedSongs = [
  Song(
    id: 1,
    title: 'Integration Song One',
    duration: const Duration(minutes: 2, seconds: 10),
    source: Uri.parse('file:///integration-1.mp3'),
  ),
  Song(
    id: 2,
    title: 'Integration Song Two',
    duration: const Duration(minutes: 4, seconds: 0),
    source: Uri.parse('file:///integration-2.mp3'),
  ),
];

final class _FakeLibraryRepository implements LibraryRepository {
  @override
  Future<Result<List<Song>>> getSongs() async => SuccessResult(_fixedSongs);

  @override
  Future<Result<void>> deleteSongs(List<String> ids) async => SuccessResult(null);

  @override
  Future<Result<Song?>> getSong(String id) async => SuccessResult(null);

  @override
  Future<Result<void>> saveSongs(List<Song> songs) async => SuccessResult(null);

  @override
  Future<Result<List<Song>>> searchSong(String query) async => SuccessResult([]);

  @override
  Future<Result<void>> synchronize(
    SynchronizationResultValueObject changes,
  ) async => SuccessResult(null);
}

final class _FakeMediaLibraryRepository implements MediaLibraryRepository {
  @override
  Future<Result<List<Song>>> scanMediaLibrary() async =>
      SuccessResult(_fixedSongs);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AppInitializer().initialize();
    serviceContainer.allowReassignment = true;
    serviceContainer.registerFactory<LibraryRepository>(
      () => _FakeLibraryRepository(),
    );
    serviceContainer.registerFactory<MediaLibraryRepository>(
      () => _FakeMediaLibraryRepository(),
    );
  });

  tearDown(() async {
    await serviceContainer.reset();
  });

  group('Library tabs navigation flow', () {
    testWidgets(
      'user opens the app already on the Library tab and switches across Artists, Albums, Playlists and Songs',
      (tester) async {
        await tester.pumpWidget(const DriveTunesApp());
        await tester.pumpAndSettle();

        // The app boots directly into the Library tab.
        expect(find.text('Library'), findsWidgets);
        expect(find.byType(LibraryCoverGrid), findsOneWidget);

        await tester.tap(find.text('Albums'));
        await tester.pumpAndSettle();
        expect(find.byType(LibraryCoverGrid), findsOneWidget);
        expect(find.text('Genius Loves'), findsOneWidget);

        await tester.tap(find.text('Playlists'));
        await tester.pumpAndSettle();
        expect(find.byType(LibraryCoverGrid), findsOneWidget);
        expect(find.text('Road Trip'), findsOneWidget);

        await tester.tap(find.text('Songs'));
        await tester.pumpAndSettle();
        expect(find.byType(LibrarySongList), findsOneWidget);
        expect(find.text('Integration Song One'), findsOneWidget);
        expect(find.text('Integration Song Two'), findsOneWidget);

        await tester.tap(find.text('Artists'));
        await tester.pumpAndSettle();
        expect(find.byType(LibraryCoverGrid), findsOneWidget);
        // The grid shows the artist name as both title and subtitle.
        expect(find.text('Ray Charles'), findsWidgets);
      },
    );
  });
}
