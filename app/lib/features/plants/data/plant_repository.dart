import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/api_exception.dart';
import '../domain/plant.dart';

final plantRepositoryProvider = Provider(PlantRepository.new);

class PlantRepository {
  PlantRepository(this._ref);

  final Ref _ref;

  /// Elenco vuoto se nella foto non si riconosce una pianta.
  Future<List<Plant>> identify(Uint8List photo, PlantOrgan organ) async {
    final client = await _ref.read(apiClientProvider.future);
    final json = await client.postPhoto('/plants?organ=${organ.name}', photo);
    try {
      return [
        for (final item in json as List)
          Plant.fromJson(item as Map<String, dynamic>),
      ];
    } on TypeError {
      throw const ApiException(ApiErrorKind.unexpected);
    }
  }
}
