import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../data/transcript_repository.dart';

class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Archivio')),
      body: switch (ref.watch(transcriptListProvider)) {
        AsyncData(value: []) => const Center(
          child: Text('Nessuna trascrizione salvata.'),
        ),
        AsyncData(:final value) => ListView.builder(
          itemCount: value.length,
          itemBuilder: (context, index) {
            final item = value[index];
            final date = formatDateTime(item.startedAt);
            final duration = formatDuration(item.duration);
            return ListTile(
              title: Text(item.title ?? 'Registrazione del $date'),
              subtitle: Text(
                item.title == null ? duration : '$date · $duration',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/archivio/${item.id}'),
            );
          },
        ),
        AsyncError() => const Center(
          child: Text('Archivio non disponibile su questo dispositivo.'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
