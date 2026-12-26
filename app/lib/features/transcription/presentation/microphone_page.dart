import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/microphone_service.dart';

enum MicrophoneStatus { unknown, requesting, granted, denied, error }

/// Schermata di prova della tappa 0: chiede il permesso del microfono.
///
/// È uno StatefulWidget perché deve ricordare un dato che cambia (lo stato del
/// permesso). Il widget è immutabile: il dato vive nella classe State qui sotto.
class MicrophonePage extends ConsumerStatefulWidget {
  const MicrophonePage({super.key});

  @override
  ConsumerState<MicrophonePage> createState() => _MicrophonePageState();
}

// Il trattino basso iniziale rende la classe privata a questo file.
class _MicrophonePageState extends ConsumerState<MicrophonePage> {
  MicrophoneStatus _status = MicrophoneStatus.unknown;

  Future<void> _requestPermission() async {
    // setState salva il nuovo valore e fa ridisegnare la schermata.
    setState(() => _status = MicrophoneStatus.requesting);

    MicrophoneStatus result;
    try {
      final granted = await ref
          .read(microphoneServiceProvider)
          .requestPermission();
      result = granted ? MicrophoneStatus.granted : MicrophoneStatus.denied;
    } catch (err) {
      debugPrint('Microphone error: $err');
      result = MicrophoneStatus.error;
    }

    // Durante l'attesa la schermata potrebbe essere stata chiusa.
    if (!mounted) return;
    setState(() => _status = result);
  }

  @override
  Widget build(BuildContext context) {
    // switch come espressione: il compilatore obbliga a coprire tutti i casi.
    final (icon, message) = switch (_status) {
      MicrophoneStatus.unknown => (
        Icons.mic_none,
        'Per trascrivere le conversazioni serve il microfono.',
      ),
      MicrophoneStatus.requesting => (
        Icons.mic_none,
        'In attesa della tua risposta...',
      ),
      MicrophoneStatus.granted => (Icons.mic, 'Microfono attivo e pronto.'),
      MicrophoneStatus.denied => (
        Icons.mic_off,
        'Permesso negato. Puoi attivarlo dalle Impostazioni, alla voce Ad Astra.',
      ),
      MicrophoneStatus.error => (
        Icons.error_outline,
        'Microfono non disponibile su questo dispositivo.',
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Registra')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 24,
            children: [
              Icon(
                icon,
                size: 72,
                color: Theme.of(context).colorScheme.primary,
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_status != MicrophoneStatus.granted)
                FilledButton(
                  // onPressed null disattiva il pulsante.
                  onPressed: _status == MicrophoneStatus.requesting
                      ? null
                      : _requestPermission,
                  child: const Text('Consenti il microfono'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
