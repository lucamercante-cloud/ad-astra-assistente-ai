import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../domain/transcription_service.dart';

final serviceChoiceProvider =
    AsyncNotifierProvider<ServiceChoiceController, TranscriptionService>(
      ServiceChoiceController.new,
    );

/// Il servizio preferito, ricordato tra un avvio e l'altro.
class ServiceChoiceController extends AsyncNotifier<TranscriptionService> {
  @override
  Future<TranscriptionService> build() async => TranscriptionService.parse(
    await ref.watch(settingsRepositoryProvider).loadService(),
  );

  Future<void> choose(TranscriptionService service) async {
    state = AsyncData(service);
    await ref.read(settingsRepositoryProvider).saveService(service.name);
  }
}
