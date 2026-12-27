/// Tipi di errore che l'app sa spiegare all'utente.
enum ApiErrorKind {
  missingToken('Inserisci il token nelle Impostazioni.'),
  unauthorized('Token non valido. Controllalo nelle Impostazioni.'),
  offline('Server non raggiungibile. Controlla la connessione e l\'indirizzo.'),
  timeout('Il server non ha risposto in tempo. Riprova tra poco.'),
  limitReached('Limite gratuito raggiunto per questo servizio.'),
  usageUnavailable('Contatore dei consumi non disponibile. Riprova tra poco.'),
  serviceUnavailable('Il servizio AI non risponde. Riprova tra poco.'),
  unexpected('Risposta non prevista dal server.');

  // In Dart un enum può avere campi, come in Java.
  const ApiErrorKind(this.message);

  final String message;
}

class ApiException implements Exception {
  const ApiException(this.kind, {this.retryAfter});

  final ApiErrorKind kind;

  /// Secondi dopo i quali riprovare, se il server li ha indicati.
  final int? retryAfter;

  @override
  String toString() => 'ApiException(${kind.name})';
}
