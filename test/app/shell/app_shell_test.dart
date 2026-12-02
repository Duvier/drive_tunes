import 'package:drive_tunes/app/shell/app_shell.dart';
import 'package:drive_tunes/app/shell/placeholder_page.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GoRouter _buildRouter() => GoRouter(
  initialLocation: '/library',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        for (final path in ['/home', '/library', '/search', '/settings'])
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: path,
                builder: (context, state) =>
                    PlaceholderPage(title: 'page $path'),
              ),
            ],
          ),
      ],
    ),
  ],
);

void main() {
  Future<GoRouter> pumpShell(WidgetTester tester) async {
    final router = _buildRouter();
    await tester.pumpWidget(
      MaterialApp.router(theme: DSTheme.dark, routerConfig: router),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('muestra barra, mini-player y marca el índice según la ruta', (
    tester,
  ) async {
    await pumpShell(tester);
    expect(find.byType(DSMiniPlayer), findsOneWidget);
    expect(
      tester.widget<DSBottomNav>(find.byType(DSBottomNav)).currentIndex,
      1,
    );
    expect(find.text('page /library'), findsOneWidget);
  });

  testWidgets('tocar un item navega y actualiza el índice activo', (
    tester,
  ) async {
    final router = await pumpShell(tester);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.toString(), '/search');
    expect(
      tester.widget<DSBottomNav>(find.byType(DSBottomNav)).currentIndex,
      2,
    );
    expect(find.text('page /search'), findsOneWidget);
  });

  testWidgets('la barra y el mini-player persisten entre destinos', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(DSBottomNav), findsOneWidget);
    expect(find.byType(DSMiniPlayer), findsOneWidget);
  });
}
