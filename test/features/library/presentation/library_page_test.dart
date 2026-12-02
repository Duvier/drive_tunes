import 'package:drive_tunes/core/app_failures.dart';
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
import 'package:drive_tunes/features/library/presentation/ui/pages/library_page.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final _songs = [
  Song(
    id: 1,
    title: 'Hit The Road Jack',
    duration: const Duration(minutes: 3, seconds: 5),
    source: Uri.parse('file:///a.mp3'),
  ),
];

class _FakeLibraryRepository implements LibraryRepository {
  bool shouldFailGetSongs = false;

  @override
  Future<Result<List<Song>>> getSongs() async {
    if (shouldFailGetSongs) {
      return FailureResult(UnknownFailure());
    }
    return SuccessResult(_songs);
  }

  @override
  Future<Result<void>> synchronize(
    SynchronizationResultValueObject changes,
  ) async => SuccessResult(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMediaLibraryRepository implements MediaLibraryRepository {
  int scans = 0;

  @override
  Future<Result<List<Song>>> scanMediaLibrary() async {
    scans++;
    return SuccessResult(_songs);
  }
}

class _FakeUiErrorBus implements UiErrorBus {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeMediaLibraryRepository media;
  late _FakeLibraryRepository repo;

  Future<void> pumpPage(
    WidgetTester tester, {
    bool failInitialLoad = false,
  }) async {
    media = _FakeMediaLibraryRepository();
    repo = _FakeLibraryRepository()..shouldFailGetSongs = failInitialLoad;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          libraryProvider.overrideWith(
            () => LibraryNotifier(
              getSongsUseCase: GetSongsUseCase(libraryRepository: repo),
              synchronizeLibraryUseCase: SynchronizeLibraryUseCase(
                mediaLibraryRepository: media,
                libraryRepository: repo,
                librarySynchronizer: LibrarySynchronizerService(),
              ),
              uiErrorBus: _FakeUiErrorBus(),
            ),
          ),
        ],
        child: MaterialApp(theme: DSTheme.dark, home: const LibraryPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('muestra pestañas y grilla mock, sin navegación propia', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Artists'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Playlists'), findsOneWidget);
    expect(find.text('Ray Charles'), findsWidgets);
    expect(find.byType(DSMiniPlayer), findsNothing);
    expect(find.byType(DSBottomNav), findsNothing);
  });

  testWidgets('la pestaña Songs conserva la lista real de canciones', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.tap(find.text('Songs'));
    await tester.pumpAndSettle();
    expect(find.byType(DSSongTile), findsOneWidget);
    expect(find.text('3:05'), findsOneWidget);
  });

  testWidgets('el botón de refrescar sincroniza la biblioteca', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(media.scans, 1);
  });

  testWidgets(
    'should render without the Songs list when the initial load fails and keep Artists/Albums/Playlists usable',
    (tester) async {
      await pumpPage(tester, failInitialLoad: true);

      // Artists/Albums/Playlists use mock data, unaffected by the songs load.
      expect(find.text('Artists'), findsOneWidget);
      expect(find.text('Albums'), findsOneWidget);
      expect(find.text('Playlists'), findsOneWidget);
      expect(find.text('Ray Charles'), findsWidgets);

      await tester.tap(find.text('Songs'));
      await tester.pumpAndSettle();

      expect(find.byType(DSSongTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );
}
