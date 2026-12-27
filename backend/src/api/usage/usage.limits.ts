import { UsageLimit, UsageService } from "./usage.entity";

// Un servizio senza limiti è bloccato: va configurato prima di usarlo.
// Ogni servizio può avere un solo limite per ogni coppia unità + periodo.
export const usageLimits: Record<UsageService, UsageLimit[]> = {
    // 200 $ una tantum, contati in milionesimi di dollaro per usare solo numeri interi
    deepgram: [
        { unit: 'microDollars', period: 'total', quota: 200_000_000, threshold: 180_000_000 }
    ],
    // da compilare quando si sceglie il modello (PIANO_PROGETTO.md, sezione 11)
    'groq-text': [],
    // letti dalle risposte di Groq il 27/12/2026; il limite giornaliero di audio viene dalla documentazione
    'groq-whisper': [
        { unit: 'requests', period: 'day', quota: 100, threshold: 90 },
        { unit: 'audioSeconds', period: 'hour', quota: 1800, threshold: 1620 },
        { unit: 'audioSeconds', period: 'day', quota: 7200, threshold: 6480 }
    ],
    plantnet: [
        { unit: 'requests', period: 'day', quota: 500, threshold: 450 }
    ],
    // il mese di Google segue l'ora del Pacifico: con UTC il contatore ripartirebbe troppo presto
    vision: [
        { unit: 'requests', period: 'month', quota: 1000, threshold: 900, timeZone: 'America/Los_Angeles' }
    ],
    // traffico in uscita; conta solo questa app, ma la quota è di tutto il workspace
    render: [
        { unit: 'bytes', period: 'month', quota: 5_000_000_000, threshold: 4_500_000_000 }
    ]
};
