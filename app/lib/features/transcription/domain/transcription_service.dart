/// Servizi tra cui scegliere. In Dart un enum può avere campi, come in Java.
enum TranscriptionService {
  auto('Automatico', 'Deepgram; finito il credito, Groq.'),
  deepgram('Deepgram', 'Testo in diretta, prova a distinguere chi parla.'),
  groq(
    'Groq',
    'Risparmia il credito Deepgram. Testo ogni 80 secondi circa, '
        'senza distinguere chi parla. Circa 25 minuti ogni ora.',
  );

  const TranscriptionService(this.label, this.description);

  final String label;
  final String description;

  static TranscriptionService parse(String? name) =>
      values.asNameMap()[name] ?? auto;
}
