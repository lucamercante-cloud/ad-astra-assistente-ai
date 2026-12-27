import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../transcription/presentation/recording_controller.dart';
import '../domain/speech.dart';
import 'reader_controller.dart';

/// Comandi della lettura, visibili in ogni scheda finché è attiva.
class ReaderBar extends ConsumerWidget {
  const ReaderBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reader = ref.watch(readerProvider);
    if (!reader.active) return const SizedBox.shrink();
    final controller = ref.read(readerProvider.notifier);

    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              tooltip: reader.paused ? 'Riprendi' : 'Pausa',
              onPressed: controller.togglePause,
              icon: Icon(reader.paused ? Icons.play_arrow : Icons.pause),
            ),
            IconButton(
              tooltip: 'Interrompi',
              onPressed: controller.stop,
              icon: const Icon(Icons.stop),
            ),
            Expanded(
              child: Text(reader.paused ? 'Lettura in pausa' : 'Lettura'),
            ),
            PopupMenuButton<SpeechSpeed>(
              tooltip: 'Velocità',
              initialValue: reader.speed,
              onSelected: controller.setSpeed,
              itemBuilder: (_) => [
                for (final speed in SpeechSpeed.values)
                  PopupMenuItem(value: speed, child: Text(speed.label)),
              ],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(reader.speed.label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ListenButton extends ConsumerWidget {
  const ListenButton({super.key, required this.text, this.language = 'it-IT'});

  final String text;
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Durante una registrazione il microfono sentirebbe la voce.
    final recording = ref.watch(
      recordingProvider.select((state) => state.isActive),
    );
    final failed = ref.watch(readerProvider.select((state) => state.failed));

    return TextButton.icon(
      onPressed: recording || failed
          ? null
          : () => ref
                .read(readerProvider.notifier)
                .read(text, language: language),
      icon: const Icon(Icons.volume_up_outlined),
      label: Text(failed ? 'Lettura non disponibile' : 'Ascolta'),
    );
  }
}
