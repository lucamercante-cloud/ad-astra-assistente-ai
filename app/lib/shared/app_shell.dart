import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/server_status.dart';
import '../features/insights/presentation/analysis_controller.dart';
import '../features/tts/presentation/reader_bar.dart';
import 'server_banner.dart';

/// Cornice comune: avviso sullo stato del server e barra di navigazione.
///
/// ConsumerStatefulWidget è uno StatefulWidget che può leggere i provider
/// di Riverpod tramite `ref`.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Al ritorno nell'app il server potrebbe essersi sospeso di nuovo.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(serverStatusProvider.notifier).check(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(serverStatusProvider, (previous, next) {
      if (next == ServerStatus.ready && previous != next) {
        ref.read(analysisProvider.notifier).resumeUnfinished();
      }
    });

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: widget.shell),
          const ReaderBar(),
          const ServerBanner(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.shell.currentIndex,
        onDestinationSelected: widget.shell.goBranch,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.mic_none),
            selectedIcon: Icon(Icons.mic),
            label: 'Registra',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_camera_outlined),
            selectedIcon: Icon(Icons.photo_camera),
            label: 'Foto',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: 'Archivio',
          ),
          NavigationDestination(icon: Icon(Icons.data_usage), label: 'Consumi'),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Impostazioni',
          ),
        ],
      ),
    );
  }
}
