/// Una frase, o parte di frase, detta dalla stessa persona.
class TranscriptSegment {
  const TranscriptSegment({
    required this.speaker,
    required this.text,
    required this.start,
  });

  final int? speaker;
  final String text;

  /// Secondi dall'inizio della registrazione.
  final double start;
}

/// Una riga dell'archivio, senza il testo.
class TranscriptSummary {
  const TranscriptSummary({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.duration,
    this.category,
    this.isPhoto = false,
    this.isAnalyzed = false,
  });

  final int id;

  /// Scritto dall'utente oppure, se manca, proposto dall'analisi.
  final String? title;
  final DateTime startedAt;
  final Duration duration;
  final String? category;

  /// Nasce da una foto invece che da una registrazione.
  final bool isPhoto;
  final bool isAnalyzed;
}

class Transcript {
  const Transcript({
    required this.summary,
    required this.segments,
    required this.speakerNames,
  });

  final TranscriptSummary summary;
  final List<TranscriptSegment> segments;
  final Map<int, String> speakerNames;

  String speakerLabel(int speaker) =>
      speakerNames[speaker] ?? 'Persona ${speaker + 1}';

  /// Testo semplice, per la lettura ad alta voce.
  String get plainText => [
    for (final paragraph in paragraphs)
      paragraph.speaker == null
          ? paragraph.text
          : '${speakerLabel(paragraph.speaker!)}: ${paragraph.text}',
  ].join('\n');

  /// Unisce le frasi consecutive della stessa persona, per leggerle meglio.
  /// Senza persone (Groq) ogni parte resta separata, o sarebbe un unico blocco.
  List<TranscriptSegment> get paragraphs {
    final result = <TranscriptSegment>[];
    for (final segment in segments) {
      if (segment.speaker != null &&
          result.isNotEmpty &&
          result.last.speaker == segment.speaker) {
        final last = result.removeLast();
        result.add(
          TranscriptSegment(
            speaker: last.speaker,
            text: '${last.text} ${segment.text}',
            start: last.start,
          ),
        );
      } else {
        result.add(segment);
      }
    }
    return result;
  }
}
