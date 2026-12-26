import 'package:material_ui/material_ui.dart';

import 'features/transcription/data/microphone_service.dart';
import 'features/transcription/presentation/microphone_page.dart';

// Punto di partenza dell'app, come index.ts nel backend.
void main() {
  runApp(AdAstraApp(microphone: MicrophoneService()));
}

class AdAstraApp extends StatelessWidget {
  const AdAstraApp({super.key, required this.microphone});

  final MicrophoneService microphone;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ad Astra',
      debugShowCheckedModeBanner: false,
      // Colori provvisori: lo stile grafico è ancora da decidere.
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: MicrophonePage(microphone: microphone),
    );
  }
}
