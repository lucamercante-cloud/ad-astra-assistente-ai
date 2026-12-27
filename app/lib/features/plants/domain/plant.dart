enum PlantOrgan {
  auto('Automatico'),
  leaf('Foglia'),
  flower('Fiore'),
  fruit('Frutto'),
  bark('Corteccia');

  const PlantOrgan(this.label);

  final String label;
}

class Plant {
  const Plant({
    required this.scientificName,
    required this.commonNames,
    required this.family,
    required this.score,
  });

  factory Plant.fromJson(Map<String, dynamic> json) => Plant(
    scientificName: json['scientificName'] as String,
    commonNames: (json['commonNames'] as List).cast<String>(),
    family: json['family'] as String,
    score: (json['score'] as num).toDouble(),
  );

  final String scientificName;
  final List<String> commonNames;
  final String family;

  /// Probabilità da 0 a 1.
  final double score;

  String get name => commonNames.firstOrNull ?? scientificName;
  String get percentage => '${(score * 100).round()}%';

  /// Quello che serve oltre al nome mostrato come titolo.
  String get details => [
    if (commonNames.isNotEmpty) scientificName,
    if (family.isNotEmpty) 'Famiglia: $family',
    if (commonNames.length > 1) 'Altri nomi: ${commonNames.skip(1).join(', ')}',
  ].join('\n');
}

const plantWarning =
    'Il riconoscimento può sbagliare. Non usarlo mai per decidere se una '
    'pianta o un fungo si può mangiare o toccare.';

/// Testo da conservare in archivio.
String describePlants(List<Plant> plants) => [
  for (final plant in plants)
    [
      '${plant.name} (${plant.percentage})',
      if (plant.details.isNotEmpty) plant.details,
    ].join('\n'),
  plantWarning,
].join('\n\n');
