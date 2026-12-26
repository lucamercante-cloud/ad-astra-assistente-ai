import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Microfono', () {
    testWidgets('concesso, negato e assente', (tester) async {
      Future<bool> Function() answer = () async => throw Exception('no device');
      await tester.pumpApp(microphone: () => answer());

      Future<void> tapButton() async {
        await tester.tap(find.text('Consenti il microfono'));
        await tester.pumpAndSettle();
      }

      await tapButton();
      expect(find.textContaining('non disponibile'), findsOneWidget);

      answer = () async => false;
      await tapButton();
      expect(find.textContaining('Permesso negato'), findsOneWidget);

      answer = () async => true;
      await tapButton();
      expect(find.text('Microfono attivo e pronto.'), findsOneWidget);
      expect(find.text('Consenti il microfono'), findsNothing);
    });
  });

  group('Consumi', () {
    testWidgets('mostra i servizi e i limiti', (tester) async {
      await tester.pumpApp();
      await openTab(tester, 'Consumi');

      expect(find.text('Deepgram (trascrizione)'), findsOneWidget);
      expect(find.text('Bloccato: soglia raggiunta'), findsOneWidget);
      expect(find.text('180,00 \$ di 200 \$ · Non si rinnova'), findsOneWidget);
      expect(find.text('Non ancora configurato'), findsOneWidget);
      expect(find.text('10,5%'), findsOneWidget);
      expect(find.textContaining('50 di 500 richieste'), findsOneWidget);
    });

    testWidgets('senza token porta alle Impostazioni', (tester) async {
      var apiCalls = 0;
      await tester.pumpApp(
        settings: FakeSettingsRepository(token: ''),
        backend: (request) {
          if (request.url.path.startsWith('/api')) apiCalls++;
          return fakeBackend(request);
        },
      );
      await openTab(tester, 'Consumi');
      expect(apiCalls, 0);

      await tester.tap(find.text('Apri Impostazioni'));
      await tester.pumpAndSettle();
      expect(find.text('Token personale'), findsOneWidget);
    });

    testWidgets('spiega errori e dati imprevisti', (tester) async {
      var response = jsonResponse({}, 503);
      await tester.pumpApp(
        backend: (request) async => request.url.path == '/health'
            ? jsonResponse({'status': 'ok'})
            : response,
      );
      await openTab(tester, 'Consumi');
      expect(find.textContaining('Contatore dei consumi'), findsOneWidget);

      for (final bad in [
        http.Response('<html>', 200),
        jsonResponse({'a': 1}),
        jsonResponse([
          {'service': 1},
        ]),
      ]) {
        response = bad;
        await tester.tap(find.text('Riprova'));
        await tester.pumpAndSettle();
        expect(find.text('Risposta non prevista dal server.'), findsOneWidget);
      }
    });
  });

  group('Impostazioni', () {
    testWidgets('un token nuovo sblocca i Consumi', (tester) async {
      final settings = FakeSettingsRepository(token: 'sbagliato');
      await tester.pumpApp(settings: settings);
      await openTab(tester, 'Consumi');
      expect(find.textContaining('Token non valido'), findsOneWidget);

      await openTab(tester, 'Impostazioni');
      await tester.enterText(find.byType(TextFormField).last, ' segreto\n');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(settings.saved.token, 'segreto');
      expect(find.textContaining('Token salvato'), findsOneWidget);
      expect(find.text('segreto'), findsNothing);

      await openTab(tester, 'Consumi');
      expect(find.text('Deepgram (trascrizione)'), findsOneWidget);
    });

    testWidgets('cambiare indirizzo conserva il token', (tester) async {
      final settings = FakeSettingsRepository();
      await tester.pumpApp(settings: settings);
      await openTab(tester, 'Impostazioni');

      final url = find.byType(TextFormField).first;
      await tester.enterText(url, 'http://esempio.it');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(find.text('Inserisci un indirizzo https valido'), findsOneWidget);
      expect(settings.saved.serverUrl, testServer);

      await tester.enterText(url, 'https://esempio.it/');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(settings.saved.serverUrl, 'https://esempio.it');
      expect(settings.saved.token, 'segreto');
    });
  });

  group('Stato del server', () {
    testWidgets('aspetta che il server si svegli', (tester) async {
      var awake = false;
      await tester.pumpApp(
        settle: false,
        backend: (request) async =>
            awake ? fakeBackend(request) : http.Response('', 502),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Avvio del server...'), findsOneWidget);

      awake = true;
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Avvio del server...'), findsNothing);
    });

    testWidgets('dopo troppi tentativi permette di riprovare', (tester) async {
      var online = false;
      await tester.pumpApp(
        settle: false,
        backend: (request) async => online
            ? fakeBackend(request)
            : throw http.ClientException('offline'),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 3));
      }
      expect(find.text('Server non raggiungibile'), findsOneWidget);

      online = true;
      await tester.tap(find.text('Riprova'));
      await tester.pumpAndSettle();
      expect(find.text('Server non raggiungibile'), findsNothing);
    });
  });
}
