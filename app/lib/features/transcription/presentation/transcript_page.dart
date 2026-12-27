import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../insights/presentation/analysis_view.dart';
import '../../tts/presentation/reader_bar.dart';
import '../../translation/presentation/translation_page.dart';
import '../data/transcript_repository.dart';
import '../domain/transcript.dart';
import 'recording_controller.dart';
import 'transcript_view.dart';

class TranscriptPage extends ConsumerWidget {
  const TranscriptPage({super.key, required this.id});

  final int id;

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    Transcript transcript,
  ) async {
    final title = await _askText(
      context,
      title: 'Titolo della trascrizione',
      initial: transcript.summary.title ?? '',
    );
    if (title != null) {
      await ref.read(transcriptRepositoryProvider).rename(id, title);
    }
  }

  Future<void> _renameSpeaker(
    BuildContext context,
    WidgetRef ref,
    Transcript transcript,
    int speaker,
  ) async {
    final name = await _askText(
      context,
      title: 'Chi è ${transcript.speakerLabel(speaker)}?',
      initial: transcript.speakerNames[speaker] ?? '',
    );
    if (name != null) {
      await ref
          .read(transcriptRepositoryProvider)
          .renameSpeaker(id, speaker, name);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminare la trascrizione?'),
        content: const Text('Non si può recuperare.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    await ref.read(transcriptRepositoryProvider).delete(id);
    if (context.mounted) context.go('/archivio');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(transcriptProvider(id));
    final transcript = value.value;
    final isRecording = ref.watch(
      recordingProvider.select((state) => state.transcriptId == id),
    );

    if (transcript == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: value.isLoading
              ? const CircularProgressIndicator()
              : const Text('Trascrizione non trovata.'),
        ),
      );
    }

    final summary = transcript.summary;
    // DefaultTabController collega le linguette (TabBar) alle pagine (TabBarView).
    return DefaultTabController(
      length: 2,
      // Una foto non analizzata ha solo il testo: si parte da lì.
      initialIndex: summary.isPhoto && !summary.isAnalyzed ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Analisi'),
              Tab(text: 'Testo'),
            ],
          ),
          title: Text(
            summary.title ?? (summary.isPhoto ? 'Foto' : 'Trascrizione'),
          ),
          actions: [
            IconButton(
              tooltip: 'Cambia titolo',
              onPressed: () => _rename(context, ref, transcript),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Elimina',
              // Quella in corso si può eliminare solo dopo averla fermata.
              onPressed: isRecording ? null : () => _delete(context, ref),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            isRecording
                ? const Center(child: Text('Disponibile a fine registrazione.'))
                : AnalysisView(transcriptId: id),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(
                    summary.isPhoto
                        ? formatDateTime(summary.startedAt)
                        : '${formatDateTime(summary.startedAt)} · '
                              '${formatDuration(summary.duration)}\n'
                              'Tocca il nome di una persona per cambiarlo.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Wrap(
                  children: [
                    ListenButton(text: transcript.plainText),
                    if (!isRecording)
                      TranslateButton(text: transcript.plainText),
                  ],
                ),
                Expanded(
                  child: TranscriptView(
                    transcript: transcript,
                    onSpeakerTap: (speaker) =>
                        _renameSpeaker(context, ref, transcript, speaker),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String initial,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(title: title, initial: initial),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annulla'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Salva'),
        ),
      ],
    );
  }
}
