/// Una riga trovata nella foto. Le posizioni vanno da 0 a 1, dall'alto.
class TextLine {
  const TextLine({
    required this.text,
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
  });

  final String text;
  final double left;
  final double right;
  final double top;
  final double bottom;

  double get height => bottom - top;
}

/// Ricompone i paragrafi: in un libro una frase va a capo solo perché è finita
/// la riga, in uno scontrino o in un elenco ogni riga sta per conto suo.
String joinLines(List<TextLine> lines) {
  if (lines.isEmpty) return '';
  final buffer = StringBuffer(lines.first.text);
  final rightEdge = lines
      .map((line) => line.right)
      .reduce((a, b) => a > b ? a : b);

  for (var i = 1; i < lines.length; i++) {
    final previous = lines[i - 1];
    final line = lines[i];
    final gap = line.top - previous.bottom;
    final continues =
        gap > -previous.height * 0.5 &&
        gap < previous.height * 0.8 &&
        previous.right > rightEdge - 0.1 &&
        (line.left - previous.left).abs() < 0.05;

    if (!continues) {
      buffer.write(gap > previous.height ? '\n\n' : '\n');
      buffer.write(line.text);
      continue;
    }
    final written = buffer.toString();
    if (RegExp(r'\p{L}-$', unicode: true).hasMatch(written)) {
      // parola spezzata a fine riga
      buffer
        ..clear()
        ..write(written.substring(0, written.length - 1));
    } else {
      buffer.write(' ');
    }
    buffer.write(line.text);
  }
  return buffer.toString();
}
