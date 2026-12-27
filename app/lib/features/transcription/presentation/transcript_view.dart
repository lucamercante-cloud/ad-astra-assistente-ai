import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../domain/transcript.dart';

/// Il testo diviso per persona, usato sia in diretta sia nell'archivio.
class TranscriptView extends StatelessWidget {
  const TranscriptView({
    super.key,
    required this.transcript,
    this.partial = '',
    this.reverse = false,
    this.onSpeakerTap,
  });

  final Transcript transcript;
  final String partial;

  /// In diretta la lista parte dal basso, così l'ultima frase è sempre visibile.
  final bool reverse;
  final void Function(int speaker)? onSpeakerTap;

  @override
  Widget build(BuildContext context) {
    final paragraphs = transcript.paragraphs;
    final items = <Widget>[
      for (final paragraph in paragraphs) _paragraph(context, paragraph),
      if (partial.isNotEmpty)
        Text(
          partial,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      reverse: reverse,
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, index) =>
          items[reverse ? items.length - 1 - index : index],
    );
  }

  Widget _paragraph(BuildContext context, TranscriptSegment paragraph) {
    final theme = Theme.of(context);
    final colors = [
      theme.colorScheme.primary,
      theme.colorScheme.tertiary,
      theme.colorScheme.error,
      theme.colorScheme.secondary,
    ];
    final speaker = paragraph.speaker;
    final time = formatDuration(
      Duration(milliseconds: (paragraph.start * 1000).round()),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!transcript.summary.isPhoto)
          InkWell(
            onTap: speaker == null || onSpeakerTap == null
                ? null
                : () => onSpeakerTap!(speaker),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                speaker == null
                    ? time
                    : '${transcript.speakerLabel(speaker)} · $time',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: speaker == null
                      ? null
                      : colors[speaker % colors.length],
                ),
              ),
            ),
          ),
        SelectableText(paragraph.text, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
