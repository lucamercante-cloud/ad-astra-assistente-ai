import 'dart:convert';

import 'package:ad_astra/core/api_client.dart';
import 'package:ad_astra/features/settings/data/settings_repository.dart';
import 'package:ad_astra/features/settings/domain/app_settings.dart';
import 'package:ad_astra/features/transcription/data/microphone_service.dart';
import 'package:ad_astra/main.dart';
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

  @override
  Future<AppSettings> load() async => saved;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

class FakeMicrophone implements MicrophoneService {
  FakeMicrophone(this.answer);

  final Future<bool> Function() answer;

  @override
  Future<bool> requestPermission() => answer();
}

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
  return jsonResponse(usageJson);
}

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
    Future<bool> Function()? microphone,
    bool settle = true,
  }) async {
    await pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            settings ?? FakeSettingsRepository(),
          ),
          httpClientProvider.overrideWithValue(MockClient(backend)),
          microphoneServiceProvider.overrideWithValue(
            FakeMicrophone(microphone ?? () async => true),
          ),
        ],
        child: const AdAstraApp(),
      ),
    );
    if (settle) await pumpAndSettle();
  }
}
