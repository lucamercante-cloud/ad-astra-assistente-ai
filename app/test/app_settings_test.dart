import 'package:ad_astra/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizeServerUrl accetta solo indirizzi sicuri', () {
    const cases = {
      ' https://a.onrender.com/ ': 'https://a.onrender.com',
      'http://localhost:3000': 'http://localhost:3000',
      'http://127.0.0.1:3000/': 'http://127.0.0.1:3000',
      'http://a.onrender.com': null,
      'a.onrender.com': null,
      'https://a.com/api': null,
      'https://a.com?x=1': null,
      'https://utente:password@a.com': null,
      'ftp://a.com': null,
      '': null,
    };
    cases.forEach((input, expected) {
      expect(AppSettings.normalizeServerUrl(input), expected, reason: input);
    });
  });
}
