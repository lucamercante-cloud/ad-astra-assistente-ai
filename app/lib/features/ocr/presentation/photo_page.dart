import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api_exception.dart';
import '../../plants/data/plant_repository.dart';
import '../../plants/domain/plant.dart';
import '../../plants/presentation/plant_results.dart';
import '../../transcription/data/transcript_repository.dart';
import '../../translation/presentation/translation_page.dart';
import '../data/photo_service.dart';

enum PhotoMode { text, plant }

class PhotoPage extends ConsumerStatefulWidget {
  const PhotoPage({super.key});

  @override
  ConsumerState<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends ConsumerState<PhotoPage> {
  final _text = TextEditingController();
  PhotoMode _mode = PhotoMode.text;
  PlantOrgan _organ = PlantOrgan.auto;

  bool _hasText = false;
  List<Plant>? _plants;

  /// Foto non ancora riconosciuta: senza rete si riprova senza rifarla.
  Uint8List? _pending;
  bool _working = false;
  String? _message;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _start({required bool fromCamera}) => _run(() async {
    final service = ref.read(photoServiceProvider);
    final path = await service.pick(fromCamera: fromCamera);
    if (path == null || !mounted) return;
    setState(() {
      _pending = null;
      _working = true;
    });
    switch (_mode) {
      case PhotoMode.text:
        final text = await service.readText(path);
        if (!mounted) return;
        _text.text = text;
        _hasText = text.isNotEmpty;
        if (text.isEmpty) {
          _message = 'Nessun testo trovato. Prova più da vicino, con più luce.';
        }
      case PhotoMode.plant:
        _pending = await service.prepare(path);
        await _identify();
    }
  });

  Future<void> _retry() => _run(() async {
    setState(() => _working = true);
    await _identify();
  });

  Future<void> _identify() async {
    final plants = await ref
        .read(plantRepositoryProvider)
        .identify(_pending!, _organ);
    if (!mounted) return;
    _pending = null;
    if (plants.isEmpty) {
      _message =
          'Nessuna pianta riconosciuta. Inquadra una sola pianta, da vicino.';
    } else {
      _plants = plants;
    }
  }

  /// Esegue e spiega gli errori; alla fine aggiorna la schermata.
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _message = null);
    try {
      await action();
    } on ApiException catch (err) {
      _message = err.kind.message;
    } on PlatformException catch (err) {
      _message = err.code.contains('access_denied')
          ? 'Permesso negato. Attivalo dalle Impostazioni dell\'iPhone, '
                'alla voce Ad Astra.'
          : 'Foto non leggibile. Riprova.';
    } catch (_) {
      _message = 'Funzione disponibile solo sull\'iPhone.';
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _clear() {
    setState(() {
      _text.clear();
      _hasText = false;
      _plants = null;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Testo copiato')));
  }

  Future<void> _save() async {
    final plants = _plants;
    final text = plants == null ? _text.text.trim() : describePlants(plants);
    if (text.isEmpty) {
      setState(() => _message = 'Non c\'è testo da salvare.');
      return;
    }
    try {
      final id = await ref
          .read(transcriptRepositoryProvider)
          .createFromPhoto(
            text,
            DateTime.now(),
            title: plants?.first.name,
            category: plants == null ? null : 'Piante',
          );
      if (!mounted) return;
      _clear();
      context.go('/archivio/$id');
    } catch (_) {
      if (!mounted) return;
      setState(() => _message = 'Salvataggio non riuscito. Riprova.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasResult = _hasText || _plants != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Foto'),
        actions: [
          if (_hasText) ...[
            IconButton(
              tooltip: 'Traduci',
              onPressed: () => openTranslation(context, _text.text),
              icon: const Icon(Icons.translate),
            ),
            IconButton(
              tooltip: 'Copia',
              onPressed: _copy,
              icon: const Icon(Icons.copy),
            ),
          ],
          if (hasResult)
            IconButton(
              tooltip: 'Scarta',
              onPressed: _clear,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
      body: _working
          ? const Center(child: CircularProgressIndicator())
          : hasResult
          ? _result()
          : _choice(context),
    );
  }

  Widget _choice(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            SegmentedButton<PhotoMode>(
              segments: const [
                ButtonSegment(
                  value: PhotoMode.text,
                  icon: Icon(Icons.document_scanner_outlined),
                  label: Text('Testo'),
                ),
                ButtonSegment(
                  value: PhotoMode.plant,
                  icon: Icon(Icons.local_florist_outlined),
                  label: Text('Pianta'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (value) => setState(() {
                _mode = value.single;
                _message = null;
                _pending = null;
              }),
            ),
            Text(
              _message ??
                  switch (_mode) {
                    PhotoMode.text =>
                      'Leggi il testo di una foto. Il riconoscimento avviene '
                          'sul telefono e la foto non viene salvata.',
                    PhotoMode.plant =>
                      'Scopri che pianta è. La foto viene inviata a Pl@ntNet, '
                          'senza la posizione, e non viene salvata.',
                  },
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_mode == PhotoMode.plant)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final organ in PlantOrgan.values)
                    ChoiceChip(
                      label: Text(organ.label),
                      selected: organ == _organ,
                      onSelected: (_) => setState(() => _organ = organ),
                    ),
                ],
              ),
            if (_pending != null)
              FilledButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Riprova con la stessa foto'),
              ),
            FilledButton.icon(
              onPressed: () => _start(fromCamera: true),
              icon: const Icon(Icons.photo_camera),
              label: const Text('Scatta una foto'),
            ),
            OutlinedButton.icon(
              onPressed: () => _start(fromCamera: false),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Scegli dalla libreria'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _result() {
    final plants = _plants;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Expanded(
            child: plants != null
                ? PlantResults(plants: plants)
                : TextField(
                    controller: _text,
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      labelText: 'Controlla e correggi',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
          ),
          if (_message case final message?) Text(message),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Salva in Archivio'),
          ),
        ],
      ),
    );
  }
}
