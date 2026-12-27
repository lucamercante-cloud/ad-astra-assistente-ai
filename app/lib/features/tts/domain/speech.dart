/// Velocità tra cui scegliere, nella scala di iOS (0.5 è quella normale).
enum SpeechSpeed {
  slow('Lenta', 0.42),
  normal('Normale', 0.5),
  fast('Veloce', 0.55),
  faster('Molto veloce', 0.6);

  const SpeechSpeed(this.label, this.rate);

  final String label;
  final double rate;

  static SpeechSpeed parse(String? name) => values.asNameMap()[name] ?? normal;
}

enum SpeechStatus { playing, paused, finished }

class SpeechEvent {
  const SpeechEvent(this.status, this.index);

  final SpeechStatus status;

  /// Quale dei testi inviati si sta leggendo.
  final int index;
}

/// Un testo lungo si legge a pezzi: cambiando velocità si riparte dal pezzo in
/// corso e non dall'inizio.
List<String> splitForSpeech(String text) => [
  for (final part in text.split(RegExp(r'\n|(?<=[.!?])\s+')))
    if (part.trim().isNotEmpty) part.trim(),
];
