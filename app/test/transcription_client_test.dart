import 'dart:io';
import 'dart:typed_data';

import 'package:ad_astra/core/api_exception.dart';
import 'package:ad_astra/features/settings/domain/app_settings.dart';
import 'package:ad_astra/features/transcription/data/transcription_client.dart';
import 'package:ad_astra/features/transcription/domain/transcription_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Prova il WebSocket vero contro un piccolo server locale.
void main() {
  late HttpServer server;

  setUp(() async {
    server = await HttpServer.bind('127.0.0.1', 0);
    server.listen((request) async {
      if (request.headers.value('authorization') != 'Bearer segreto') {
        request.response.statusCode = 401;
        await request.response.close();
        return;
      }
      final socket = await WebSocketTransformer.upgrade(request);
      socket.add(
        '{"type":"ready","service":"${request.uri.queryParameters['service']}"}',
      );
      socket.listen((data) {
        if (data is List<int>) {
          socket.add(
            '{"type":"final","segments":[{"speaker":null,'
            '"text":"perché ${data.length}","start":1}],"end":2.5}',
          );
        } else {
          socket.add('{"type":"end","reason":"completed"}');
          socket.close();
        }
      });
    });
  });
  tearDown(() => server.close(force: true));

  AppSettings settings(String token) =>
      AppSettings(serverUrl: 'http://127.0.0.1:${server.port}', token: token);

  test('invia audio e legge i messaggi', () async {
    final connection = await TranscriptionClient().connect(
      settings('segreto'),
      TranscriptionService.groq,
    );
    connection.sendAudio(Uint8List(320));
    connection.requestStop();
    final events = await connection.events.toList();

    expect(
      (events[0] as TranscriptionReady).service,
      TranscriptionService.groq,
    );
    expect((events[1] as FinalText).end, 2.5);
    final segment = (events[1] as FinalText).segments.single;
    expect((segment.speaker, segment.text), (null, 'perché 320'));
    expect((events[2] as TranscriptionEnd).reason, 'completed');
  });

  test('distingue token errato e server spento', () async {
    Matcher fails(ApiErrorKind kind) =>
        throwsA(isA<ApiException>().having((err) => err.kind, 'kind', kind));
    final client = TranscriptionClient();
    await expectLater(
      client.connect(settings('x'), TranscriptionService.auto),
      fails(ApiErrorKind.unauthorized),
    );
    final last = settings('segreto');
    await server.close(force: true);
    await expectLater(
      client.connect(last, TranscriptionService.auto),
      fails(ApiErrorKind.offline),
    );
  });
}
