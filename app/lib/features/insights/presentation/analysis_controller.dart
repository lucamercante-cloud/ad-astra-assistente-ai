import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/api_exception.dart';
import '../../transcription/data/transcript_repository.dart';
import '../../usage/data/usage_repository.dart';
import '../data/analysis_repository.dart';
import '../domain/analysis.dart';
import '../domain/transcript_splitter.dart';

/// Pausa tra due parti lunghe: Groq accetta 8.000 token al minuto.
final analysisPauseProvider = Provider((ref) => const Duration(seconds: 61));

class AnalysisState {
  const AnalysisState({
    this.runningId,
    this.done = 0,
    this.total = 1,
    this.queue = const [],
    this.errors = const {},
  });

  final int? runningId;

  /// Passi completati e totali della trascrizione in corso.
  final int done;
  final int total;
  final List<int> queue;

  /// Ultimo errore di ogni trascrizione, già in italiano.
  final Map<int, String> errors;
}

final analysisProvider = NotifierProvider<AnalysisController, AnalysisState>(
  AnalysisController.new,
);

/// Analizza una trascrizione alla volta, anche se si cambia schermata.
class AnalysisController extends Notifier<AnalysisState> {
  /// Sotto questa lunghezza l'analisi automatica non ha senso.
  static const _minAutomaticLength = 80;
  static const _maxAttempts = 5;
  static const _maxWaitSeconds = 120;

  DateTime _nextRequest = DateTime(0);

  @override
  AnalysisState build() => const AnalysisState();

  /// Dopo una registrazione: ignora i testi troppo brevi.
  Future<void> startAutomatically(int id) async {
    final transcript = await ref
        .read(transcriptRepositoryProvider)
        .watch(id)
        .first;
    if (transcript == null) return;
    final length = splitTranscript(transcript).join().length;
    if (length >= _minAutomaticLength) await start(id);
  }

  /// Riprende le analisi interrotte dalla chiusura dell'app.
  Future<void> resumeUnfinished() async {
    try {
      final ids = await ref.read(analysisRepositoryProvider).findUnfinished();
      for (final id in ids) {
        unawaited(start(id));
      }
    } catch (_) {
      // in Chrome il database non c'è
    }
  }

  Future<void> restart(int id) async {
    if (_isActive(id)) return;
    await ref.read(analysisRepositoryProvider).clearParts(id);
    await start(id);
  }

  Future<void> start(int id) async {
    if (!ref.mounted || _isActive(id)) return;
    _update(queue: [...state.queue, id], errors: {...state.errors}..remove(id));
    if (state.runningId != null) return;

    while (ref.mounted && state.queue.isNotEmpty) {
      final next = state.queue.first;
      state = AnalysisState(
        runningId: next,
        queue: state.queue.skip(1).toList(),
        errors: state.errors,
      );
      String? error;
      try {
        await _analyze(next);
      } on ApiException catch (err) {
        error = _messageFor(err);
      } catch (_) {
        error = 'Analisi non riuscita. Riprova.';
      }
      if (!ref.mounted) return;
      state = AnalysisState(
        queue: state.queue,
        errors: {...state.errors, next: ?error},
      );
      ref.invalidate(usageProvider);
    }
  }

  bool _isActive(int id) => state.runningId == id || state.queue.contains(id);

  Future<void> _analyze(int id) async {
    final repository = ref.read(analysisRepositoryProvider);
    final transcript = await ref
        .read(transcriptRepositoryProvider)
        .watch(id)
        .first;
    // Eliminata mentre era in attesa.
    if (transcript == null) return;

    final texts = splitTranscript(transcript);
    if (texts.isEmpty) return;
    await repository.markRequested(id);
    final saved = await repository.loadParts(id);
    final total = texts.length == 1 ? 1 : texts.length + 1;
    final recordedOn = transcript.summary.startedAt.toIso8601String().substring(
      0,
      10,
    );

    final parts = <Analysis>[];
    for (final (index, text) in texts.indexed) {
      _update(done: index, total: total);
      var json = saved[index];
      if (json == null) {
        json = await _request('/analysis', {
          'text': text,
          'recordedOn': recordedOn,
        }, isLong: text.length > maxPartLength ~/ 3);
        await repository.savePart(id, index, json);
      }
      parts.add(Analysis.fromJson(json));
    }

    var result = parts.first;
    if (parts.length > 1) {
      _update(done: parts.length, total: total);
      final json = await _request('/analysis/merge', {
        'summaries': [for (final part in parts) part.digest],
      });
      result = Analysis.join(Analysis.fromJson(json), parts);
    }
    await repository.saveResult(id, result);
  }

  Future<Map<String, dynamic>> _request(
    String path,
    Map<String, dynamic> body, {
    bool isLong = false,
  }) async {
    for (var attempt = 1; ; attempt++) {
      final wait = _nextRequest.difference(DateTime.now());
      if (wait > Duration.zero) await Future<void>.delayed(wait);
      try {
        final client = await ref.read(apiClientProvider.future);
        final json = await client.post(path, body) as Map<String, dynamic>;
        if (isLong) _pause(ref.read(analysisPauseProvider));
        return json;
      } on ApiException catch (err) {
        final seconds = switch (err.kind) {
          ApiErrorKind.limitReached => err.retryAfter,
          ApiErrorKind.offline || ApiErrorKind.timeout => 5,
          _ => null,
        };
        if (seconds == null ||
            seconds > _maxWaitSeconds ||
            attempt == _maxAttempts) {
          rethrow;
        }
        _pause(Duration(seconds: seconds));
      }
    }
  }

  void _pause(Duration duration) => _nextRequest = DateTime.now().add(duration);

  void _update({
    int? done,
    int? total,
    List<int>? queue,
    Map<int, String>? errors,
  }) {
    if (!ref.mounted) return;
    state = AnalysisState(
      runningId: state.runningId,
      done: done ?? state.done,
      total: total ?? state.total,
      queue: queue ?? state.queue,
      errors: errors ?? state.errors,
    );
  }

  static String _messageFor(ApiException err) {
    final seconds = err.retryAfter;
    if (err.kind != ApiErrorKind.limitReached || seconds == null) {
      return err.kind.message;
    }
    final hours = (seconds / 3600).ceil();
    return 'Limite gratuito di Groq raggiunto. Riprova tra '
        '${hours == 1 ? 'un\'ora' : '$hours ore'}: le parti già analizzate '
        'restano salvate.';
  }
}
