import 'package:drive_tunes/features/library/presentation/ui/mocks/library_mock_data.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/molecules/library_cover_grid.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  LibraryMockItem(
    title: 'First Item',
    subtitle: 'subtitle 1',
    colors: [Colors.red, Colors.black],
  ),
  LibraryMockItem(
    title: 'Second Item',
    subtitle: 'subtitle 2',
    colors: [Colors.blue, Colors.black],
  ),
];

Future<void> _pump(WidgetTester tester, List<LibraryMockItem> items) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: DSTheme.dark,
      home: Scaffold(body: LibraryCoverGrid(items: items)),
    ),
  );
}

void main() {
  group('LibraryCoverGrid', () {
    testWidgets('should render one DSCoverTile per item', (tester) async {
      await _pump(tester, _items);

      expect(find.byType(DSCoverTile), findsNWidgets(2));
    });

    testWidgets('should render title and subtitle for each tile', (
      tester,
    ) async {
      await _pump(tester, _items);

      expect(find.text('First Item'), findsOneWidget);
      expect(find.text('subtitle 1'), findsOneWidget);
      expect(find.text('Second Item'), findsOneWidget);
      expect(find.text('subtitle 2'), findsOneWidget);
    });

    testWidgets('should render an empty grid when items is empty', (
      tester,
    ) async {
      await _pump(tester, const []);

      expect(find.byType(DSCoverTile), findsNothing);
    });
  });
}
