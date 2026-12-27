import 'package:material_ui/material_ui.dart';

import '../domain/plant.dart';

class PlantResults extends StatelessWidget {
  const PlantResults({super.key, required this.plants});

  final List<Plant> plants;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        for (final plant in plants)
          Card(
            child: ListTile(
              title: Text(plant.name),
              subtitle: Text(plant.details),
              trailing: Text(
                plant.percentage,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            '$plantWarning\nRiconoscimento di Pl@ntNet.',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
