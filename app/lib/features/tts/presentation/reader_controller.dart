import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../data/speech_service.dart';
import '../domain/speech.dart';

class ReaderState {
  const ReaderState({
    this.active = false,
    this.paused = false,
    this.speed = SpeechSpeed.normal,
    this.failed = false,
  });

  final bool active;
  final bool paused;
  final SpeechSpeed speed;
  final bool failed;

  ReaderState copyWith({bool? active, bool? paused, SpeechSpeed? speed}) =>
      ReaderState(
        active: active ?? this.active,
        paused: paused ?? this.paused,
        speed: speed ?? this.speed,
      );
}

final readerProvider = NotifierProvider<ReaderController, ReaderState>(
  ReaderController.new,
);

/// Legge un testo alla volta, anche mentre si cambia schermata.
class ReaderController extends Notifier<ReaderState> {
  List<String> _texts = const [];

  /// Senza, iOS la riconosce dal testo.
  String? _language;

  /// Primo testo dell'ultimo invio e testo in lettura.
  int _start = 0;
  int _current = 0;

  SpeechService get _service => ref.read(speechServiceProvider);

  @override
  ReaderState build() {
    final events = ref.watch(speechServiceProvider).events.listen(_onEvent);
    ref.onDispose(events.cancel);
    return const ReaderState();
  }

  Future<void> read(String text, {String? language}) async {
    _texts = splitForSpeech(text);
    if (_texts.isEmpty) return;
    _language = language;
    _current = 0;
    SpeechSpeed? speed;
    try {
      speed = SpeechSpeed.parse(
        await ref.read(settingsRepositoryProvider).loadSpeechSpeed(),
      );
    } catch (_) {
      // si usa la velocità in corso
    }
    state = state.copyWith(speed: speed);
    await _speak();
  }

  Future<void> togglePause() =>
      _run(() => state.paused ? _service.resume() : _service.pause());

  Future<void> setSpeed(SpeechSpeed speed) async {
    state = state.copyWith(speed: speed);
    if (state.active) await _speak();
    await ref.read(settingsRepositoryProvider).saveSpeechSpeed(speed.name);
  }

  Future<void> stop() async {
    if (!state.active) return;
    state = state.copyWith(active: false, paused: false);
    await _run(_service.stop);
  }

  Future<void> _speak() async {
    _start = _current;
    state = state.copyWith(active: true, paused: false);
    await _run(
      () => _service.speak(
        _texts.sublist(_start),
        language: _language,
        rate: state.speed.rate,
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // In Chrome la lettura non c'è.
      state = ReaderState(speed: state.speed, failed: true);
    }
  }

  void _onEvent(SpeechEvent event) {
    if (!state.active) return;
    switch (event.status) {
      case SpeechStatus.playing:
        _current = _start + event.index;
        state = state.copyWith(paused: false);
      case SpeechStatus.paused:
        state = state.copyWith(paused: true);
      case SpeechStatus.finished:
        state = state.copyWith(active: false, paused: false);
    }
  }
}
