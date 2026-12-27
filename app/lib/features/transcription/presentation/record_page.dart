import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/server_status.dart';
import '../../usage/data/usage_repository.dart';
import '../data/transcript_repository.dart';
import '../domain/transcription_service.dart';
import 'recording_controller.dart';
import 'service_choice_controller.dart';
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
        RecordingPhase.idle => _StartView(
          notice: recording.notice,
          suggestGroq: recording.suggestGroq,
        ),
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
  const _StartView({required this.notice, required this.suggestGroq});

  final String? notice;
  final bool suggestGroq;

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    TranscriptionService service,
  ) async {
    final receiver = service == TranscriptionService.auto
        ? 'Deepgram o Groq'
        : service.label;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hai il consenso di tutti?'),
        content: Text(
          'Prima di registrare avvisa le persone presenti e chiedi il loro '
          'consenso. L\'audio viene inviato a $receiver per la trascrizione; '
          'il testo viene poi analizzato da Groq. Sul telefono si salva solo '
          'il testo.',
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
      await ref.read(recordingProvider.notifier).start(service: service);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serverReady = ref.watch(serverStatusProvider) == ServerStatus.ready;
    final service =
        ref.watch(serviceChoiceProvider).value ?? TranscriptionService.auto;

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
            if (suggestGroq)
              FilledButton.tonalIcon(
                onPressed: serverReady
                    ? () => _start(context, ref, TranscriptionService.groq)
                    : null,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Continua con Groq'),
              ),
            SegmentedButton<TranscriptionService>(
              showSelectedIcon: false,
              segments: [
                for (final item in TranscriptionService.values)
                  ButtonSegment(value: item, label: Text(item.label)),
              ],
              selected: {service},
              onSelectionChanged: (selection) => ref
                  .read(serviceChoiceProvider.notifier)
                  .choose(selection.single),
            ),
            Text(service.description, textAlign: TextAlign.center),
            if (serverReady) const _QuotaText(),
            FilledButton.icon(
              // onPressed null disattiva il pulsante.
              onPressed: serverReady
                  ? () => _start(context, ref, service)
                  : null,
              icon: const Icon(Icons.fiber_manual_record),
              label: const Text('Inizia a registrare'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quota già usata: per ogni servizio conta il limite più vicino.
class _QuotaText extends ConsumerWidget {
  const _QuotaText();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(usageProvider).value ?? const [];
    final parts = <String>[];
    for (final (name, label) in const [
      ('deepgram', 'Deepgram'),
      ('groq-whisper', 'Groq'),
    ]) {
      final limits = usage
          .where((item) => item.service == name)
          .expand((item) => item.limits)
          .map((limit) => limit.percentage);
      if (limits.isEmpty) continue;
      final left = (90 - limits.reduce(max)).clamp(0, 90) / 90 * 100;
      parts.add('$label ${left.round()}%');
    }
    if (parts.isEmpty) return const SizedBox.shrink();
    return Text(
      'Quota rimasta: ${parts.join(' · ')}',
      style: Theme.of(context).textTheme.bodySmall,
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
          subtitle: Text(recording.service?.label ?? ''),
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
              ? Center(
                  child: Text(
                    recording.service == TranscriptionService.groq
                        ? 'In ascolto...\nIl testo arriva ogni 80 secondi circa.'
                        : 'In ascolto...',
                    textAlign: TextAlign.center,
                  ),
                )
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
