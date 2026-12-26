import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/app_settings.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni')),
      body: switch (ref.watch(settingsProvider)) {
        AsyncData(:final value) => _SettingsForm(settings: value),
        // Se il portachiavi non è leggibile si possono reinserire i dati.
        AsyncError() => const _SettingsForm(
          settings: AppSettings(
            serverUrl: AppSettings.defaultServerUrl,
            token: '',
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final _serverUrl = TextEditingController(
    text: widget.settings.serverUrl,
  );
  // Il token salvato non si mostra mai: il campo resta vuoto.
  final _token = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _serverUrl.dispose();
    _token.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final newToken = _token.text.trim();
    final serverUrl = AppSettings.normalizeServerUrl(_serverUrl.text)!;
    String message;
    try {
      await ref
          .read(settingsProvider.notifier)
          .save(
            AppSettings(
              serverUrl: serverUrl,
              token: newToken.isEmpty ? widget.settings.token : newToken,
            ),
          );
      _token.clear();
      _serverUrl.text = serverUrl;
      message = 'Impostazioni salvate';
    } catch (err) {
      debugPrint('Settings error: ${err.runtimeType}');
      message = 'Salvataggio non riuscito. Riprova.';
    }

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateUrl(String? value) =>
      AppSettings.normalizeServerUrl(value ?? '') == null
      ? 'Inserisci un indirizzo https valido'
      : null;

  String? _validateToken(String? value) {
    final token = value?.trim() ?? '';
    if (token.isEmpty) {
      return widget.settings.token.isEmpty ? 'Inserisci il token' : null;
    }
    // Niente spazi o a capo: spesso si aggiungono per errore incollando.
    return RegExp(r'^[\x21-\x7E]+$').hasMatch(token)
        ? null
        : 'Il token contiene caratteri non validi';
  }

  @override
  Widget build(BuildContext context) {
    final hasToken = widget.settings.token.isNotEmpty;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _serverUrl,
            decoration: const InputDecoration(
              labelText: 'Indirizzo del server',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.url,
            autocorrect: false,
            validator: _validateUrl,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _token,
            decoration: InputDecoration(
              labelText: 'Token personale',
              helperText: hasToken
                  ? 'Token salvato. Scrivi qui solo per sostituirlo.'
                  : 'È il valore di APP_TOKEN impostato su Render.',
              helperMaxLines: 2,
              border: const OutlineInputBorder(),
            ),
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            validator: _validateToken,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Salva'),
          ),
        ],
      ),
    );
  }
}
