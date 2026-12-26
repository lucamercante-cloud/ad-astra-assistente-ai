import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/api_exception.dart';
import '../domain/service_usage.dart';

/// autoDispose: i dati si buttano quando nessuna schermata li usa più.
final usageProvider = FutureProvider.autoDispose<List<ServiceUsage>>((
  ref,
) async {
  final client = await ref.watch(apiClientProvider.future);
  final json = await client.get('/usage');
  try {
    return [
      for (final item in json as List)
        ServiceUsage.fromJson(item as Map<String, dynamic>),
    ];
  } on TypeError {
    // il server ha risposto con dati di forma diversa da quella attesa
    throw const ApiException(ApiErrorKind.unexpected);
  }
});
