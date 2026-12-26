# Ad Astra: app

App Flutter per iPhone. Il piano del progetto è in `../PIANO_PROGETTO.md`.

- Prova nel browser: avviare il backend con `npm run dev`, poi `flutter run -d chrome`; nelle Impostazioni usare `http://localhost:3000` e il token locale. Registrazione e archivio funzionano solo sull'iPhone
- Dopo una modifica alle tabelle in `lib/core/database.dart`: `dart run build_runner build`
- Controlli: `flutter analyze` e `flutter test`
- File per iPhone: su GitHub, Actions > "App iPhone" > Run workflow
