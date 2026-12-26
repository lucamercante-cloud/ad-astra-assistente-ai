import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api_exception.dart';
import '../data/usage_repository.dart';
import '../domain/service_usage.dart';

class UsagePage extends ConsumerWidget {
  const UsagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(usageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consumi'),
        actions: [
          IconButton(
            tooltip: 'Aggiorna',
            onPressed: usage.isLoading
                ? null
                : () => ref.invalidate(usageProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: usage.when(
        skipLoadingOnRefresh: false,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _UsageError(
          kind: err is ApiException ? err.kind : ApiErrorKind.unexpected,
        ),
        data: (services) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final service in services) _ServiceCard(service: service),
          ],
        ),
      ),
    );
  }
}

class _UsageError extends ConsumerWidget {
  const _UsageError({required this.kind});

  final ApiErrorKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fixInSettings =
        kind == ApiErrorKind.missingToken || kind == ApiErrorKind.unauthorized;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            Text(kind.message, textAlign: TextAlign.center),
            FilledButton(
              onPressed: fixInSettings
                  ? () => context.go('/impostazioni')
                  : () => ref.invalidate(usageProvider),
              child: Text(fixInSettings ? 'Apri Impostazioni' : 'Riprova'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final ServiceUsage service;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(service.name, style: text.titleMedium),
            if (service.limits.isEmpty)
              const Text('Non ancora configurato')
            else if (!service.available)
              Text(
                'Bloccato: soglia raggiunta',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            for (final limit in service.limits) _LimitBar(limit: limit),
          ],
        ),
      ),
    );
  }
}

class _LimitBar extends StatelessWidget {
  const _LimitBar({required this.limit});

  final UsageLimit limit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = switch (limit.percentage) {
      >= 90 => Theme.of(context).colorScheme.error,
      >= 70 => Colors.amber,
      _ => Theme.of(context).colorScheme.primary,
    };
    final percentage = limit.percentage.toStringAsFixed(1).replaceAll('.', ',');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Row(
          children: [
            Expanded(child: Text(limit.periodLabel)),
            Text('$percentage%'),
          ],
        ),
        LinearProgressIndicator(
          value: (limit.percentage / 100).clamp(0, 1),
          color: color,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        Text(
          '${limit.usedLabel} · ${limit.renewalLabel}',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
