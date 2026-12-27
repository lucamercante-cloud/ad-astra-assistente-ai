import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/native_channel.dart';
import '../domain/speech.dart';

final speechServiceProvider = Provider((ref) => SpeechService());

class SpeechService {
  /// Gli avvisi arrivano da Swift: qui la chiamata va nel verso opposto.
  late final Stream<SpeechEvent> events = _listen();

  Stream<SpeechEvent> _listen() {
    final controller = StreamController<SpeechEvent>.broadcast();
    nativeChannel.setMethodCallHandler((call) async {
      if (call.method != 'speech') return;
      final arguments = call.arguments as Map<Object?, Object?>;
      final status = SpeechStatus.values.asNameMap()[arguments['state']];
      if (status != null) {
        controller.add(SpeechEvent(status, arguments['index']! as int));
      }
    });
    return controller.stream;
  }

  Future<void> speak(
    List<String> texts, {
    required String? language,
    required double rate,
  }) => nativeChannel.invokeMethod('speak', {
    'texts': texts,
    'language': language,
    'rate': rate,
  });

  Future<void> pause() => nativeChannel.invokeMethod('pauseSpeech');
  Future<void> resume() => nativeChannel.invokeMethod('resumeSpeech');
  Future<void> stop() => nativeChannel.invokeMethod('stopSpeech');
}
