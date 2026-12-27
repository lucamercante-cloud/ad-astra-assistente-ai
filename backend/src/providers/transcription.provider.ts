import { TranscriptSegment, TranscriptionServiceName } from "../api/transcription/transcription.entity";
import { UsageAmounts, UsageService } from "../api/usage/usage.entity";

// audio richiesto all'app: PCM 16 bit, mono, 16 kHz
export const SAMPLE_RATE = 16000;
export const BYTES_PER_SECOND = SAMPLE_RATE * 2;

export interface TranscriptionHandlers {
    onPartial: (text: string) => void;
    // end: secondi di audio elaborati finora
    onFinal: (segments: TranscriptSegment[], end: number) => void;
    // chiamato una volta sola; l'errore manca se la sessione è finita regolarmente
    onClose: (err?: Error) => void;
}

export interface TranscriptionStream {
    send(audio: Buffer): void;
    finish(): void;  // elabora l'audio rimasto, poi chiude
    abort(): void;   // chiude subito
}

// interfaccia comune: per cambiare servizio si scrive un altro provider
export interface TranscriptionProvider {
    readonly name: TranscriptionServiceName;
    readonly usageService: UsageService;
    // quanto si prenota, e per quanti secondi di audio basta
    readonly blockSeconds: number;
    readonly blockUsage: UsageAmounts;
    open(handlers: TranscriptionHandlers): Promise<TranscriptionStream>;
}
