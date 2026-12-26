import 'package:record/record.dart';

/// Unico punto dell'app che usa il microfono, come un provider del backend.
class MicrophoneService {
  /// Chiede il permesso la prima volta, poi restituisce la scelta già fatta.
  ///
  /// `Future<bool>` è l'equivalente di `Promise<boolean>` in TypeScript.
  Future<bool> requestPermission() async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission();
    } finally {
      await recorder.dispose();
    }
  }
}
