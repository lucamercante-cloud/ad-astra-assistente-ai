import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/settings/presentation/settings_page.dart';
import '../features/transcription/presentation/microphone_page.dart';
import '../features/usage/presentation/usage_page.dart';
import '../shared/app_shell.dart';

/// Le rotte dell'app, come routes.ts nel backend.
///
/// La "shell" è la cornice con la barra in basso: ogni ramo conserva il proprio
/// stato quando si passa a un'altra scheda.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/registra',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/registra',
                builder: (context, state) => const MicrophonePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/consumi',
                builder: (context, state) => const UsagePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/impostazioni',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
