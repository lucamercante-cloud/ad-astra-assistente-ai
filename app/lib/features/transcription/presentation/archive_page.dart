import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../data/transcript_repository.dart';
import '../domain/transcript.dart';

class ArchivePage extends ConsumerStatefulWidget {
  const ArchivePage({super.key});

  @override
  ConsumerState<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends ConsumerState<ArchivePage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Archivio')),
      body: switch (ref.watch(transcriptListProvider)) {
        AsyncData(value: []) => const Center(
          child: Text('Nessuna trascrizione salvata.'),
        ),
        AsyncData(:final value) => _list(value),
        AsyncError() => const Center(
          child: Text('Archivio non disponibile su questo dispositivo.'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _list(List<TranscriptSummary> all) {
    final categories = {for (final item in all) ?item.category}.toList()
      ..sort();
    // Se l'ultima di una categoria è stata eliminata, il filtro si annulla.
    final selected = categories.contains(_category) ? _category : null;
    final items = [
      for (final item in all)
        if (selected == null || item.category == selected) item,
    ];

    return Column(
      children: [
        if (categories.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                for (final category in categories)
                  FilterChip(
                    label: Text(category),
                    selected: category == selected,
                    onSelected: (value) =>
                        setState(() => _category = value ? category : null),
                  ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => _tile(items[index]),
          ),
        ),
      ],
    );
  }

  Widget _tile(TranscriptSummary item) {
    final date = formatDateTime(item.startedAt);
    return ListTile(
      title: Text(item.title ?? 'Registrazione del $date'),
      subtitle: Text(
        [
          if (item.title != null) date,
          formatDuration(item.duration),
          ?item.category,
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go('/archivio/${item.id}'),
    );
  }
}
