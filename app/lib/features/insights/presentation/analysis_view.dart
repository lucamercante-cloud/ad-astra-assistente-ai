import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../tts/presentation/reader_bar.dart';
import '../../translation/presentation/translation_page.dart';
import '../data/analysis_repository.dart';
import '../data/calendar_service.dart';
import '../domain/analysis.dart';
import 'analysis_controller.dart';

class AnalysisView extends ConsumerWidget {
  const AnalysisView({super.key, required this.transcriptId});

  final int transcriptId;

  Future<void> _restart(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rifare l\'analisi?'),
        content: const Text(
          'Quella attuale viene sostituita, comprese le caselle spuntate. '
          'Gli impegni già nel calendario restano lì.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Rifai'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(analysisProvider.notifier).restart(transcriptId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analysisProvider);
    final analysis = ref.watch(analysisResultProvider(transcriptId)).value;
    final error = state.errors[transcriptId];
    final isRunning = state.runningId == transcriptId;
    final isActive = isRunning || state.queue.contains(transcriptId);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isActive) ...[
          LinearProgressIndicator(
            value: isRunning && state.total > 1
                ? state.done / state.total
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            !isRunning
                ? 'Analisi in attesa...'
                : state.total == 1
                ? 'Analisi in corso...'
                : 'Analisi in corso: passo ${state.done + 1} di '
                      '${state.total}, circa un minuto l\'uno. Se chiudi '
                      'l\'app riprende alla prossima apertura.',
          ),
          const SizedBox(height: 16),
        ],
        if (error != null) ...[
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 16),
        ],
        if (analysis != null) _Result(analysis: analysis),
        if (!isActive)
          Align(
            child: analysis == null || error != null
                ? FilledButton.icon(
                    onPressed: () =>
                        ref.read(analysisProvider.notifier).start(transcriptId),
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(error == null ? 'Analizza' : 'Riprova'),
                  )
                : TextButton(
                    onPressed: () => _restart(context, ref),
                    child: const Text('Rifai l\'analisi'),
                  ),
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.analysis});

  final Analysis analysis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    List<Widget> section(String title, AnalysisItemKind kind) {
      final items = analysis.ofKind(kind);
      return [
        if (items.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(title, style: theme.textTheme.titleMedium),
          for (final item in items) _ItemTile(item: item),
        ],
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(label: Text(analysis.category)),
        const SizedBox(height: 8),
        SelectableText(analysis.summary, style: theme.textTheme.bodyLarge),
        Wrap(
          children: [
            ListenButton(text: analysis.spokenText),
            TranslateButton(text: analysis.spokenText),
          ],
        ),
        ...section('Punti principali', AnalysisItemKind.point),
        ...section('Cose da fare', AnalysisItemKind.task),
        ...section('Appuntamenti', AnalysisItemKind.event),
        ...section('Decisioni', AnalysisItemKind.decision),
        const SizedBox(height: 24),
        Text(
          'Analisi automatica: può contenere errori. Controlla nomi e date.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});

  final AnalysisItem item;

  Future<void> _addToCalendar(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(analysisRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ref.read(calendarServiceProvider).add(item);
      if (saved) await repository.setInCalendar(item.id);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Calendario non disponibile.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = item.date;
    final details = [
      ?item.assignee,
      if (date != null)
        item.time == null
            ? formatDay(date)
            : '${formatDay(date)} alle ${item.time}',
    ];

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: switch (item.kind) {
        AnalysisItemKind.task => Checkbox(
          value: item.done,
          onChanged: (value) => ref
              .read(analysisRepositoryProvider)
              .setDone(item.id, value ?? false),
        ),
        AnalysisItemKind.event => const Icon(Icons.event),
        AnalysisItemKind.decision => const Icon(Icons.check_circle_outline),
        AnalysisItemKind.point => const Icon(Icons.circle, size: 8),
      },
      title: Text(
        item.text,
        style: item.done
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      trailing: date == null
          ? null
          : IconButton(
              tooltip: item.inCalendar
                  ? 'Già nel calendario'
                  : 'Aggiungi al calendario',
              onPressed: item.inCalendar
                  ? null
                  : () => _addToCalendar(context, ref),
              icon: Icon(
                item.inCalendar ? Icons.event_available : Icons.edit_calendar,
              ),
            ),
    );
  }
}
