import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';

/// Destinos de la barra de navegación, en el mismo orden que las ramas del
/// router.
const appShellNavItems = [
  DSBottomNavItem(icon: Icons.home_rounded, label: 'Home'),
  DSBottomNavItem(icon: Icons.library_music_rounded, label: 'Library'),
  DSBottomNavItem(icon: Icons.search_rounded, label: 'Search'),
  DSBottomNavItem(icon: Icons.settings_rounded, label: 'Settings'),
];

/// Estructura compartida por todas las pantallas principales: contenido de la
/// rama activa, mini-player y barra de navegación inferior.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      // Tocar la pestaña activa vuelve a la raíz de esa rama.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DSColors.canvas,
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              DSSpacing.screenPaddingCompact,
              0,
              DSSpacing.screenPaddingCompact,
              DSSpacing.xs,
            ),
            // Mock hasta conectar el estado del reproductor.
            child: DSMiniPlayer(
              title: 'Hit The Road Jack',
              artist: 'Ray Charles',
            ),
          ),
          DSBottomNav(
            items: appShellNavItems,
            currentIndex: navigationShell.currentIndex,
            onTap: _onTap,
          ),
        ],
      ),
    );
  }
}
