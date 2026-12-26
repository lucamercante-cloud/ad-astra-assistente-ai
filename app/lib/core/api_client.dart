import 'dart:async';
import 'dart:convert';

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

  Future<bool> isHealthy({required Duration timeout}) async {
    try {
      final res = await _http.get(_uri('/health')).timeout(timeout);
      return res.statusCode == 200;
    } on Exception {
      return false;
    }
  }

  Future<dynamic> get(
    String path, {
    Duration timeout = const Duration(seconds: 90),
  }) async {
    if (_settings.token.isEmpty) {
      throw const ApiException(ApiErrorKind.missingToken);
    }

    final http.Response res;
    try {
      res = await _http
          .get(
            _uri('/api$path'),
            headers: {'Authorization': 'Bearer ${_settings.token}'},
          )
          .timeout(timeout);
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
        throw const ApiException(ApiErrorKind.limitReached);
      case 503:
        throw const ApiException(ApiErrorKind.usageUnavailable);
      default:
        throw const ApiException(ApiErrorKind.unexpected);
    }
  }

  Uri _uri(String path) => Uri.parse('${_settings.serverUrl}$path');
}
