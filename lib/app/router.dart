import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:drive_tunes/app/shell/app_shell.dart';
import 'package:drive_tunes/app/shell/placeholder_page.dart';
import 'package:drive_tunes/features/library/presentation/ui/pages/library_page.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/library',
  routes: [
    // El orden de las ramas debe coincidir con `appShellNavItems`.
    StatefulShellRoute.indexedStack(
      builder: (_, __, navigationShell) => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const PlaceholderPage(title: 'Home'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const LibraryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) =>
                  const PlaceholderPage(title: 'Search'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) =>
                  const PlaceholderPage(title: 'Settings'),
            ),
          ],
        ),
      ],
    ),
  ],
);
