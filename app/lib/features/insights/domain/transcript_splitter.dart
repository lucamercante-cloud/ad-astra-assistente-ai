import '../../transcription/domain/transcript.dart';

const maxPartLength = 12000;
const _maxLabelLength = 20;

/// Divide la conversazione in parti che il backend accetta.
///
/// La lunghezza dei nomi non conta: così, se si rinomina una persona mentre
/// l'analisi è a metà, le parti restano le stesse.
List<String> splitTranscript(Transcript transcript) {
  final parts = <String>[];
  var lines = <String>[];
  var length = 0;

  void close() {
    if (lines.isEmpty) return;
    parts.add(lines.join('\n'));
    lines = [];
    length = 0;
  }

  for (final paragraph in transcript.paragraphs) {
    final speaker = paragraph.speaker;
    var label = speaker == null ? '' : transcript.speakerLabel(speaker);
    if (label.length > _maxLabelLength) {
      label = label.substring(0, _maxLabelLength);
    }
    for (final text in _chunks(paragraph.text.trim())) {
      // 3: due punti, spazio e a capo
      final cost = text.length + _maxLabelLength + 3;
      if (length + cost > maxPartLength) close();
      lines.add(label.isEmpty ? text : '$label: $text');
      length += cost;
    }
  }
  close();
  return parts;
}

/// Spezza un paragrafo molto lungo alla fine di una frase, o tra due parole.
Iterable<String> _chunks(String text) sync* {
  const max = maxPartLength ~/ 2;
  var rest = text;
  while (rest.length > max) {
    var cut = rest.lastIndexOf('. ', max);
    if (cut < max ~/ 2) cut = rest.lastIndexOf(' ', max);
    if (cut <= 0) cut = max - 1;
    yield rest.substring(0, cut + 1).trim();
    rest = rest.substring(cut + 1).trim();
  }
  if (rest.isNotEmpty) yield rest;
}
