import 'dart:convert';

import 'package:ad_astra/core/api_client.dart';
import 'package:ad_astra/core/database.dart';
import 'package:ad_astra/features/insights/data/analysis_repository.dart';
import 'package:ad_astra/features/insights/domain/analysis.dart';
import 'package:ad_astra/features/insights/domain/transcript_splitter.dart';
import 'package:ad_astra/features/insights/presentation/analysis_controller.dart';
import 'package:ad_astra/features/settings/data/settings_repository.dart';
import 'package:ad_astra/features/transcription/data/transcript_repository.dart';
import 'package:ad_astra/features/transcription/domain/transcript.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers.dart';

void main() {
  Transcript transcriptOf(
    List<TranscriptSegment> segments, [
    Map<int, String> names = const {},
  ]) => Transcript(
    summary: TranscriptSummary(
      id: 1,
      title: null,
      startedAt: DateTime(2027),
      duration: Duration.zero,
    ),
    segments: segments,
    speakerNames: names,
  );

  group('Divisione del testo', () {
    final sentence = 'Questa è una frase di prova. ' * 40;
    final segments = [
      for (var i = 0; i < 30; i++)
        TranscriptSegment(speaker: i % 2, text: sentence, start: 0),
    ];

    test('le parti stanno nel limite e non perdono testo', () {
      final parts = splitTranscript(transcriptOf(segments));
      expect(parts.length, greaterThan(2));
      expect(parts.every((part) => part.length <= maxPartLength), isTrue);
      expect(
        RegExp('frase di prova').allMatches(parts.join()),
        hasLength(1200),
      );
    });

    test('rinominare una persona non cambia le parti', () {
      final renamed = splitTranscript(transcriptOf(segments, {0: 'A' * 80}));
      expect(
        renamed,
        hasLength(splitTranscript(transcriptOf(segments)).length),
      );
      expect(renamed.every((part) => part.length <= maxPartLength), isTrue);
    });

    test('spezza un monologo lunghissimo, anche senza punti', () {
      for (final text in ['parola ' * 5000, 'x' * 30000]) {
        final parts = splitTranscript(
          transcriptOf([
            TranscriptSegment(speaker: null, text: text, start: 0),
          ]),
        );
        expect(parts.every((part) => part.length <= maxPartLength), isTrue);
        final count = parts.join().replaceAll(RegExp(r'\s'), '').length;
        expect(count, text.replaceAll(' ', '').length);
      }
    });
  });

  group('Analisi', () {
    late AppDatabase database;
    late List<http.Request> requests;
    late http.Response Function(http.Request request) answer;

    setUp(() {
      database = memoryDatabase();
      addTearDown(database.close);
      requests = [];
      answer = (_) => jsonResponse(analysisJson);
    });

    ProviderContainer open() {
      final container = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          databaseProvider.overrideWithValue(database),
          analysisPauseProvider.overrideWithValue(Duration.zero),
          httpClientProvider.overrideWithValue(
            MockClient((request) async {
              requests.add(request);
              return answer(request);
            }),
          ),
        ],
      );
      container.listen(analysisProvider, (_, _) {});
      return container;
    }

    Future<int> record(int sentences) async {
      final repository = TranscriptRepository(database);
      final id = await repository.create(
        service: 'groq',
        startedAt: DateTime(2027, 1, 3, 23, 30),
      );
      await repository.addSegments(id, [
        for (var i = 0; i < sentences; i++)
          TranscriptSegment(speaker: null, text: 'Frase. ' * 100, start: 0),
      ], duration: Duration.zero);
      return id;
    }

    Future<Analysis?> resultOf(int id) =>
        AnalysisRepository(database).watch(id).first;

    test('una lunga riprende dalla parte mancante e non ripete voci', () async {
      final id = await record(40); // 28.000 caratteri: 3 parti
      answer = (_) => requests.length == 2
          ? jsonResponse({}, 502)
          : jsonResponse(analysisJson);
      final first = open();
      await first.read(analysisProvider.notifier).start(id);
      expect(first.read(analysisProvider).errors[id], contains('non risponde'));
      expect(await resultOf(id), isNull);
      first.dispose();

      // l'app si riapre: la prima parte non si richiede di nuovo
      requests.clear();
      answer = (request) => jsonResponse(
        request.url.path.endsWith('merge')
            ? {
                'title': 'Unito',
                'category': 'Studio',
                'summary': 'Tutto.',
                'keyPoints': ['Uno'],
              }
            : analysisJson,
      );
      await open().read(analysisProvider.notifier).resumeUnfinished();
      // l'analisi prosegue da sola: si aspetta il risultato
      for (var i = 0; i < 500 && await resultOf(id) == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(requests.map((request) => request.url.path), [
        '/api/analysis',
        '/api/analysis',
        '/api/analysis/merge',
      ]);
      expect(jsonDecode(requests.first.body)['recordedOn'], '2027-01-03');
      final result = (await resultOf(id))!;
      expect((result.title, result.summary), ('Unito', 'Tutto.'));
      expect(result.items.map((item) => item.text), [
        'Uno',
        'Finire le icone',
        'Chiamata',
        'Fornitore italiano',
      ]);
      expect(await AnalysisRepository(database).findUnfinished(), isEmpty);
    });

    test(
      'aspetta il limite al minuto, si ferma a quello giornaliero',
      () async {
        final id = await record(1);
        http.Response limited(String seconds) =>
            http.Response('{}', 429, headers: {'retry-after': seconds});

        answer = (_) => limited('36000');
        final container = open();
        await container.read(analysisProvider.notifier).start(id);
        expect(
          container.read(analysisProvider).errors[id],
          contains('tra 10 ore'),
        );
        expect(requests, hasLength(1));

        answer = (_) =>
            requests.length == 2 ? limited('1') : jsonResponse(analysisJson);
        await container.read(analysisProvider.notifier).start(id);
        expect(container.read(analysisProvider).errors, isEmpty);
        expect((await resultOf(id))!.category, 'Lavoro');
      },
    );

    test('il titolo scritto a mano non viene sostituito', () async {
      final id = await record(1);
      final repository = TranscriptRepository(database);
      await repository.rename(id, 'Il mio titolo');
      await open().read(analysisProvider.notifier).start(id);
      expect((await repository.watchAll().first).single.title, 'Il mio titolo');
      await repository.rename(id, '');
      expect(
        (await repository.watchAll().first).single.title,
        'Consegna del sito',
      );
      await repository.delete(id);
      expect(await database.select(database.analysisItems).get(), isEmpty);
    });
  });

  test('aggiornare l\'app conserva le trascrizioni già salvate', () async {
    final database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(
          // il database della versione precedente
          setup: (raw) => raw.execute('''
            CREATE TABLE transcripts (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, title TEXT NULL, started_at INTEGER NOT NULL, duration_seconds INTEGER NOT NULL DEFAULT 0, service TEXT NOT NULL);
            CREATE TABLE segments (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, transcript_id INTEGER NOT NULL REFERENCES transcripts (id) ON DELETE CASCADE, speaker INTEGER NULL, content TEXT NOT NULL, start_seconds REAL NOT NULL);
            CREATE TABLE speaker_names (transcript_id INTEGER NOT NULL REFERENCES transcripts (id) ON DELETE CASCADE, speaker INTEGER NOT NULL, name TEXT NOT NULL, PRIMARY KEY (transcript_id, speaker));
            INSERT INTO transcripts VALUES (1, 'Vecchia', 1798000000, 60, 'deepgram');
            INSERT INTO segments VALUES (1, 1, 0, 'Ciao', 0);
            INSERT INTO speaker_names VALUES (1, 0, 'Anna');
            PRAGMA user_version = 1;
          '''),
        ),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(database.close);

    final old = (await TranscriptRepository(database).watch(1).first)!;
    expect(
      (old.summary.title, old.segments.single.text, old.speakerLabel(0)),
      ('Vecchia', 'Ciao', 'Anna'),
    );
    final repository = AnalysisRepository(database);
    await repository.saveResult(1, Analysis.fromJson(analysisJson));
    expect((await repository.watch(1).first)!.items, hasLength(4));
  });
}
