import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/app_settings.dart';

final settingsRepositoryProvider = Provider((ref) => SettingsRepository());

/// Salva le impostazioni nel portachiavi dell'iPhone, che è cifrato.
class SettingsRepository {
  static const _serverUrlKey = 'server_url';
  static const _tokenKey = 'app_token';
  static const _serviceKey = 'transcription_service';
  static const _speechSpeedKey = 'speech_speed';
  static const _translationTargetKey = 'translation_target';

  static const _storage = FlutterSecureStorage(
    // Il token resta su questo iPhone: non finisce nei backup su altri telefoni.
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  Future<AppSettings> load() async {
    return AppSettings(
      serverUrl:
          await _storage.read(key: _serverUrlKey) ??
          AppSettings.defaultServerUrl,
      token: await _storage.read(key: _tokenKey) ?? '',
    );
  }

  Future<String?> loadService() => _storage.read(key: _serviceKey);

  Future<void> saveService(String service) =>
      _storage.write(key: _serviceKey, value: service);

  Future<String?> loadSpeechSpeed() => _storage.read(key: _speechSpeedKey);

  Future<void> saveSpeechSpeed(String speed) =>
      _storage.write(key: _speechSpeedKey, value: speed);

  Future<String?> loadTranslationTarget() =>
      _storage.read(key: _translationTargetKey);

  Future<void> saveTranslationTarget(String code) =>
      _storage.write(key: _translationTargetKey, value: code);

  Future<void> save(AppSettings settings) async {
    await _storage.write(key: _serverUrlKey, value: settings.serverUrl);
    await _storage.write(key: _tokenKey, value: settings.token);
  }
}
