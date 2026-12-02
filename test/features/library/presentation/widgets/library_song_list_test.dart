import 'package:drive_tunes/domain/entities/song.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_song_list.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song(int id, {required Duration duration}) => Song(
  id: id,
  title: 'Song $id',
  duration: duration,
  source: Uri.parse('file:///song-$id.mp3'),
);

Future<void> _pump(WidgetTester tester, List<Song> songs) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: DSTheme.dark,
      home: Scaffold(body: LibrarySongList(songs: songs)),
    ),
  );
}

void main() {
  group('LibrarySongList', () {
    testWidgets('should render one DSSongTile per song', (tester) async {
      await _pump(tester, [
        _song(1, duration: const Duration(seconds: 90)),
        _song(2, duration: const Duration(seconds: 45)),
      ]);

      expect(find.byType(DSSongTile), findsNWidgets(2));
    });

    testWidgets(
      'should format the duration as m:ss with zero-padded seconds',
      (tester) async {
        await _pump(tester, [
          _song(1, duration: const Duration(minutes: 3, seconds: 5)),
        ]);

        expect(find.text('3:05'), findsOneWidget);
      },
    );

    testWidgets('should render nothing when the song list is empty', (
      tester,
    ) async {
      await _pump(tester, []);

      expect(find.byType(DSSongTile), findsNothing);
    });
  });
}
