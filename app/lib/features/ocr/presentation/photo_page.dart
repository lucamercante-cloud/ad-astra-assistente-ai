import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../transcription/data/transcript_repository.dart';
import '../../translation/presentation/translation_page.dart';
import '../data/photo_service.dart';

class PhotoPage extends ConsumerStatefulWidget {
  const PhotoPage({super.key});

  @override
  ConsumerState<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends ConsumerState<PhotoPage> {
  final _text = TextEditingController();
  bool _hasText = false;
  bool _working = false;
  String? _message;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _read({required bool fromCamera}) async {
    final service = ref.read(photoServiceProvider);
    setState(() => _message = null);
    try {
      final path = await service.pick(fromCamera: fromCamera);
      if (path == null || !mounted) return;
      setState(() => _working = true);
      final text = await service.readText(path);
      if (!mounted) return;
      setState(() {
        _text.text = text;
        _hasText = text.isNotEmpty;
        _message = text.isEmpty
            ? 'Nessun testo trovato. Prova più da vicino, con più luce.'
            : null;
      });
    } on PlatformException catch (err) {
      _show(
        err.code.contains('access_denied')
            ? 'Permesso negato. Attivalo dalle Impostazioni dell\'iPhone, '
                  'alla voce Ad Astra.'
            : 'Foto non leggibile. Riprova.',
      );
    } catch (_) {
      _show('Funzione disponibile solo sull\'iPhone.');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _show(String message) {
    if (mounted) setState(() => _message = message);
  }

  void _clear() {
    setState(() {
      _text.clear();
      _hasText = false;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Testo copiato')));
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    if (text.isEmpty) {
      _show('Non c\'è testo da salvare.');
      return;
    }
    try {
      final id = await ref
          .read(transcriptRepositoryProvider)
          .createFromPhoto(text, DateTime.now());
      if (!mounted) return;
      _clear();
      context.go('/archivio/$id');
    } catch (_) {
      _show('Salvataggio non riuscito. Riprova.');
    }
  }

  @override
  Widget build(BuildContext context) {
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
            IconButton(
              tooltip: 'Scarta',
              onPressed: _clear,
              icon: const Icon(Icons.close),
            ),
          ],
        ],
      ),
      body: _working
          ? const Center(child: CircularProgressIndicator())
          : _hasText
          ? _editor(context)
          : _start(context),
    );
  }

  Widget _start(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            Icon(
              Icons.document_scanner_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              _message ??
                  'Leggi il testo di una foto. Il riconoscimento avviene sul '
                      'telefono e la foto non viene salvata.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            FilledButton.icon(
              onPressed: () => _read(fromCamera: true),
              icon: const Icon(Icons.photo_camera),
              label: const Text('Scatta una foto'),
            ),
            OutlinedButton.icon(
              onPressed: () => _read(fromCamera: false),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Scegli dalla libreria'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _editor(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Expanded(
            child: TextField(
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
