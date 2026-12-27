import '../../tts/domain/speech.dart';

class TranslationLanguage {
  const TranslationLanguage({
    required this.code,
    required this.name,
    required this.supported,
    required this.installed,
  });

  /// Per esempio "it" o "en-GB".
  final String code;
  final String name;

  /// Se si può tradurre dalla lingua di partenza verso questa.
  final bool supported;
  final bool installed;
}

class TranslationOptions {
  const TranslationOptions({required this.source, required this.languages});

  final String source;
  final List<TranslationLanguage> languages;

  /// Lingue verso cui si può tradurre, prima quelle già scaricate.
  List<TranslationLanguage> get targets => [
    ...languages.where((item) => item.supported && item.installed),
    ...languages.where((item) => item.supported && !item.installed),
  ];

  /// L'ultima scelta, altrimenti italiano, o inglese se il testo è italiano.
  String? pickTarget(String? preferred) {
    final codes = targets.map((item) => item.code).toList();
    if (codes.contains(preferred)) return preferred;
    final usual = source.startsWith('it') ? 'en' : 'it';
    return codes.where((code) => code.startsWith(usual)).firstOrNull ??
        codes.firstOrNull;
  }
}

/// Un pezzo per paragrafo; quelli molto lunghi si dividono alla fine di una
/// frase, così l'originale e la traduzione restano vicini.
List<String> splitForTranslation(String text, {int maxLength = 800}) {
  final result = <String>[];
  for (final line in text.split('\n')) {
    var part = '';
    for (final sentence in splitForSpeech(line)) {
      if (part.isNotEmpty && part.length + sentence.length >= maxLength) {
        result.add(part);
        part = '';
      }
      part = part.isEmpty ? sentence : '$part $sentence';
    }
    if (part.isNotEmpty) result.add(part);
  }
  return result;
}
