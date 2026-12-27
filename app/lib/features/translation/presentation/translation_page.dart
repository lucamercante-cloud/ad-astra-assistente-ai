import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/data/settings_repository.dart';
import '../../tts/presentation/reader_bar.dart';
import '../data/translation_service.dart';
import '../domain/translation.dart';

class TranslateButton extends StatelessWidget {
  const TranslateButton({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => openTranslation(context, text),
      icon: const Icon(Icons.translate),
      label: const Text('Traduci'),
    );
  }
}

/// Si apre sopra la pagina corrente: la barra in basso resta visibile.
Future<void> openTranslation(BuildContext context, String text) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => TranslationPage(text: text)));

class TranslationPage extends ConsumerStatefulWidget {
  const TranslationPage({super.key, required this.text});

  final String text;

  @override
  ConsumerState<TranslationPage> createState() => _TranslationPageState();
}

class _TranslationPageState extends ConsumerState<TranslationPage> {
  late final _originals = splitForTranslation(widget.text);

  TranslationOptions? _options;
  String? _target;
  List<String>? _translated;
  String? _error;

  /// Scarta le risposte arrivate dopo un cambio di lingua.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Rilegge le lingue, poi traduce.
  Future<void> _load({String? source}) async {
    final request = ++_request;
    setState(() {
      _translated = null;
      _error = null;
    });
    try {
      final options = await ref
          .read(translationServiceProvider)
          .loadOptions(widget.text, source: source);
      final preferred =
          _target ??
          await ref.read(settingsRepositoryProvider).loadTranslationTarget();
      if (!mounted || request != _request) return;
      setState(() {
        _options = options;
        _target = options.pickTarget(preferred);
      });
      await _translate();
    } catch (err) {
      _fail(request, err);
    }
  }

  Future<void> _translate() async {
    final request = ++_request;
    final options = _options!;
    final target = _target;
    setState(() {
      _translated = null;
      _error = target == null
          ? 'Traduzione non disponibile da questa lingua.'
          : null;
    });
    if (target == null) return;
    try {
      final translated = await ref
          .read(translationServiceProvider)
          .translate(_originals, source: options.source, target: target);
      if (translated.length != _originals.length) {
        throw const FormatException('Traduzione incompleta');
      }
      if (!mounted || request != _request) return;
      setState(() => _translated = translated);
    } catch (err) {
      _fail(request, err);
    }
  }

  void _fail(int request, Object err) {
    if (!mounted || request != _request) return;
    setState(
      () => _error = switch (err) {
        PlatformException(code: 'notInstalled') =>
          'Lingua da scaricare. Apri Impostazioni > App > Traduci > Lingue '
              'scaricate, scarica entrambe le lingue, poi premi Riprova.',
        PlatformException(code: 'unsupported') => 'Serve iOS 26 o successivo.',
        MissingPluginException() => 'Funzione disponibile solo sull\'iPhone.',
        _ => 'Traduzione non riuscita. Riprova.',
      },
    );
  }

  Future<void> _changeTarget(String target) async {
    setState(() => _target = target);
    await _translate();
    await ref.read(settingsRepositoryProvider).saveTranslationTarget(target);
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Traduzione copiata')));
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final translated = _translated;

    return Scaffold(
      appBar: AppBar(title: const Text('Traduzione')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (options != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: _LanguageMenu(
                      label: 'Da',
                      value: options.source,
                      languages: options.languages,
                      onChanged: (code) => _load(source: code),
                    ),
                  ),
                  Expanded(
                    child: _LanguageMenu(
                      label: 'A',
                      value: _target,
                      languages: options.targets,
                      showMissing: true,
                      onChanged: _changeTarget,
                    ),
                  ),
                ],
              ),
            ),
          if (translated != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  ListenButton(text: translated.join('\n'), language: _target),
                  TextButton.icon(
                    onPressed: () => _copy(translated.join('\n')),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copia'),
                  ),
                ],
              ),
            ),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final theme = Theme.of(context);
    if (_error case final error?) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 16,
            children: [
              Text(error, textAlign: TextAlign.center),
              FilledButton(
                onPressed: () => _load(source: _options?.source),
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
      );
    }
    final translated = _translated;
    if (translated == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _originals.length,
      separatorBuilder: (_, _) => const SizedBox(height: 20),
      itemBuilder: (_, index) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            _originals[index],
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SelectableText(translated[index], style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({
    required this.label,
    required this.value,
    required this.languages,
    required this.onChanged,
    this.showMissing = false,
  });

  final String label;
  final String? value;
  final List<TranslationLanguage> languages;
  final ValueChanged<String> onChanged;

  /// Segnala le lingue ancora da scaricare.
  final bool showMissing;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      // la chiave ricrea il campo quando la lingua cambia da fuori
      key: ValueKey('$label $value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final item in languages)
          DropdownMenuItem(
            value: item.code,
            child: Text(
              showMissing && !item.installed
                  ? '${item.name} (da scaricare)'
                  : item.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (code) {
        if (code != null && code != value) onChanged(code);
      },
    );
  }
}
