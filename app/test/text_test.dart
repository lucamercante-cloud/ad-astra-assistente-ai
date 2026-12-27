import 'package:ad_astra/features/ocr/domain/text_line.dart';
import 'package:ad_astra/features/tts/domain/speech.dart';
import 'package:ad_astra/features/translation/domain/translation.dart';
import 'package:flutter_test/flutter_test.dart';

TextLine line(
  String text,
  double top, {
  double left = 0.1,
  double right = 0.9,
}) => TextLine(
  text: text,
  left: left,
  right: right,
  top: top,
  bottom: top + 0.02,
);

void main() {
  test('unisce le righe di un paragrafo e le parole spezzate', () {
    expect(
      joinLines([
        line('La mattina si alza-', 0.10),
        line('rono presto e poi', 0.13),
        line('uscirono.', 0.16, right: 0.3),
        line('Nuovo paragrafo.', 0.25, right: 0.4),
      ]),
      'La mattina si alzarono presto e poi uscirono.\n\nNuovo paragrafo.',
    );
  });

  test('lascia separate le righe di un elenco', () {
    expect(
      joinLines([
        line('Pane 2,50', 0.10, right: 0.4),
        line('Latte 1,80', 0.13, right: 0.42),
        line('Totale da pagare in cassa 4,30', 0.16),
      ]),
      'Pane 2,50\nLatte 1,80\nTotale da pagare in cassa 4,30',
    );
    expect(joinLines([]), '');
  });

  test('divide i paragrafi lunghi solo a fine frase', () {
    expect(splitForTranslation('Uno. Due.\n\nTre.'), ['Uno. Due.', 'Tre.']);
    expect(splitForTranslation('Uno due. Tre. Quattro.', maxLength: 12), [
      'Uno due.',
      'Tre.',
      'Quattro.',
    ]);
  });

  test('divide in frasi senza perdere testo', () {
    expect(splitForSpeech('Ciao! Come va?\n\nBene...'), [
      'Ciao!',
      'Come va?',
      'Bene...',
    ]);
    expect(splitForSpeech('Costa 2.50 euro').join(), 'Costa 2.50 euro');
    expect(splitForSpeech(' \n '), isEmpty);
  });
}
