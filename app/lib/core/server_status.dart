import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

enum ServerStatus { starting, ready, unreachable }

final serverStatusProvider =
    NotifierProvider<ServerStatusNotifier, ServerStatus>(
      ServerStatusNotifier.new,
    );

/// Il piano gratuito di Render sospende il server dopo 15 minuti senza
/// traffico: qui lo si sveglia e si aspetta che risponda.
///
/// Un Notifier contiene uno stato e i metodi che lo cambiano; assegnare
/// `state` avvisa tutti i widget che lo stanno osservando.
class ServerStatusNotifier extends Notifier<ServerStatus> {
  static const maxAttempts = 10;
  static const attemptTimeout = Duration(seconds: 15);
  static const pause = Duration(seconds: 3);

  // Numera i controlli: se ne parte uno nuovo, quello vecchio si ferma.
  int _run = 0;

  @override
  ServerStatus build() {
    // Se cambia l'indirizzo del server, si ricomincia da capo.
    ref.watch(apiClientProvider);
    Future.microtask(_wakeUp);
    return ServerStatus.starting;
  }

  /// Da chiamare quando l'app torna in primo piano o l'utente preme "Riprova".
  void check() => _wakeUp();

  Future<void> _wakeUp() async {
    if (!ref.mounted) return;
    final run = ++_run;
    bool isCurrent() => ref.mounted && run == _run;

    if (state == ServerStatus.unreachable) state = ServerStatus.starting;

    try {
      final client = await ref.read(apiClientProvider.future);
      for (var attempt = 1; attempt <= maxAttempts; attempt++) {
        final healthy = await client.isHealthy(timeout: attemptTimeout);
        if (!isCurrent()) return;
        if (healthy) {
          state = ServerStatus.ready;
          return;
        }
        state = ServerStatus.starting;
        if (attempt < maxAttempts) await Future<void>.delayed(pause);
        if (!isCurrent()) return;
      }
    } catch (_) {
      // impostazioni illeggibili: l'errore è già mostrato in quella schermata
    }
    if (isCurrent()) state = ServerStatus.unreachable;
  }
}
