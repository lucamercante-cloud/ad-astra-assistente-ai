import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/server_status.dart';
import '../data/transcript_repository.dart';
import 'recording_controller.dart';
import 'transcript_view.dart';

class RecordPage extends ConsumerWidget {
  const RecordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.listen esegue un'azione al cambio di stato, senza ridisegnare.
    ref.listen(recordingProvider, (previous, next) {
      final savedId = next.savedId;
      if (savedId == null || previous?.savedId == savedId) return;
      if (next.notice == null) context.go('/archivio/$savedId');
    });

    final recording = ref.watch(recordingProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Registra')),
      body: switch (recording.phase) {
        RecordingPhase.idle => _StartView(notice: recording.notice),
        RecordingPhase.connecting => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: [
              CircularProgressIndicator(),
              Text('Collegamento al servizio...'),
            ],
          ),
        ),
        _ => _LiveView(recording: recording),
      },
    );
  }
}

class _StartView extends ConsumerWidget {
  const _StartView({required this.notice});

  final String? notice;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hai il consenso di tutti?'),
        content: const Text(
          'Prima di registrare avvisa le persone presenti e chiedi il loro '
          'consenso. L\'audio viene inviato a Deepgram per la trascrizione; '
          'sul telefono si salva solo il testo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sì, registra'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(recordingProvider.notifier).start();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serverReady = ref.watch(serverStatusProvider) == ServerStatus.ready;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            Icon(
              Icons.mic_none,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              notice ?? 'Trascrivi una conversazione in diretta.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            FilledButton.icon(
              // onPressed null disattiva il pulsante.
              onPressed: serverReady ? () => _start(context, ref) : null,
              icon: const Icon(Icons.fiber_manual_record),
              label: const Text('Inizia a registrare'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveView extends ConsumerWidget {
  const _LiveView({required this.recording});

  final RecordingState recording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final id = recording.transcriptId;
    final transcript = id == null
        ? null
        : ref.watch(transcriptProvider(id)).value;
    final isEmpty =
        (transcript?.segments.isEmpty ?? true) && recording.partial.isEmpty;

    return Column(
      children: [
        ListTile(
          tileColor: colors.errorContainer,
          textColor: colors.onErrorContainer,
          iconColor: colors.error,
          leading: const Icon(Icons.fiber_manual_record),
          title: Text(switch (recording.phase) {
            RecordingPhase.reconnecting =>
              'Riconnessione... l\'audio non va perso',
            RecordingPhase.stopping => 'Salvataggio...',
            _ => 'Registrazione in corso',
          }),
          subtitle: const Text('Deepgram'),
          trailing: Text(
            formatDuration(recording.elapsed),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.onErrorContainer,
              // Cifre della stessa larghezza: il tempo non "balla".
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Expanded(
          child: transcript == null || isEmpty
              ? const Center(child: Text('In ascolto...'))
              : TranscriptView(
                  transcript: transcript,
                  partial: recording.partial,
                  reverse: true,
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: recording.phase == RecordingPhase.stopping
                ? null
                : () => ref.read(recordingProvider.notifier).stop(),
            icon: const Icon(Icons.stop),
            label: const Text('Ferma e salva'),
          ),
        ),
      ],
    );
  }
}
