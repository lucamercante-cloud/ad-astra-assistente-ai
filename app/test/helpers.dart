import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:ad_astra/core/api_client.dart';
import 'package:ad_astra/core/api_exception.dart';
import 'package:ad_astra/core/database.dart';
import 'package:ad_astra/features/insights/data/calendar_service.dart';
import 'package:ad_astra/features/insights/domain/analysis.dart';
import 'package:ad_astra/features/insights/presentation/analysis_controller.dart';
import 'package:ad_astra/features/ocr/data/photo_service.dart';
import 'package:ad_astra/features/settings/data/settings_repository.dart';
import 'package:ad_astra/features/settings/domain/app_settings.dart';
import 'package:ad_astra/features/transcription/data/microphone_service.dart';
import 'package:ad_astra/features/transcription/data/transcription_client.dart';
import 'package:ad_astra/features/transcription/domain/transcription_service.dart';
import 'package:ad_astra/features/tts/data/speech_service.dart';
import 'package:ad_astra/features/tts/domain/speech.dart';
import 'package:ad_astra/features/translation/data/translation_service.dart';
import 'package:ad_astra/features/translation/domain/translation.dart';
import 'package:ad_astra/main.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const testServer = 'https://server.test';

// Sostituisce il portachiavi, che nei test non esiste.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({String token = 'segreto'})
    : saved = AppSettings(serverUrl: testServer, token: token);

  AppSettings saved;
  String? service;
  String? speechSpeed;
  String? translationTarget;

  @override
  Future<String?> loadTranslationTarget() async => translationTarget;

  @override
  Future<void> saveTranslationTarget(String code) async =>
      translationTarget = code;

  @override
  Future<String?> loadSpeechSpeed() async => speechSpeed;

  @override
  Future<void> saveSpeechSpeed(String speed) async => speechSpeed = speed;

  @override
  Future<String?> loadService() async => service;

  @override
  Future<void> saveService(String service) async => this.service = service;

  @override
  Future<AppSettings> load() async => saved;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

class FakeMicrophone implements MicrophoneService {
  FakeMicrophone({this.granted = true});

  bool granted;
  StreamController<Uint8List>? _audio;

  bool get isOn => _audio != null;

  void speak(int seconds) =>
      _audio!.add(Uint8List(seconds * MicrophoneService.bytesPerSecond));

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<Stream<Uint8List>> start() async =>
      (_audio = StreamController<Uint8List>()).stream;

  @override
  Future<void> stop() async {
    unawaited(_audio?.close());
    _audio = null;
  }

  @override
  Future<void> dispose() async {}
}

/// Finto servizio di trascrizione, comandato dal test.
class FakeClient implements TranscriptionClient {
  final connections = <FakeConnection>[];
  final requested = <TranscriptionService>[];
  bool online = true;

  FakeConnection get last => connections.last;

  @override
  Future<TranscriptionConnection> connect(
    AppSettings settings,
    TranscriptionService service,
  ) async {
    requested.add(service);
    if (!online) throw const ApiException(ApiErrorKind.offline);
    final connection = FakeConnection();
    connections.add(connection);
    connection.emit(
      TranscriptionReady(
        service == TranscriptionService.auto
            ? TranscriptionService.deepgram
            : service,
      ),
    );
    return connection;
  }
}

class FakeConnection implements TranscriptionConnection {
  final _events = StreamController<TranscriptionEvent>();
  int receivedBytes = 0;
  bool stopRequested = false;
  bool closed = false;

  void emit(TranscriptionEvent event) => _events.add(event);
  void drop() => unawaited(_events.close());

  @override
  Stream<TranscriptionEvent> get events => _events.stream;

  @override
  void sendAudio(Uint8List audio) => receivedBytes += audio.length;

  @override
  void requestStop() {
    stopRequested = true;
    emit(const TranscriptionEnd('completed'));
  }

  @override
  void close() => closed = true;
}

class FakeCalendar implements CalendarService {
  bool confirm = true;
  final added = <AnalysisItem>[];

  @override
  Future<bool> add(AnalysisItem item) async {
    if (confirm) added.add(item);
    return confirm;
  }
}

class FakePhotos implements PhotoService {
  String? path = 'foto.jpg';
  String text = '';

  @override
  Future<Uint8List> prepare(String path) async => Uint8List(3);

  @override
  Future<String?> pick({required bool fromCamera}) async => path;

  @override
  Future<String> readText(String path) async => text;
}

/// Si comporta come NativeFeatures.swift: conferma i comandi con un avviso.
class FakeSpeech implements SpeechService {
  final _events = StreamController<SpeechEvent>.broadcast();
  final spoken = <(List<String>, double)>[];
  int stops = 0;
  String? language;

  void emit(SpeechStatus status, [int index = 0]) =>
      _events.add(SpeechEvent(status, index));

  @override
  late final Stream<SpeechEvent> events = _events.stream;

  @override
  Future<void> speak(
    List<String> texts, {
    required String? language,
    required double rate,
  }) async {
    this.language = language;
    spoken.add((texts, rate));
    emit(SpeechStatus.playing);
  }

  @override
  Future<void> pause() async => emit(SpeechStatus.paused);

  @override
  Future<void> resume() async => emit(SpeechStatus.playing);

  @override
  Future<void> stop() async => stops++;
}

/// Italiano e inglese scaricati, francese no.
class FakeTranslation implements TranslationService {
  @override
  Future<TranslationOptions> loadOptions(String text, {String? source}) async {
    final from = source ?? 'it';
    return TranslationOptions(
      source: from,
      languages: [
        for (final (code, name) in const [
          ('fr', 'francese'),
          ('en', 'inglese'),
          ('it', 'italiano'),
        ])
          TranslationLanguage(
            code: code,
            name: name,
            supported: code != from,
            installed: code != from && code != 'fr',
          ),
      ],
    );
  }

  @override
  Future<List<String>> translate(
    List<String> texts, {
    required String source,
    required String target,
  }) async {
    if (target == 'fr') throw PlatformException(code: 'notInstalled');
    return [for (final text in texts) '[$target] $text'];
  }
}

final analysisJson = {
  'title': 'Consegna del sito',
  'category': 'Lavoro',
  'summary': 'Si parla della consegna.',
  'keyPoints': ['Mancano le icone'],
  'tasks': [
    {
      'text': 'Finire le icone',
      'assignee': 'Anna',
      'date': '2027-01-06',
      'time': null,
    },
  ],
  'events': [
    {'text': 'Chiamata', 'date': '2027-01-05', 'time': '15:30'},
  ],
  'decisions': ['Fornitore italiano'],
};

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(
    NativeDatabase.memory(),
    // evita timer in sospeso alla fine dei test
    closeStreamsSynchronously: true,
  ),
);

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Finto backend: controlla il token come quello vero.
Future<http.Response> fakeBackend(http.Request request) async {
  if (request.url.path == '/health') return jsonResponse({'status': 'ok'});
  if (request.headers['Authorization'] != 'Bearer segreto') {
    return jsonResponse({'error': 'Unauthorized'}, 401);
  }
  if (request.url.path == '/api/analysis') return jsonResponse(analysisJson);
  return jsonResponse(usageJson);
}

final plantsJson = [
  {
    'scientificName': 'Quercus robur',
    'commonNames': ['Farnia', 'Quercia comune'],
    'family': 'Fagaceae',
    'score': 0.874,
  },
  {
    'scientificName': 'Quercus petraea',
    'commonNames': <String>[],
    'family': 'Fagaceae',
    'score': 0.05,
  },
];

final usageJson = [
  {
    'service': 'deepgram',
    'available': false,
    'limits': [
      {
        'unit': 'microDollars',
        'period': 'total',
        'used': 180000000,
        'quota': 200000000,
        'threshold': 180000000,
        'percentage': 90,
        'renewsAt': null,
      },
    ],
  },
  {'service': 'groq-text', 'available': false, 'limits': <Object>[]},
  {
    'service': 'plantnet',
    'available': true,
    'limits': [
      {
        'unit': 'requests',
        'period': 'day',
        'used': 50,
        'quota': 500,
        'threshold': 450,
        'percentage': 10.5,
        'renewsAt': '2026-12-27T00:00:00.000Z',
      },
    ],
  },
];

extension PumpApp on WidgetTester {
  Future<void> pumpApp({
    FakeSettingsRepository? settings,
    MockClientHandler backend = fakeBackend,
    FakeMicrophone? microphone,
    FakeClient? client,
    FakeCalendar? calendar,
    FakePhotos? photos,
    FakeSpeech? speech,
    AppDatabase? database,
    bool settle = true,
  }) async {
    // Dimensioni dell'iPhone 13 Pro: il test fallisce se qualcosa non ci sta.
    view.devicePixelRatio = 3;
    view.physicalSize = const Size(1170, 2532);
    addTearDown(view.reset);
    final db = database ?? memoryDatabase();
    // Senza aspettare: se un test fallisce la chiusura può non finire mai, e
    // bloccherebbe tutti i test successivi.
    addTearDown(() => unawaited(db.close()));
    await pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            settings ?? FakeSettingsRepository(),
          ),
          httpClientProvider.overrideWithValue(MockClient(backend)),
          microphoneServiceProvider.overrideWithValue(
            microphone ?? FakeMicrophone(),
          ),
          transcriptionClientProvider.overrideWithValue(client ?? FakeClient()),
          databaseProvider.overrideWithValue(db),
          calendarServiceProvider.overrideWithValue(calendar ?? FakeCalendar()),
          photoServiceProvider.overrideWithValue(photos ?? FakePhotos()),
          translationServiceProvider.overrideWithValue(FakeTranslation()),
          speechServiceProvider.overrideWithValue(speech ?? FakeSpeech()),
          analysisPauseProvider.overrideWithValue(Duration.zero),
        ],
        child: const AdAstraApp(),
      ),
    );
    if (settle) await pumpAndSettle();
  }
}
