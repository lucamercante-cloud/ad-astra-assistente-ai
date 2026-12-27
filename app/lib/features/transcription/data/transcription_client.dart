import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_exception.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/transcript.dart';
import '../domain/transcription_service.dart';

final transcriptionClientProvider = Provider((ref) => TranscriptionClient());

/// Messaggi del backend. `sealed` permette al compilatore di controllare che
/// ogni `switch` li gestisca tutti, come una union type di TypeScript.
sealed class TranscriptionEvent {
  const TranscriptionEvent();

  static TranscriptionEvent? parse(Object? data) {
    if (data is! String) return null;
    final json = jsonDecode(data) as Map<String, dynamic>;
    return switch (json['type']) {
      'ready' => TranscriptionReady(
        TranscriptionService.parse(json['service'] as String?),
      ),
      'partial' => PartialText(json['text'] as String),
      'final' => FinalText([
        for (final item in json['segments'] as List)
          TranscriptSegment(
            speaker: item['speaker'] as int?,
            text: item['text'] as String,
            start: (item['start'] as num).toDouble(),
          ),
      ], end: (json['end'] as num).toDouble()),
      'end' => TranscriptionEnd(json['reason'] as String),
      _ => null,
    };
  }
}

class TranscriptionReady extends TranscriptionEvent {
  const TranscriptionReady(this.service);

  /// Servizio realmente in uso, anche quando la scelta è automatica.
  final TranscriptionService service;
}

class PartialText extends TranscriptionEvent {
  const PartialText(this.text);
  final String text;
}

class FinalText extends TranscriptionEvent {
  const FinalText(this.segments, {required this.end});
  final List<TranscriptSegment> segments;

  /// Secondi di audio già elaborati in questa connessione.
  final double end;
}

class TranscriptionEnd extends TranscriptionEvent {
  const TranscriptionEnd(this.reason);
  final String reason;
}

abstract interface class TranscriptionConnection {
  /// Finisce senza un [TranscriptionEnd] se la connessione cade.
  Stream<TranscriptionEvent> get events;

  void sendAudio(Uint8List audio);
  void requestStop();
  void close();
}

class TranscriptionClient {
  /// Generoso perché il server potrebbe doversi svegliare.
  static const _connectTimeout = Duration(seconds: 90);

  Future<TranscriptionConnection> connect(
    AppSettings settings,
    TranscriptionService service,
  ) async {
    if (settings.token.isEmpty) {
      throw const ApiException(ApiErrorKind.missingToken);
    }

    // https diventa wss, http (solo in locale) diventa ws.
    final base = settings.serverUrl.replaceFirst('http', 'ws');
    final pending = WebSocket.connect(
      '$base/api/transcription/stream?service=${service.name}',
      headers: {'Authorization': 'Bearer ${settings.token}'},
      compression: CompressionOptions.compressionOff,
    );
    try {
      final socket = await pending.timeout(_connectTimeout);
      // Se il telefono perde la rete, il ping senza risposta lo rivela.
      socket.pingInterval = const Duration(seconds: 10);
      return _SocketConnection(socket);
    } on TimeoutException {
      // Se si collega in ritardo va chiusa, o consumerebbe credito.
      unawaited(pending.then((socket) => socket.close(), onError: (_) {}));
      throw const ApiException(ApiErrorKind.timeout);
    } on WebSocketException catch (err) {
      throw ApiException(
        err.httpStatusCode == 401
            ? ApiErrorKind.unauthorized
            : ApiErrorKind.offline,
      );
    } on Exception {
      throw const ApiException(ApiErrorKind.offline);
    }
  }
}

class _SocketConnection implements TranscriptionConnection {
  _SocketConnection(this._socket);

  final WebSocket _socket;

  @override
  late final Stream<TranscriptionEvent> events = _socket
      .map(TranscriptionEvent.parse)
      .where((event) => event != null)
      .cast<TranscriptionEvent>();

  @override
  void sendAudio(Uint8List audio) => _socket.add(audio);

  @override
  void requestStop() => _socket.add('{"type":"stop"}');

  @override
  void close() => unawaited(_socket.close());
}
