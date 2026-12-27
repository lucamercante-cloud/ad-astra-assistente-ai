# Piano di progetto: app assistente AI (privata, iPhone)

## 1. Obiettivo
App mobile a uso personale che trascrive conversazioni, le elabora con l'AI e riconosce testi, piante e monumenti dalle foto.

## 2. Vincoli
- Solo piani gratuiti. **Nessun addebito, mai.**
- Sviluppo su Windows; test quotidiano in Chrome (grafica e navigazione) e sull'iPhone (microfono, fotocamera, testo da foto, voce). Emulatore Android rimandato: da valutare nella tappa 2 se le prove sull'iPhone sono troppo lente.
- Dispositivo finale: iPhone 13 Pro (senza Apple Intelligence).
- Distribuzione privata, senza App Store.
- Lingua dell'interfaccia: italiano.
- Lo sviluppatore conosce JavaScript/TypeScript e Java/C#; Flutter solo di nome. **Spiegare le scelte e i concetti Dart mentre si procede.**

## 3. Funzionalità
| ID | Funzione | Servizio | Dove gira |
|----|----------|----------|-----------|
| F1 | Trascrizione in tempo reale | Deepgram (streaming); riserva: Groq Whisper (a blocchi, non in diretta) | Online |
| F2 | Distinzione di chi parla | Deepgram (diarization); non disponibile con Groq | Online |
| F3 | Riassunti | Groq | Online |
| F4 | Cose da fare, scadenze, decisioni | Groq | Online |
| F5 | Titoli e categorie automatici | Groq | Online |
| F7 | Traduzione | Apple Translation (iOS 26) | Sul telefono |
| F9 | Lettura ad alta voce | Voci di iOS (`AVSpeechSynthesizer`) | Sul telefono |
| F10 | Testo da foto | Apple Vision | Sul telefono |
| F12 | Riconoscimento piante | Pl@ntNet API | Online |
| F13 | Riconoscimento monumenti | Posizione + Wikipedia + Groq (Google Vision scartato il 27/12/2026: richiede la fatturazione) | Online |

Fuori ambito per ora: domande sulle registrazioni, flashcard e quiz, codici a barre.

### Scelta del servizio di trascrizione
Nelle impostazioni dell'app, modificabile anche prima di ogni registrazione:
- **Automatico** (predefinito): Deepgram; raggiunta la soglia del credito, Groq.
- **Deepgram:** testo in diretta e distinzione di chi parla. Raggiunta la soglia, l'app avvisa e propone Groq.
- **Groq:** risparmia il credito Deepgram; testo in ritardo, a blocchi, senza distinzione di chi parla.

Regole:
- Il servizio si sceglie all'avvio della registrazione e non cambia a metà. Se la soglia scatta durante la registrazione, la sessione si chiude, il testo già ricevuto si conserva e l'app propone di continuare con Groq in una nuova.
- L'app mostra sempre quale servizio è in uso e la quota rimasta.
- Il backend verifica i limiti del servizio scelto, qualunque sia la scelta dell'app.
- I due servizi stanno in `providers/` dietro un'interfaccia comune.

Decisioni della tappa 2 (verificate il 26/12/2026):
- Deepgram Nova-3, italiano, con `punctuate` e non `smart_format` (che trasforma "Secondo me" in "2º me") e con `mip_opt_out`.
- Si salva **solo il testo**, mai l'audio. Il testo si salva man mano che arriva.
- L'app invia PCM 16 bit, mono, 16 kHz. Niente compressione (deciso il 27/12/2026): bastano circa 35 ore al mese entro il limite di Render, e il codice resta semplice.
- L'app conserva in memoria l'audio non ancora elaborato e lo rimanda se cade la rete (fino a 90 secondi senza rete); dopo la riconnessione le persone ricevono numeri nuovi.
- Distinzione di chi parla: in diretta non è precisa. Rielaborare la registrazione intera funziona meglio, ma richiede di conservare l'audio: **scartato** il 27/12/2026 perché troppo pesante.
- Groq Whisper (`whisper-large-v3-turbo`): parti da 75-80 secondi, tagliate nel punto più silenzioso; il silenzio non si invia, perché Whisper inventa frasi. Circa 25 minuti all'ora e 105 al giorno.
- Automatico passa a Groq anche se Deepgram rifiuta la connessione, ma solo all'avvio.
- Registrazione e archivio funzionano solo sull'iPhone, non in Chrome.

Decisioni della tappa 3 (27/12/2026):
- L'analisi parte da sola a fine registrazione, se il testo è abbastanza lungo, oppure con il pulsante **Analizza**. Il backend non salva né registra nei log il testo; i risultati restano sul telefono.
- Un'unica richiesta produce titolo, categoria, riassunto, cose da fare, appuntamenti e decisioni. Oltre 12.000 caratteri il testo si divide in parti, una al minuto; se l'app si chiude riprende dalla parte mancante.
- Il titolo scritto dall'utente ha la precedenza su quello automatico.
- **Calendario:** `add_2_calendar` apre il nuovo evento di iOS già compilato; l'utente sceglie il calendario (anche Google, se l'account è sull'iPhone) e conferma. Nessun collegamento diretto a Google, nessun permesso di lettura. Le modifiche fatte poi nel calendario non tornano nell'app.

## 4. Stack
- **App:** Flutter, Dart, Riverpod (stato), go_router (navigazione), Drift (database locale).
- **Backend:** Node.js, TypeScript, Express, `ws` (WebSocket), MongoDB Atlas (piano gratuito M0) per i consumi, class-validator e class-transformer per la validazione (come negli esempi); regole di stile nella skill `backend-stile`.
- **Hosting backend:** Render, piano gratuito.
- **App:** nessun hosting, si installa sull'iPhone (sezione 9). L'indirizzo del backend è una variabile di configurazione (locale o Render).

## 5. Architettura
```
iPhone (Flutter) --HTTPS / WSS--> Backend (Express su Render) --> Deepgram, Groq, Pl@ntNet, Vision
        |                                  |
        |                                  +--> MongoDB Atlas (consumi)
        +-- sul telefono: funzioni di iOS (testo, traduzione), lettura vocale, database locale
```
Regole:
- Le chiavi API e la stringa di connessione ad Atlas stanno **solo** nel backend: `.env` in locale (escluso da Git), variabili d'ambiente su Render.
- L'app si autentica al backend con un token personale.
- Ogni chiamata a un servizio esterno passa dal controllo dei limiti.
- Registrazioni e trascrizioni restano sul telefono; il backend salva solo i consumi.

## 6. Struttura delle cartelle
```
/app
  lib/
    core/        # tema, router, client API, errori
    shared/      # widget riutilizzabili
    features/
      transcription/  insights/  translation/  tts/
      ocr/  plants/  landmarks/  usage/
        data/  domain/  presentation/
  test/
/backend
  src/
    app.ts  index.ts
    api/         # routes.ts e una cartella per risorsa (router, controller, service, model, entity, dto)
    errors/  lib/  utils/
    providers/   # un file per servizio esterno
  test/
```
Se i progetti di esempio usano una struttura diversa, **seguire gli esempi** e segnalare la differenza.

### Render (piano gratuito)
- Il servizio si sospende dopo 15 minuti senza traffico e impiega circa un minuto a ripartire.
- L'app chiama `/health` all'apertura e mostra "Avvio del server..." finché non risponde; la registrazione parte solo dopo.
- Il disco è temporaneo: non salvare nulla in locale.
- 750 ore gratuite al mese.
- La cartella radice del servizio è `backend/`.

### MongoDB Atlas (M0)
- Aggiornare i contatori con operazioni atomiche (`findOneAndUpdate` condizionato), per non superare la soglia con richieste contemporanee.
- Configurare l'accesso di rete per consentire le connessioni da Render; usare un utente con permessi limitati e una password lunga.

### Autenticazione: solo token personale
- App a utente unico: **niente registrazione, login, utenti, Passport o JWT**, anche se presenti negli esempi.
- Token casuale di 32 byte, generato dallo sviluppatore: `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`.
- Backend: variabile `APP_TOKEN` (`backend/.env` in locale, Environment su Render). Mai nel codice, in Git, nei log o nell'URL.
- App: inserito nella schermata impostazioni e salvato con `flutter_secure_storage`.
- Invio con l'intestazione `Authorization: Bearer <token>`, anche all'apertura del WebSocket.
- Un middleware protegge tutte le rotte tranne `/health`; risponde 401 se il token è errato. Se `APP_TOKEN` manca, rifiuta tutto.
- Se il token è compromesso: generarne uno nuovo e aggiornarlo su Render e nell'app.

## 7. Limiti e contatore dei consumi
| Servizio | Quota gratuita (da verificare sul sito) | Blocco a |
|----------|------------------------------------------|----------|
| Deepgram | 200 $ di credito iniziale, non si rinnova e non scade; **non inserire mai una carta** | 90% |
| Groq (testi, `gpt-oss-120b`) | 100 richieste al giorno e 8.000 token al minuto (verificati il 27/12/2026); 200.000 token al giorno (dalla documentazione) | 90% |
| Groq Whisper (audio) | verificati il 27/12/2026: 100 richieste al giorno e 1.800 secondi di audio all'ora; dalla documentazione: 7.200 secondi al giorno, minimo 10 secondi conteggiati per richiesta | 90% |
| Pl@ntNet | 500 identificazioni al giorno | 450 |
| Google Vision | 1.000 usi al mese | 900 |
| Render (traffico in uscita) | 5 GB al mese per tutto il workspace; **non inserire mai una carta** | 4,5 GB |

- Il backend **prenota l'uso prima** della chiamata e rifiuta se supera la soglia.
- Contare anche le richieste fallite, per prudenza.
- Per lo streaming, contare i secondi durante la sessione e chiuderla alla soglia. Deepgram si conta a prezzo pieno, diarization compresa: 0,0097 $ al minuto.
- Se il database dei consumi non è disponibile, **bloccare** le chiamate.
- Google: impostare anche una quota massima in Google Cloud. L'avviso di budget avvisa ma non blocca.
- Il contatore conta solo ciò che passa dal backend: non usare le stesse chiavi altrove.
- Schermata "Consumi": per ogni servizio, barra con percentuale, valore usato/limite e data di rinnovo. Giallo dal 70%, rosso dal 90%.

## 8. Privacy
- Prima di registrare, ricordare di chiedere il consenso ai presenti; mostrare un indicatore di registrazione.
- Controllare i termini sui dati di ogni servizio.

## 9. Installazione su iPhone
1. GitHub Actions (runner macOS, `.github/workflows/ios.yml`): `flutter build ios --release --no-codesign`, poi creare il file `.ipa`. Il repository è pubblico, quindi anche il file `.ipa` è scaricabile da altri: non inserire mai segreti nell'app.
2. Installare da Windows con Sideloadly e un Apple ID gratuito.
3. Attivare la Modalità sviluppatore sull'iPhone.
4. L'app scade dopo 7 giorni: reinstallarla. Verificare che i dati locali restino.

Non salvare mai password o Apple ID nel repository.

## 10. Tappe
Ogni tappa si chiude solo quando funziona ed è provata.
- [ ] **0. Preparazione:** installare Git, Node.js e Flutter; creare il repository GitHub, gli account (Render, Atlas, servizi) e le chiavi; app vuota con richiesta del microfono **installata sull'iPhone** (subito, per scoprire i problemi presto).
- [x] **1. Base:** backend con autenticazione e contatore dei consumi su Atlas (con test), primo deploy su Render; tema e navigazione dell'app.
- [x] **2. Trascrizione:** F1, F2, salvataggio locale.
- [x] **3. Analisi:** F3, F4, F5, calendario (testi lunghi divisi in blocchi).
- [x] **4. Sul telefono:** F7, F9, F10.
- [ ] **5. Foto:** F12, F13.
- [ ] **6. Rifinitura:** schermata Consumi, errori, mancanza di rete, grafica.

## 11. Decisioni aperte
- Nome dell'app, colori e stile grafico.

## 12. Indicazioni per Claude Code
- Il `CLAUDE.md` va nella cartella principale del progetto, accanto a `app/` e `backend/`.
- Leggere questo file e i progetti di esempio **prima** di scrivere codice; riassumere lo stile rilevato in `CLAUDE.md`.
- Proporre il piano di ogni tappa e attendere conferma.
- Verificare nella documentazione ufficiale versioni dei pacchetti, limiti e prezzi.
- Nessun servizio a pagamento senza approvazione esplicita.
