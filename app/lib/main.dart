import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router.dart';
import 'core/theme.dart';

// Punto di partenza dell'app, come index.ts nel backend.
void main() {
  runApp(
    // ProviderScope contiene tutti i provider di Riverpod. I nuovi tentativi
    // automatici sono disattivati: con un token errato sarebbero inutili.
    ProviderScope(retry: (_, _) => null, child: const AdAstraApp()),
  );
}

class AdAstraApp extends ConsumerWidget {
  const AdAstraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Ad Astra',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: const Locale('it'),
      supportedLocales: const [Locale('it')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
