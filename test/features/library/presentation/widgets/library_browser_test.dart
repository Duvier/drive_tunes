import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_cover_grid.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_song_list.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/organisms/library_browser.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final _songs = [
  Song(
    id: 1,
    title: 'Only Song',
    duration: const Duration(seconds: 30),
    source: Uri.parse('file:///song.mp3'),
  ),
];

Future<void> _pump(
  WidgetTester tester, {
  required LibraryTab tab,
  required AsyncValue<List<Song>> songs,
  ValueChanged<LibraryTab>? onTabChanged,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: DSTheme.dark,
      home: Scaffold(
        body: LibraryBrowser(
          tab: tab,
          onTabChanged: onTabChanged ?? (_) {},
          songs: songs,
        ),
      ),
    ),
  );
}

void main() {
  group('LibraryBrowser', () {
    testWidgets(
      'should render the segmented control with the four expected tab labels',
      (tester) async {
        await _pump(
          tester,
          tab: LibraryTab.artists,
          songs: const AsyncValue.data([]),
        );

        expect(find.byType(DSSegmentedControl<LibraryTab>), findsOneWidget);
        expect(find.text('Artists'), findsOneWidget);
        expect(find.text('Albums'), findsOneWidget);
        expect(find.text('Playlists'), findsOneWidget);
        expect(find.text('Songs'), findsOneWidget);
      },
    );

    testWidgets(
      'should render LibraryCoverGrid for the artists/albums/playlists tabs',
      (tester) async {
        for (final tab in [
          LibraryTab.artists,
          LibraryTab.albums,
          LibraryTab.playlists,
        ]) {
          await _pump(tester, tab: tab, songs: const AsyncValue.data([]));
          expect(find.byType(LibraryCoverGrid), findsOneWidget);
        }
      },
    );

    testWidgets(
      'should render a loading indicator for the songs tab while songs is loading',
      (tester) async {
        await _pump(
          tester,
          tab: LibraryTab.songs,
          songs: const AsyncValue.loading(),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'should render an empty area for the songs tab when songs is in error state',
      (tester) async {
        await _pump(
          tester,
          tab: LibraryTab.songs,
          songs: AsyncValue.error(Exception('failed'), StackTrace.current),
        );

        expect(find.byType(LibrarySongList), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'should render LibrarySongList for the songs tab when songs has data',
      (tester) async {
        await _pump(
          tester,
          tab: LibraryTab.songs,
          songs: AsyncValue.data(_songs),
        );

        expect(find.byType(LibrarySongList), findsOneWidget);
        expect(find.text('Only Song'), findsOneWidget);
      },
    );

    testWidgets('should call onTabChanged with the tapped tab', (
      tester,
    ) async {
      LibraryTab? tapped;
      await _pump(
        tester,
        tab: LibraryTab.artists,
        songs: const AsyncValue.data([]),
        onTabChanged: (value) => tapped = value,
      );

      await tester.tap(find.text('Songs'));
      await tester.pumpAndSettle();

      expect(tapped, equals(LibraryTab.songs));
    });
  });
}
