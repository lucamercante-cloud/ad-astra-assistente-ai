import 'package:ad_astra/features/transcription/data/microphone_service.dart';
import 'package:ad_astra/main.dart';
import 'package:flutter_test/flutter_test.dart';

// Sostituisce il microfono vero, che nei test non esiste.
class FakeMicrophone implements MicrophoneService {
  FakeMicrophone(this.answer);

  final Future<bool> Function() answer;

  @override
  Future<bool> requestPermission() => answer();
}

void main() {
  Future<void> tapButton(
    WidgetTester tester,
    Future<bool> Function() answer,
  ) async {
    await tester.pumpWidget(AdAstraApp(microphone: FakeMicrophone(answer)));
    await tester.tap(find.text('Consenti il microfono'));
    await tester.pumpAndSettle();
  }

  testWidgets('permesso concesso', (tester) async {
    await tapButton(tester, () async => true);
    expect(find.text('Microfono attivo e pronto.'), findsOneWidget);
    expect(find.text('Consenti il microfono'), findsNothing);
  });

  testWidgets('permesso negato: si può riprovare', (tester) async {
    await tapButton(tester, () async => false);
    expect(find.textContaining('Permesso negato'), findsOneWidget);
    expect(find.text('Consenti il microfono'), findsOneWidget);
  });

  testWidgets('microfono assente', (tester) async {
    await tapButton(tester, () async => throw Exception('no device'));
    expect(find.textContaining('non disponibile'), findsOneWidget);
  });
}
