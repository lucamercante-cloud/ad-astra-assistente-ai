import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/server_status.dart';

/// Visibile solo finché il server non è pronto.
class ServerBanner extends ConsumerWidget {
  const ServerBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    return switch (ref.watch(serverStatusProvider)) {
      ServerStatus.ready => const SizedBox.shrink(),
      ServerStatus.starting => ListTile(
        tileColor: colors.secondaryContainer,
        textColor: colors.onSecondaryContainer,
        leading: const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        title: const Text('Avvio del server...'),
        subtitle: const Text('Può richiedere circa un minuto.'),
      ),
      ServerStatus.unreachable => ListTile(
        tileColor: colors.errorContainer,
        textColor: colors.onErrorContainer,
        title: const Text('Server non raggiungibile'),
        trailing: TextButton(
          onPressed: () => ref.read(serverStatusProvider.notifier).check(),
          child: const Text('Riprova'),
        ),
      ),
    };
  }
}
