class AppSettings {
  const AppSettings({required this.serverUrl, required this.token});

  static const defaultServerUrl = 'https://ad-astra-assistente-ai.onrender.com';

  final String serverUrl;
  final String token;

  /// Restituisce l'indirizzo pulito, oppure null se non è valido.
  ///
  /// Il token viaggia in ogni richiesta: fuori dal computer locale si accetta
  /// solo https, altrimenti sarebbe leggibile in rete.
  static String? normalizeServerUrl(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;

    final isLocal = uri.host == 'localhost' || uri.host == '127.0.0.1';
    if (uri.scheme != 'https' && !(uri.scheme == 'http' && isLocal)) {
      return null;
    }
    if (uri.path.replaceAll('/', '').isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    return uri.origin;
  }
}
