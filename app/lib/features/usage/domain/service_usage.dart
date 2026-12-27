/// Consumi di un servizio, come restituiti da GET /api/usage.
class ServiceUsage {
  const ServiceUsage({
    required this.service,
    required this.available,
    required this.limits,
  });

  factory ServiceUsage.fromJson(Map<String, dynamic> json) => ServiceUsage(
    service: json['service'] as String,
    available: json['available'] as bool,
    limits: [
      for (final limit in json['limits'] as List)
        // I limiti al minuto si rinnovano troppo in fretta per mostrarli.
        if (limit['period'] != 'minute')
          UsageLimit.fromJson(limit as Map<String, dynamic>),
    ],
  );

  final String service;
  final bool available;
  final List<UsageLimit> limits;

  String get name => switch (service) {
    'deepgram' => 'Deepgram (trascrizione)',
    'groq-text' => 'Groq (testi)',
    'groq-whisper' => 'Groq Whisper (audio)',
    'plantnet' => 'Pl@ntNet (piante)',
    'vision' => 'Google Vision (monumenti)',
    'render' => 'Render (traffico del server)',
    _ => service,
  };
}

class UsageLimit {
  const UsageLimit({
    required this.unit,
    required this.period,
    required this.used,
    required this.quota,
    required this.percentage,
    required this.renewsAt,
  });

  factory UsageLimit.fromJson(Map<String, dynamic> json) => UsageLimit(
    unit: json['unit'] as String,
    period: json['period'] as String,
    used: json['used'] as num,
    quota: json['quota'] as num,
    percentage: (json['percentage'] as num).toDouble(),
    renewsAt: switch (json['renewsAt']) {
      final String date => DateTime.parse(date).toLocal(),
      _ => null,
    },
  );

  final String unit;
  final String period;
  final num used;
  final num quota;
  final double percentage;
  final DateTime? renewsAt;

  String get usedLabel => switch (unit) {
    'microDollars' =>
      '${_decimal(used / 1000000, 2)} \$ di ${_decimal(quota / 1000000, 0)} \$',
    'audioSeconds' =>
      '${_decimal(used / 60, 1)} min di ${_decimal(quota / 60, 0)} min',
    'bytes' =>
      '${_decimal(used / 1e9, 2)} GB di ${_decimal(quota / 1e9, 0)} GB',
    'tokens' => '$used di $quota token',
    _ => '$used di $quota richieste',
  };

  String get periodLabel => switch (period) {
    'hour' => 'Ogni ora',
    'day' => 'Ogni giorno',
    'month' => 'Ogni mese',
    'total' => 'Credito totale',
    _ => period,
  };

  String get renewalLabel {
    final date = renewsAt;
    if (date == null) return 'Non si rinnova';
    String two(int value) => value.toString().padLeft(2, '0');
    return 'Si rinnova il ${two(date.day)}/${two(date.month)} '
        'alle ${two(date.hour)}:${two(date.minute)}';
  }

  static String _decimal(num value, int digits) =>
      value.toStringAsFixed(digits).replaceAll('.', ',');
}
