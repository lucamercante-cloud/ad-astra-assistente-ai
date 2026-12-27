import 'package:ad_astra/core/database.dart';
import 'package:ad_astra/features/settings/data/settings_repository.dart';
import 'package:ad_astra/features/transcription/data/microphone_service.dart';
import 'package:ad_astra/features/transcription/data/transcript_repository.dart';
import 'package:ad_astra/features/transcription/data/transcription_client.dart';
import 'package:ad_astra/features/transcription/domain/transcript.dart';
import 'package:ad_astra/features/transcription/presentation/recording_controller.dart';
import 'package:ad_astra/features/transcription/domain/transcription_service.dart';
import 'package:ad_astra/features/tts/data/speech_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late FakeMicrophone microphone;
  late FakeClient client;
  late ProviderContainer container;

  setUp(() {
    microphone = FakeMicrophone();
    client = FakeClient();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        speechServiceProvider.overrideWithValue(FakeSpeech()),
        microphoneServiceProvider.overrideWithValue(microphone),
        transcriptionClientProvider.overrideWithValue(client),
        databaseProvider.overrideWithValue(memoryDatabase()),
      ],
    );
    container.listen(recordingProvider, (_, _) {});
  });

  RecordingState state() => container.read(recordingProvider);
  RecordingController controller() =>
      container.read(recordingProvider.notifier);
  Future<void> settle([int ms = 150]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  FinalText said(int speaker, String text, double start, {double end = 0}) =>
      FinalText([
        TranscriptSegment(speaker: speaker, text: text, start: start),
      ], end: end);

  test('dopo una caduta si ricollega senza perdere audio', () async {
    await controller().start();
    microphone.speak(10);
    await settle();
    // elaborati 7 secondi su 10: gli altri 3 vanno rimandati
    client.last.emit(said(0, 'Prima.', 1, end: 7));
    await settle();

    // la rete cade: l'audio si conserva
    client.online = false;
    client.last.drop();
    await settle();
    expect(state().phase, RecordingPhase.reconnecting);
    microphone.speak(5);
    await settle();
    client.online = true;
    await settle(3200);

    expect(state().phase, RecordingPhase.recording);
    expect(client.connections, hasLength(2));
    expect(client.last.receivedBytes, 8 * MicrophoneService.bytesPerSecond);

    client.last.emit(said(0, 'Dopo.', 2));
    await settle();
    await controller().stop();

    final id = state().savedId!;
    final transcript = await container
        .read(transcriptRepositoryProvider)
        .watch(id)
        .first;
    expect(transcript!.summary.duration, const Duration(seconds: 15));
    // la scelta automatica resta sul servizio usato all'inizio
    expect(client.requested, [
      TranscriptionService.auto,
      TranscriptionService.deepgram,
      TranscriptionService.deepgram,
    ]);
    // tempi continui; la persona è nuova, perché il servizio riparte da zero
    expect(
      [for (final s in transcript.segments) (s.speaker, s.text, s.start)],
      [(0, 'Prima.', 1.0), (1, 'Dopo.', 9.0)],
    );
  });

  test('se la rete non torna entro 90 secondi di audio, salva', () async {
    await controller().start();
    client.last.emit(said(0, 'Prima.', 1));
    await settle();
    client.online = false;
    client.last.drop();
    await settle();
    microphone.speak(91);
    await settle();

    expect(state().phase, RecordingPhase.idle);
    expect(state().notice, contains('Connessione persa'));
    expect(state().savedId, isNotNull);
    expect(microphone.isOn, isFalse);
  });

  test('se il servizio continua a cadere, rinuncia', () async {
    await controller().start();
    for (var i = 0; i < 6; i++) {
      client.last.emit(const TranscriptionEnd('unavailable'));
      await settle();
    }
    expect(state().phase, RecordingPhase.idle);
    expect(state().notice, contains('non disponibile'));
    expect(client.connections, hasLength(6));
  });

  test('fermare durante la riconnessione salva il testo', () async {
    await controller().start();
    client.last.emit(said(0, 'Prima.', 1));
    await settle();
    client.online = false;
    client.last.drop();
    await settle();
    await controller().stop();
    expect(state().savedId, isNotNull);

    client.online = true;
    await settle(3200);
    expect(state().phase, RecordingPhase.idle);
    expect(client.connections, hasLength(1));
  });
}
