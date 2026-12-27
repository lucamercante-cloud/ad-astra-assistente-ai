import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../insights/presentation/analysis_controller.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../tts/presentation/reader_controller.dart';
import '../../usage/data/usage_repository.dart';
import '../data/microphone_service.dart';
import '../data/transcript_repository.dart';
import '../data/transcription_client.dart';
import '../domain/transcript.dart';
import '../domain/transcription_service.dart';
import 'service_choice_controller.dart';

enum RecordingPhase { idle, connecting, recording, reconnecting, stopping }

class RecordingState {
  const RecordingState({
    this.phase = RecordingPhase.idle,
    this.service,
    this.transcriptId,
    this.elapsed = Duration.zero,
    this.partial = '',
    this.notice,
    this.savedId,
    this.suggestGroq = false,
  });

  final RecordingPhase phase;

  /// Servizio in uso; null finché il server non risponde.
  final TranscriptionService? service;
  final int? transcriptId;
  final Duration elapsed;

  /// Testo provvisorio, che il servizio può ancora correggere.
  final String partial;

  /// Messaggio da mostrare a registrazione finita.
  final String? notice;

  /// Trascrizione appena salvata.
  final int? savedId;

  /// Il credito Deepgram è finito: si può continuare con Groq.
  final bool suggestGroq;

  bool get isActive => phase != RecordingPhase.idle;

  // Gli oggetti di stato non si modificano: se ne crea una copia aggiornata.
  RecordingState copyWith({
    RecordingPhase? phase,
    TranscriptionService? service,
    int? transcriptId,
    Duration? elapsed,
    String? partial,
  }) => RecordingState(
    phase: phase ?? this.phase,
    service: service ?? this.service,
    transcriptId: transcriptId ?? this.transcriptId,
    elapsed: elapsed ?? this.elapsed,
    partial: partial ?? this.partial,
  );
}

final recordingProvider = NotifierProvider<RecordingController, RecordingState>(
  RecordingController.new,
);

/// Motivo per cui la registrazione non può continuare, già in italiano.
class _RecordingProblem implements Exception {
  const _RecordingProblem(
    this.message, {
    this.canRetry = false,
    this.isLimit = false,
  });

  final String message;
  final bool canRetry;
  final bool isLimit;
}

class RecordingController extends Notifier<RecordingState> {
  static const _maxReconnections = 10;
  static const _reconnectPause = Duration(seconds: 3);
  // Alla fine Groq elabora ancora l'ultima parte.
  static const _stopTimeout = Duration(seconds: 45);

  /// Cadute di fila, senza ricevere testo, dopo le quali si rinuncia.
  static const _maxFailures = 5;

  /// Audio accettato mentre manca la rete: circa 90 secondi.
  static const _maxOfflineBytes = 90 * MicrophoneService.bytesPerSecond;

  // Numera le registrazioni: ciò che resta in sospeso di una vecchia si ignora.
  int _session = 0;

  TranscriptionConnection? _connection;
  StreamSubscription<Uint8List>? _audio;
  Completer<void>? _ended;
  String _stopReason = 'completed';

  // Audio non ancora elaborato dal servizio: se la connessione cade si rimanda.
  final List<Uint8List> _buffer = [];
  int _bufferedBytes = 0;
  int _offlineBytes = 0;
  int _failures = 0;
  TranscriptionService _service = TranscriptionService.auto;
  int _recordedBytes = 0;

  // Dopo una riconnessione il servizio riparte da zero, sia con i secondi sia
  // con i numeri delle persone: si sommano questi valori.
  double _startOffset = 0;
  int _speakerOffset = 0;
  int _nextSpeaker = 0;

  // I salvataggi si eseguono in fila, per mantenere l'ordine delle frasi.
  Future<void> _saves = Future.value();

  @override
  RecordingState build() {
    ref.onDispose(() {
      _audio?.cancel();
      _connection?.close();
    });
    return const RecordingState();
  }

  /// Senza [service] si usa quello scelto nella schermata.
  Future<void> start({TranscriptionService? service}) async {
    if (state.isActive) return;
    state = const RecordingState(phase: RecordingPhase.connecting);
    _session++;
    _buffer.clear();
    _bufferedBytes = 0;
    _offlineBytes = 0;
    _failures = 0;
    _recordedBytes = 0;
    _startOffset = 0;
    _speakerOffset = 0;
    _nextSpeaker = 0;
    _saves = Future.value();

    try {
      // Il microfono sentirebbe la lettura ad alta voce.
      await ref.read(readerProvider.notifier).stop();
      final microphone = ref.read(microphoneServiceProvider);
      if (!await microphone.requestPermission()) {
        throw const _RecordingProblem(
          'Permesso negato. Attiva il microfono dalle Impostazioni '
          'dell\'iPhone, alla voce Ad Astra.',
        );
      }
      _service = service ?? await ref.read(serviceChoiceProvider.future);
      await _connect();

      final id = await ref
          .read(transcriptRepositoryProvider)
          .create(service: _service.name, startedAt: DateTime.now());
      state = state.copyWith(transcriptId: id);

      final audio = await microphone.start();
      state = state.copyWith(phase: RecordingPhase.recording);
      _audio = audio.listen(
        _onAudio,
        onError: (_) => _finish('Il microfono si è interrotto.'),
        // Il flusso finisce anche se è iOS a fermare il microfono.
        onDone: () {
          if (state.phase != RecordingPhase.stopping) stop();
        },
      );
      // La connessione potrebbe essere caduta mentre partiva il microfono.
      if (_connection == null) unawaited(_reconnect());
    } on _RecordingProblem catch (err) {
      await _finish(err.message, isLimit: err.isLimit);
    } catch (_) {
      await _finish('Microfono non disponibile su questo dispositivo.');
    }
  }

  Future<void> stop() async {
    if (state.phase != RecordingPhase.recording &&
        state.phase != RecordingPhase.reconnecting) {
      return;
    }
    state = state.copyWith(phase: RecordingPhase.stopping);
    await _stopMicrophone();

    final connection = _connection;
    if (connection != null) {
      // Si aspettano gli ultimi testi, ma non all'infinito.
      final ended = _ended = Completer<void>();
      _stopReason = 'lost';
      connection.requestStop();
      await ended.future.timeout(_stopTimeout, onTimeout: () {});
      if (_stopReason != 'completed') {
        await _finish(
          'L\'ultima parte potrebbe mancare: il servizio si è chiuso.',
        );
        return;
      }
    }
    await _finish(null);
  }

  /// Apre la connessione e aspetta che il servizio sia pronto.
  Future<void> _connect() async {
    final session = _session;
    bool isCurrent() => ref.mounted && session == _session && state.isActive;

    final TranscriptionConnection connection;
    try {
      final settings = await ref.read(settingsProvider.future);
      connection = await ref
          .read(transcriptionClientProvider)
          .connect(settings, _service);
    } on ApiException catch (err) {
      throw _RecordingProblem(
        err.kind.message,
        canRetry:
            err.kind == ApiErrorKind.offline ||
            err.kind == ApiErrorKind.timeout,
      );
    }

    if (!isCurrent()) {
      connection.close();
      throw const _RecordingProblem('Registrazione già terminata.');
    }

    final ready = Completer<void>();
    void failBeforeReady(String reason) {
      if (!ready.isCompleted) ready.completeError(_problemFor(reason));
    }

    connection.events.listen(
      (event) {
        if (!isCurrent()) {
          connection.close();
          failBeforeReady('replaced');
          return;
        }
        switch (event) {
          case TranscriptionReady(:final service):
            _connection = connection;
            // Il servizio non cambia a metà, nemmeno dopo una riconnessione.
            _service = service;
            state = state.copyWith(service: service);
            if (!ready.isCompleted) ready.complete();
          case PartialText(:final text):
            state = state.copyWith(partial: text);
          case FinalText(:final segments, :final end):
            _failures = 0;
            _save(segments);
            _forgetAudioBefore(_startOffset + end);
          case TranscriptionEnd(:final reason):
            failBeforeReady(reason);
            _onEnd(connection, reason);
        }
      },
      onError: (_) {},
      onDone: () {
        failBeforeReady('lost');
        if (isCurrent()) _onEnd(connection, 'lost');
      },
    );
    await ready.future;
  }

  void _onAudio(Uint8List chunk) {
    _recordedBytes += chunk.length;
    final elapsed = _durationOf(_recordedBytes);
    if (elapsed.inSeconds != state.elapsed.inSeconds) {
      state = state.copyWith(elapsed: elapsed);
    }

    _buffer.add(chunk);
    _bufferedBytes += chunk.length;
    final connection = _connection;
    if (connection != null) {
      connection.sendAudio(chunk);
      return;
    }
    _offlineBytes += chunk.length;
    if (_offlineBytes > _maxOfflineBytes) {
      _finish(
        'Connessione persa troppo a lungo. Il testo già ricevuto è salvo.',
      );
    }
  }

  void _forgetAudioBefore(double seconds) {
    // Ogni campione occupa 2 byte: si taglia solo tra un campione e l'altro.
    final position = (seconds * MicrophoneService.sampleRate).round() * 2;
    var extra = position - (_recordedBytes - _bufferedBytes);
    while (extra > 0 && _buffer.isNotEmpty) {
      final first = _buffer.removeAt(0);
      if (first.length > extra) {
        _buffer.insert(0, Uint8List.sublistView(first, extra));
        _bufferedBytes -= extra;
        return;
      }
      extra -= first.length;
      _bufferedBytes -= first.length;
    }
  }

  void _save(List<TranscriptSegment> segments) {
    final id = state.transcriptId;
    if (id == null || segments.isEmpty) return;

    final shifted = [
      for (final segment in segments)
        TranscriptSegment(
          speaker: segment.speaker == null
              ? null
              : segment.speaker! + _speakerOffset,
          text: segment.text,
          start: segment.start + _startOffset,
        ),
    ];
    for (final segment in shifted) {
      _nextSpeaker = max(_nextSpeaker, (segment.speaker ?? -1) + 1);
    }
    state = state.copyWith(partial: '');

    final repository = ref.read(transcriptRepositoryProvider);
    final duration = state.elapsed;
    _saves = _saves.then(
      (_) => repository.addSegments(id, shifted, duration: duration),
    );
  }

  void _onEnd(TranscriptionConnection connection, String reason) {
    // Riguarda una connessione già sostituita: si ignora.
    if (_connection != connection) return;
    _connection = null;
    connection.close();

    if (state.phase == RecordingPhase.stopping) {
      _stopReason = reason;
      final ended = _ended;
      if (ended != null && !ended.isCompleted) ended.complete();
      return;
    }
    if (state.phase != RecordingPhase.recording) return;

    final problem = _problemFor(reason);
    if (problem.canRetry && ++_failures <= _maxFailures) {
      unawaited(_reconnect());
    } else {
      _finish(problem.message, isLimit: problem.isLimit);
    }
  }

  Future<void> _reconnect() async {
    final session = _session;
    bool isReconnecting() =>
        ref.mounted &&
        session == _session &&
        state.phase == RecordingPhase.reconnecting;

    state = state.copyWith(phase: RecordingPhase.reconnecting, partial: '');

    for (var attempt = 1; attempt <= _maxReconnections; attempt++) {
      try {
        await _connect();
      } on _RecordingProblem catch (err) {
        if (!isReconnecting()) return;
        if (!err.canRetry || attempt == _maxReconnections) {
          await _finish(err.message, isLimit: err.isLimit);
          return;
        }
        await Future<void>.delayed(_reconnectPause);
        if (!isReconnecting()) return;
        continue;
      }

      // Se nel frattempo l'utente ha premuto "Ferma", ci pensa _finish.
      if (!isReconnecting()) return;
      final connection = _connection;
      if (connection == null) continue;

      _startOffset =
          (_recordedBytes - _bufferedBytes) / MicrophoneService.bytesPerSecond;
      _speakerOffset = _nextSpeaker;
      _buffer.forEach(connection.sendAudio);
      _offlineBytes = 0;
      state = state.copyWith(phase: RecordingPhase.recording);
      return;
    }
    if (isReconnecting()) await _finish('Connessione con il server persa.');
  }

  /// Chiude tutto e torna alla schermata iniziale; il testo ricevuto resta.
  Future<void> _finish(String? notice, {bool isLimit = false}) async {
    if (!state.isActive) return;
    final id = state.transcriptId;
    final elapsed = _durationOf(_recordedBytes);
    if (state.phase != RecordingPhase.stopping) {
      state = state.copyWith(phase: RecordingPhase.stopping);
    }
    await _stopMicrophone();
    final connection = _connection;
    _connection = null;
    connection?.close();
    _buffer.clear();
    _bufferedBytes = 0;

    int? savedId;
    var message = notice;
    if (id != null) {
      final repository = ref.read(transcriptRepositoryProvider);
      try {
        await _saves;
        if (await repository.hasText(id)) {
          await repository.setDuration(id, elapsed);
          savedId = id;
        } else {
          await repository.delete(id);
          message ??= 'Nessuna voce riconosciuta: non ho salvato nulla.';
        }
      } catch (_) {
        message = 'Salvataggio non riuscito: lo spazio potrebbe essere finito.';
      }
    }
    // Una riconnessione potrebbe essere riuscita durante il salvataggio.
    _connection?.close();
    _connection = null;
    state = RecordingState(
      notice: message,
      savedId: savedId,
      suggestGroq: isLimit && _service != TranscriptionService.groq,
    );
    ref.invalidate(usageProvider);
    if (savedId != null) {
      unawaited(
        ref.read(analysisProvider.notifier).startAutomatically(savedId),
      );
    }
  }

  Future<void> _stopMicrophone() async {
    final audio = _audio;
    if (audio == null) return;
    _audio = null;
    try {
      // L'ascolto si chiude dopo lo stop, per non perdere l'ultimo pezzo.
      await ref.read(microphoneServiceProvider).stop();
    } catch (_) {
      // il microfono era già fermo
    }
    await audio.cancel();
  }

  static Duration _durationOf(int bytes) =>
      Duration(milliseconds: bytes * 1000 ~/ MicrophoneService.bytesPerSecond);

  static _RecordingProblem _problemFor(String reason) => switch (reason) {
    'limit' => const _RecordingProblem(
      'Limite gratuito raggiunto: registrazione fermata. '
      'Controlla la scheda Consumi.',
      isLimit: true,
    ),
    'idle' => const _RecordingProblem(
      'Registrazione chiusa: nessun audio per 5 minuti.',
    ),
    'replaced' => const _RecordingProblem(
      'Registrazione chiusa: ne è partita un\'altra.',
    ),
    'lost' => const _RecordingProblem(
      'Connessione con il server persa.',
      canRetry: true,
    ),
    _ => const _RecordingProblem(
      'Servizio di trascrizione non disponibile.',
      canRetry: true,
    ),
  };
}
