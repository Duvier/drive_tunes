import 'package:drive_tunes/features/library/presentation/providers/library_provider.dart';
import 'package:drive_tunes/features/library/presentation/ui/widgets/organisms/library_browser.dart';
import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LibraryPage extends HookConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraryState = ref.watch(libraryProvider);
    final tab = useState(LibraryTab.artists);

    return Scaffold(
      backgroundColor: DSColors.canvas,
      appBar: AppBar(
        backgroundColor: DSColors.canvas,
        centerTitle: true,
        title: Text('Library', style: DSTypography.h2),
        actions: [
          IconButton(
            tooltip: 'Sync library',
            icon: const Icon(Icons.refresh, color: DSColors.textSecondary),
            onPressed: () {
              final libraryNotifier = ref.read(libraryProvider.notifier);
              libraryNotifier.synchronize();
            },
          ),
        ],
      ),
      body: LibraryBrowser(
        tab: tab.value,
        onTabChanged: (value) => tab.value = value,
        songs: libraryState,
      ),
    );
  }
}
