import 'package:ad_astra/features/transcription/data/transcription_client.dart';
import 'package:ad_astra/features/transcription/domain/transcript.dart';
import 'package:ad_astra/features/transcription/domain/transcription_service.dart';
import 'package:ad_astra/features/tts/domain/speech.dart';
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

  // Nei test di interfaccia il tempo è simulato: la chiusura dell'audio e il
  // database hanno bisogno anche di un po' di tempo reale.
  // Niente pumpAndSettle: con una barra di avanzamento non finirebbe mai.
  // Con [until] aspetta che compaia, quanto serve: su GitHub il computer è
  // più lento.
  Future<void> settle(WidgetTester tester, [Finder? until]) async {
    for (var i = 1; i <= 300; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final ready = until == null ? i >= 10 : until.evaluate().isNotEmpty;
      // almeno un secondo simulato, per finire le animazioni
      if (i >= 5 && ready) return;
    }
    if (until != null) fail('Non è comparso: $until');
  }

  Future<void> startRecording(
    WidgetTester tester, {
    bool allowed = true,
  }) async {
    await tester.tap(find.text('Inizia a registrare'));
    await settle(tester, find.text('Sì, registra'));
    await tester.tap(find.text('Sì, registra'));
    await settle(
      tester,
      allowed
          ? find.text('Registrazione in corso')
          : find.textContaining('Permesso negato'),
    );
  }

  group('Foto e lettura', () {
    testWidgets('dalla foto all\'archivio, letta ad alta voce', (tester) async {
      final photos = FakePhotos();
      final speech = FakeSpeech();
      final settings = FakeSettingsRepository();
      await tester.pumpApp(photos: photos, speech: speech, settings: settings);
      await openTab(tester, 'Foto');

      await tester.tap(find.text('Scatta una foto'));
      await settle(tester, find.textContaining('Nessun testo trovato'));
      expect(find.textContaining('Nessun testo trovato'), findsOneWidget);

      photos.text = 'Orari. Aperto alle 9.';
      await tester.tap(find.text('Scegli dalla libreria'));
      await settle(tester, find.byType(TextField));
      await tester.enterText(
        find.byType(TextField),
        'Orari. Aperto alle 10. Chiuso lunedì.',
      );
      await tester.tap(find.text('Salva in Archivio'));
      await settle(tester, find.text('Testo'));
      await tester.tap(find.text('Testo'));
      await settle(tester, find.text('Ascolta'));
      expect(
        find.text('Orari. Aperto alle 10. Chiuso lunedì.'),
        findsOneWidget,
      );
      expect(find.text('00:00'), findsNothing);

      await tester.tap(find.text('Ascolta'));
      await settle(tester, find.text('Lettura'));
      expect(speech.spoken.single.$1, [
        'Orari.',
        'Aperto alle 10.',
        'Chiuso lunedì.',
      ]);
      await tester.tap(find.byTooltip('Pausa'));
      await settle(tester, find.text('Lettura in pausa'));
      await tester.tap(find.byTooltip('Riprendi'));
      await settle(tester, find.text('Lettura'));

      // cambiando velocità riparte dalla frase in corso
      speech.emit(SpeechStatus.playing, 1);
      await settle(tester);
      await tester.tap(find.byTooltip('Velocità'));
      await settle(tester, find.text('Veloce'));
      await tester.tap(find.text('Veloce'));
      await settle(tester);
      expect(speech.spoken.last.$1, ['Aperto alle 10.', 'Chiuso lunedì.']);
      expect(speech.spoken.last.$2, SpeechSpeed.fast.rate);
      expect(settings.speechSpeed, 'fast');

      speech.emit(SpeechStatus.finished, 1);
      await settle(tester);
      expect(find.text('Lettura'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await settle(tester, find.textContaining('Foto del'));
      expect(find.textContaining('Foto del'), findsOneWidget);
    });

    testWidgets('traduce, legge la traduzione e ricorda la lingua', (
      tester,
    ) async {
      final photos = FakePhotos()..text = 'Primo.\nSecondo.';
      final speech = FakeSpeech();
      final settings = FakeSettingsRepository();
      await tester.pumpApp(photos: photos, speech: speech, settings: settings);
      await openTab(tester, 'Foto');
      await tester.tap(find.text('Scatta una foto'));
      await settle(tester, find.byTooltip('Traduci'));
      await tester.tap(find.byTooltip('Traduci'));
      await settle(tester, find.text('[en] Secondo.'));
      expect(find.text('Primo.'), findsOneWidget);
      expect(find.text('[en] Primo.'), findsOneWidget);

      await tester.tap(find.text('Ascolta'));
      await settle(tester, find.text('Lettura'));
      expect(speech.language, 'en');
      expect(speech.spoken.single.$1, ['[en] Primo.', '[en] Secondo.']);

      // lingua non scaricata: spiega come fare
      await tester.tap(find.text('inglese'));
      await settle(tester, find.text('francese (da scaricare)'));
      await tester.tap(find.text('francese (da scaricare)').last);
      await settle(tester, find.textContaining('Lingue scaricate'));
      expect(find.text('Ascolta'), findsNothing);
      expect(settings.translationTarget, 'fr');

      // cambiando la lingua di partenza si ricalcolano quelle di arrivo
      await tester.tap(find.text('italiano'));
      await settle(tester, find.text('inglese'));
      await tester.tap(find.text('inglese').last);
      await settle(tester);
      expect(find.text('italiano'), findsNothing);
      expect(find.text('inglese'), findsOneWidget);
    });

    testWidgets('riconosce una pianta, anche riprovando', (tester) async {
      http.Response? answer;
      final paths = <String>[];
      await tester.pumpApp(
        backend: (request) async {
          if (request.url.path != '/api/plants') return fakeBackend(request);
          expect(request.headers['Content-Type'], 'image/jpeg');
          paths.add(request.url.toString());
          return answer ?? (throw http.ClientException('offline'));
        },
      );
      await openTab(tester, 'Foto');
      await tester.tap(find.text('Pianta'));
      await settle(tester, find.text('Foglia'));
      await tester.tap(find.text('Foglia'));
      await settle(tester);

      await tester.tap(find.text('Scatta una foto'));
      await settle(tester, find.text('Riprova con la stessa foto'));
      expect(find.textContaining('Server non raggiungibile.'), findsOneWidget);

      answer = jsonResponse(<Object>[]);
      await tester.tap(find.text('Riprova con la stessa foto'));
      await settle(tester, find.textContaining('Nessuna pianta'));
      expect(find.text('Riprova con la stessa foto'), findsNothing);

      answer = jsonResponse(plantsJson);
      await tester.tap(find.text('Scatta una foto'));
      await settle(tester, find.text('Farnia'));
      expect(paths.last, '$testServer/api/plants?organ=leaf');
      expect(find.text('87%'), findsOneWidget);
      expect(find.text('Quercus petraea'), findsOneWidget);
      expect(find.textContaining('si può mangiare'), findsOneWidget);

      await tester.tap(find.text('Salva in Archivio'));
      await settle(tester, find.textContaining('Farnia (87%)'));
      await tester.tap(find.byType(BackButton));
      await settle(tester, find.widgetWithText(FilterChip, 'Piante'));
      expect(find.text('Farnia'), findsOneWidget);
    });

    testWidgets('registrare ferma la lettura', (tester) async {
      final speech = FakeSpeech();
      final photos = FakePhotos()..text = 'Testo.';
      await tester.pumpApp(photos: photos, speech: speech);
      await openTab(tester, 'Foto');
      await tester.tap(find.text('Scatta una foto'));
      await settle(tester, find.text('Salva in Archivio'));
      await tester.tap(find.text('Salva in Archivio'));
      await settle(tester, find.text('Testo'));
      await tester.tap(find.text('Testo'));
      await settle(tester, find.text('Ascolta'));
      await tester.tap(find.text('Ascolta'));
      await settle(tester, find.byTooltip('Interrompi'));

      await openTab(tester, 'Registra');
      await startRecording(tester);
      expect(speech.stops, 1);
      expect(find.byTooltip('Interrompi'), findsNothing);
      await tester.tap(find.text('Ferma e salva'));
      await settle(tester, find.text('Inizia a registrare'));
    });
  });

  group('Registrazione', () {
    const hello = FinalText([
      TranscriptSegment(speaker: 0, text: 'Buongiorno.', start: 0),
      TranscriptSegment(speaker: 1, text: 'Salve!', start: 2),
    ], end: 3);

    testWidgets('dal consenso all\'archivio', (tester) async {
      final microphone = FakeMicrophone();
      final client = FakeClient();
      await tester.pumpApp(microphone: microphone, client: client);

      // senza consenso non parte nulla
      await tester.tap(find.text('Inizia a registrare'));
      await settle(tester, find.text('Sì, registra'));
      await tester.tap(find.text('Annulla'));
      await settle(tester);
      expect(client.connections, isEmpty);

      await startRecording(tester);
      expect(find.text('Registrazione in corso'), findsOneWidget);
      expect(microphone.isOn, isTrue);

      microphone.speak(65);
      client.last.emit(const PartialText('buongior'));
      await settle(tester, find.text('buongior'));
      expect(find.text('01:05'), findsOneWidget);
      expect(find.text('buongior'), findsOneWidget);

      client.last.emit(hello);
      await settle(tester, find.text('Persona 2 · 00:02'));
      expect(find.text('buongior'), findsNothing);
      expect(find.text('Persona 2 · 00:02'), findsOneWidget);

      await tester.tap(find.text('Ferma e salva'));
      await settle(tester, find.text('Analizza'));
      expect(microphone.isOn, isFalse);
      expect(client.last.stopRequested, isTrue);
      expect(client.last.closed, isTrue);

      // si apre il dettaglio: rinomina una persona
      expect(find.text('Analizza'), findsOneWidget); // troppo breve: non parte
      await tester.tap(find.text('Testo'));
      await settle(tester, find.text('Persona 1 · 00:00'));
      await tester.tap(find.text('Persona 1 · 00:00'));
      await settle(tester, find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Anna');
      await tester.tap(find.text('Salva'));
      await settle(tester, find.text('Anna · 00:00'));
      expect(find.text('Anna · 00:00'), findsOneWidget);

      await tester.tap(find.byTooltip('Elimina'));
      await settle(tester, find.text('Elimina'));
      await tester.tap(find.text('Elimina'));
      await settle(tester, find.text('Nessuna trascrizione salvata.'));
      expect(find.text('Nessuna trascrizione salvata.'), findsOneWidget);
    });

    testWidgets('analisi automatica, calendario e filtro', (tester) async {
      final client = FakeClient();
      final calendar = FakeCalendar()..confirm = false;
      await tester.pumpApp(client: client, calendar: calendar);
      await startRecording(tester);
      client.last.emit(
        FinalText([
          TranscriptSegment(speaker: 0, text: 'Parole ' * 20, start: 0),
        ], end: 9),
      );
      await settle(tester);
      await tester.tap(find.text('Ferma e salva'));
      await settle(tester, find.text('Consegna del sito'));

      expect(find.text('Consegna del sito'), findsOneWidget);
      expect(find.text('Anna · mer 6 gennaio'), findsOneWidget);
      expect(find.text('mar 5 gennaio alle 15:30'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await settle(
        tester,
        find.byWidgetPredicate((item) => item is Checkbox && item.value!),
      );
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      // annullato in iOS: resta da aggiungere
      final add = find.byTooltip('Aggiungi al calendario');
      await tester.tap(add.first);
      await settle(tester);
      expect(add, findsNWidgets(2));
      calendar.confirm = true;
      await tester.tap(add.first);
      await settle(tester, find.byTooltip('Già nel calendario'));
      expect(calendar.added.single.text, 'Finire le icone');
      expect(find.byTooltip('Già nel calendario'), findsOneWidget);

      await openTab(tester, 'Archivio');
      await tester.tap(find.byType(BackButton));
      await settle(tester, find.widgetWithText(FilterChip, 'Lavoro'));
      expect(find.widgetWithText(FilterChip, 'Lavoro'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilterChip, 'Lavoro'));
      await settle(tester);
      expect(find.text('Consegna del sito'), findsOneWidget);
    });

    testWidgets('senza permesso spiega cosa fare', (tester) async {
      final client = FakeClient();
      await tester.pumpApp(
        microphone: FakeMicrophone(granted: false),
        client: client,
      );
      await startRecording(tester, allowed: false);
      expect(find.textContaining('Permesso negato'), findsOneWidget);
      expect(client.connections, isEmpty);
    });

    testWidgets('alla soglia si ferma e conserva il testo', (tester) async {
      final microphone = FakeMicrophone();
      final client = FakeClient();
      await tester.pumpApp(microphone: microphone, client: client);
      await startRecording(tester);
      client.last.emit(hello);
      client.last.emit(const TranscriptionEnd('limit'));
      await settle(tester, find.text('Continua con Groq'));

      expect(find.textContaining('Limite gratuito raggiunto'), findsOneWidget);
      expect(microphone.isOn, isFalse);

      // propone Groq, senza cambiare la scelta salvata
      await tester.tap(find.text('Continua con Groq'));
      await settle(tester, find.textContaining('inviato a Groq'));
      expect(find.textContaining('inviato a Groq'), findsOneWidget);
      await tester.tap(find.text('Sì, registra'));
      await settle(tester, find.textContaining('ogni 80 secondi'));
      expect(client.requested.last, TranscriptionService.groq);
      expect(find.textContaining('ogni 80 secondi'), findsOneWidget);
      await tester.tap(find.text('Ferma e salva'));
      await settle(tester, find.text('Inizia a registrare'));
      await openTab(tester, 'Archivio');
      await settle(tester, find.textContaining('Registrazione del'));
      expect(find.textContaining('Registrazione del'), findsOneWidget);
    });

    testWidgets('ricorda il servizio scelto e mostra la quota', (tester) async {
      final settings = FakeSettingsRepository();
      final client = FakeClient();
      await tester.pumpApp(settings: settings, client: client);
      expect(find.text('Quota rimasta: Deepgram 0%'), findsOneWidget);
      await tester.tap(find.text('Groq'));
      await settle(tester);
      expect(settings.service, 'groq');
      await startRecording(tester);
      expect(client.requested, [TranscriptionService.groq]);
      await tester.tap(find.text('Ferma e salva'));
      await settle(tester, find.text('Inizia a registrare'));
    });

    testWidgets('senza voce non salva nulla', (tester) async {
      await tester.pumpApp();
      await startRecording(tester);
      await tester.tap(find.text('Ferma e salva'));
      await settle(tester, find.text('Inizia a registrare'));
      expect(find.textContaining('Nessuna voce'), findsOneWidget);
      await openTab(tester, 'Archivio');
      await settle(tester, find.text('Nessuna trascrizione salvata.'));
      expect(find.text('Nessuna trascrizione salvata.'), findsOneWidget);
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
