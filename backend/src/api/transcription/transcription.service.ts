import { UsageLimitError } from "../../errors/usage-limit.error";
import deepgramProvider from "../../providers/deepgram.provider";
import groqWhisperProvider from "../../providers/groq-whisper.provider";
import { BYTES_PER_SECOND, TranscriptionProvider, TranscriptionStream } from "../../providers/transcription.provider";
import usageSrv from "../usage/usage.service";
import { TranscriptionChoice, TranscriptionEndReason, TranscriptionMessage, TranscriptionServiceName } from "./transcription.entity";

// margine per il testo inviato all'app e per le intestazioni di rete
const TRAFFIC_MARGIN = 1.1;

// audio in attesa oltre il quale si chiude; dopo una riconnessione l'app ne rimanda alcuni minuti
const MAX_PENDING_BYTES = 300 * BYTES_PER_SECOND;
const IDLE_TIMEOUT = 5 * 60_000;

type Notify = (message: TranscriptionMessage) => void;

// una registrazione in corso, dall'apertura alla chiusura
export class TranscriptionSession {
    private provider: TranscriptionProvider;
    private stream?: TranscriptionStream;
    private queue: Promise<void> = Promise.resolve();
    private pendingBytes = 0;
    private reservedBytes = 0;
    private stopping = false;
    private ended = false;
    private endReason: TranscriptionEndReason = 'completed';
    private idleTimer?: NodeJS.Timeout;

    // providers: in ordine di preferenza, si passa al successivo solo prima di iniziare
    constructor(private readonly providers: TranscriptionProvider[], private readonly notify: Notify) {
        this.provider = providers[0];
    }

    async start(): Promise<void> {
        try {
            const stream = await this.openFirstAvailable();
            // l'app potrebbe essersi scollegata durante l'attesa
            if (this.ended) {
                stream.abort();
                return;
            }
            this.stream = stream;
            this.resetIdleTimer();
            this.notify({ type: 'ready', service: this.provider.name });
        } catch (err) {
            this.fail(err);
        }
    }

    // l'audio va in coda: resta in ordine anche mentre si aspetta una prenotazione
    sendAudio(audio: Buffer): void {
        if (this.stopping || this.ended || !this.stream) {
            return;
        }
        this.resetIdleTimer();
        this.pendingBytes += audio.length;
        if (this.pendingBytes > MAX_PENDING_BYTES) {
            this.stop('unavailable');
            return;
        }

        this.queue = this.queue.then(async () => {
            this.pendingBytes -= audio.length;
            if (this.ended || this.endReason !== 'completed') {
                return;
            }
            try {
                while (this.reservedBytes < audio.length) {
                    await this.reserveBlock();
                }
                this.reservedBytes -= audio.length;
                this.stream!.send(audio);
            } catch (err) {
                this.fail(err);
            }
        });
    }

    // chiusura regolare: prima si inoltra l'audio in coda, poi si aspettano gli ultimi testi
    stop(reason: TranscriptionEndReason = 'completed'): void {
        if (this.ended || this.stopping) {
            return;
        }
        this.stopping = true;
        this.endReason = reason;
        clearTimeout(this.idleTimer);
        this.queue = this.queue.then(() => {
            if (this.stream) {
                this.stream.finish();
            } else {
                this.end(reason);
            }
        });
    }

    // chiusura immediata: l'app non è più collegata
    abort(reason: TranscriptionEndReason = 'completed'): void {
        this.end(reason);
        this.stream?.abort();
    }

    private async openFirstAvailable(): Promise<TranscriptionStream> {
        let error: unknown;
        for (const provider of this.providers) {
            this.provider = provider;
            this.reservedBytes = 0;
            try {
                // il primo blocco si prenota subito: se il limite è raggiunto il servizio non si apre nemmeno
                await this.reserveBlock();
                return await provider.open({
                    onPartial: text => this.notify({ type: 'partial', text }),
                    onFinal: (segments, end) => this.notify({ type: 'final', segments, end }),
                    onClose: err => {
                        if (err) {
                            console.error(err);
                        }
                        this.end(err ? 'unavailable' : this.endReason);
                    }
                });
            } catch (err) {
                console.error(`${provider.name} not available`, err);
                error = err;
            }
        }
        throw error;
    }

    private async reserveBlock(): Promise<void> {
        const { usageService, blockSeconds, blockUsage } = this.provider;
        const bytes = blockSeconds * BYTES_PER_SECOND;
        await usageSrv.reserve(usageService, blockUsage);
        await usageSrv.reserve('render', { bytes: Math.ceil(bytes * TRAFFIC_MARGIN) });
        this.reservedBytes += bytes;
    }

    private fail(err: unknown): void {
        const reason = err instanceof UsageLimitError ? 'limit' : 'unavailable';
        if (reason === 'unavailable') {
            console.error(err);
        }
        this.endReason = reason;
        this.stopping = true;
        clearTimeout(this.idleTimer);
        if (this.stream) {
            this.stream.finish();
        } else {
            this.end(reason);
        }
    }

    private resetIdleTimer(): void {
        clearTimeout(this.idleTimer);
        this.idleTimer = setTimeout(() => this.stop('idle'), IDLE_TIMEOUT);
    }

    private end(reason: TranscriptionEndReason): void {
        if (this.ended) {
            return;
        }
        this.ended = true;
        clearTimeout(this.idleTimer);
        this.notify({ type: 'end', reason });
    }
}

export class TranscriptionService {
    private current?: TranscriptionSession;

    constructor(private readonly providers: Record<TranscriptionServiceName, TranscriptionProvider> = {
        deepgram: deepgramProvider,
        groq: groqWhisperProvider
    }) { }

    // una sola registrazione alla volta: se l'app si ricollega, la vecchia si chiude
    // e non continua a consumare credito
    open(choice: TranscriptionChoice, notify: Notify): TranscriptionSession {
        this.current?.abort('replaced');
        const { deepgram, groq } = this.providers;
        const providers = choice === 'auto' ? [deepgram, groq] : [this.providers[choice]];
        const session = new TranscriptionSession(providers, message => {
            if (message.type === 'end' && this.current === session) {
                this.current = undefined;
            }
            notify(message);
        });
        this.current = session;
        return session;
    }
}

export default new TranscriptionService();
