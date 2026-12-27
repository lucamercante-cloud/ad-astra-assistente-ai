import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../features/settings/domain/app_settings.dart';
import '../features/settings/presentation/settings_controller.dart';
import 'api_exception.dart';

/// Un provider di Riverpod è simile al tuo `export default new XxxService()`:
/// un'istanza condivisa, che però nei test si può sostituire.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Si ricrea da solo quando cambiano le impostazioni.
final apiClientProvider = FutureProvider<ApiClient>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  return ApiClient(ref.watch(httpClientProvider), settings);
});

/// Unico punto dell'app che parla con il backend.
class ApiClient {
  ApiClient(this._http, this._settings);

  final http.Client _http;
  final AppSettings _settings;

  /// Generoso perché il server potrebbe doversi svegliare.
  static const _timeout = Duration(seconds: 90);

  Future<bool> isHealthy({required Duration timeout}) async {
    try {
      final res = await _http.get(_uri('/health')).timeout(timeout);
      return res.statusCode == 200;
    } on Exception {
      return false;
    }
  }

  Future<dynamic> get(String path) =>
      _send((headers) => _http.get(_uri('/api$path'), headers: headers));

  Future<dynamic> post(String path, Object body) => _send(
    (headers) => _http.post(
      _uri('/api$path'),
      headers: {...headers, 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ),
  );

  Future<dynamic> postPhoto(String path, Uint8List photo) => _send(
    (headers) => _http.post(
      _uri('/api$path'),
      headers: {...headers, 'Content-Type': 'image/jpeg'},
      body: photo,
    ),
  );

  Future<dynamic> _send(
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    if (_settings.token.isEmpty) {
      throw const ApiException(ApiErrorKind.missingToken);
    }

    final http.Response res;
    try {
      res = await request({'Authorization': 'Bearer ${_settings.token}'})
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.timeout);
    } on Exception {
      throw const ApiException(ApiErrorKind.offline);
    }

    switch (res.statusCode) {
      case 200:
        try {
          return jsonDecode(utf8.decode(res.bodyBytes));
        } on FormatException {
          throw const ApiException(ApiErrorKind.unexpected);
        }
      case 401:
        throw const ApiException(ApiErrorKind.unauthorized);
      case 429:
        throw ApiException(
          ApiErrorKind.limitReached,
          retryAfter: int.tryParse(res.headers['retry-after'] ?? ''),
        );
      case 502:
        throw const ApiException(ApiErrorKind.serviceUnavailable);
      case 503:
        throw const ApiException(ApiErrorKind.usageUnavailable);
      default:
        throw const ApiException(ApiErrorKind.unexpected);
    }
  }

  Uri _uri(String path) => Uri.parse('${_settings.serverUrl}$path');
}
