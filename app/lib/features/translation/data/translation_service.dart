import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/native_channel.dart';
import '../domain/translation.dart';

final translationServiceProvider = Provider((ref) => TranslationService());

/// La traduzione avviene sul telefono, anche senza rete.
class TranslationService {
  /// Senza [source] iOS riconosce la lingua dal testo.
  Future<TranslationOptions> loadOptions(String text, {String? source}) async {
    final json = await nativeChannel.invokeMapMethod<String, Object?>(
      'translationOptions',
      {'text': text, 'source': source},
    );
    return TranslationOptions(
      source: json!['source']! as String,
      languages: [
        for (final item
            in (json['languages']! as List).cast<Map<Object?, Object?>>())
          TranslationLanguage(
            code: item['code']! as String,
            name: item['name']! as String,
            supported: item['supported']! as bool,
            installed: item['installed']! as bool,
          ),
      ],
    );
  }

  Future<List<String>> translate(
    List<String> texts, {
    required String source,
    required String target,
  }) async =>
      await nativeChannel.invokeListMethod<String>('translate', {
        'texts': texts,
        'source': source,
        'target': target,
      }) ??
      const [];
}
