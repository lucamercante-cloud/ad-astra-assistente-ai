import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

final microphoneServiceProvider = Provider((ref) {
  final service = MicrophoneService();
  ref.onDispose(service.dispose);
  return service;
});

/// Unico punto dell'app che usa il microfono, come un provider del backend.
class MicrophoneService {
  /// Formato atteso dal backend: PCM 16 bit, mono, 16 kHz.
  static const sampleRate = 16000;
  static const bytesPerSecond = sampleRate * 2;

  // `late`: il registratore si crea solo al primo utilizzo.
  late final _recorder = AudioRecorder();

  /// Chiede il permesso la prima volta, poi restituisce la scelta già fatta.
  Future<bool> requestPermission() => _recorder.hasPermission();

  Future<Stream<Uint8List>> start() => _recorder.startStream(
    const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      // Dopo una telefonata la registrazione riprende da sola.
      audioInterruption: AudioInterruptionMode.pauseResume,
      iosConfig: IosRecordConfig(
        // Niente Bluetooth: il microfono dell'iPhone sente meglio la stanza.
        categoryOptions: [IosAudioCategoryOption.defaultToSpeaker],
        // Gli squilli e le vibrazioni non interrompono la registrazione.
        allowHapticsAndSystemSoundsDuringRecording: true,
      ),
    ),
  );

  Future<void> stop() async {
    await _recorder.stop();
  }

  Future<void> dispose() => _recorder.dispose();
}
