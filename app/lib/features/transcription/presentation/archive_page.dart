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

  /// true solo foto, false solo registrazioni, null tutto.
  bool? _photos;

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
    final hasBoth =
        all.any((item) => item.isPhoto) && all.any((item) => !item.isPhoto);
    final photos = hasBoth ? _photos : null;
    final items = [
      for (final item in all)
        if ((selected == null || item.category == selected) &&
            (photos == null || item.isPhoto == photos))
          item,
    ];

    return Column(
      children: [
        if (hasBoth || categories.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                if (hasBoth)
                  for (final (value, label) in const [
                    (false, 'Registrazioni'),
                    (true, 'Foto'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: photos == value,
                      onSelected: (selected) =>
                          setState(() => _photos = selected ? value : null),
                    ),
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
      leading: Icon(item.isPhoto ? Icons.photo_outlined : Icons.mic_none),
      title: Text(
        item.title ?? '${item.isPhoto ? 'Foto' : 'Registrazione'} del $date',
      ),
      subtitle: Text(
        [
          if (item.title != null) date,
          if (!item.isPhoto) formatDuration(item.duration),
          ?item.category,
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go('/archivio/${item.id}'),
    );
  }
}
