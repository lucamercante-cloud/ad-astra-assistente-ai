import { UsageLimitError } from "../../errors/usage-limit.error";
import deepgramProvider, { DEEPGRAM_MICRO_DOLLARS_PER_MINUTE } from "../../providers/deepgram.provider";
import { BYTES_PER_SECOND, TranscriptionProvider, TranscriptionStream } from "../../providers/transcription.provider";
import usageSrv from "../usage/usage.service";
import { TranscriptionEndReason, TranscriptionMessage } from "./transcription.entity";

// si prenota l'uso a blocchi, sempre prima di inoltrare l'audio
const BLOCK_SECONDS = 10;
const BLOCK_BYTES = BLOCK_SECONDS * BYTES_PER_SECOND;
// margine per il testo inviato all'app e per le intestazioni di rete
const BLOCK_TRAFFIC = Math.ceil(BLOCK_BYTES * 1.1);
const BLOCK_COST = Math.ceil(DEEPGRAM_MICRO_DOLLARS_PER_MINUTE * BLOCK_SECONDS / 60);

// audio in attesa oltre il quale si chiude: circa 2 minuti
const MAX_PENDING_BYTES = 120 * BYTES_PER_SECOND;
const IDLE_TIMEOUT = 5 * 60_000;

type Notify = (message: TranscriptionMessage) => void;

// una registrazione in corso, dall'apertura alla chiusura
export class TranscriptionSession {
    private stream?: TranscriptionStream;
    private queue: Promise<void> = Promise.resolve();
    private pendingBytes = 0;
    private reservedBytes = 0;
    private stopping = false;
    private ended = false;
    private endReason: TranscriptionEndReason = 'completed';
    private idleTimer?: NodeJS.Timeout;

    constructor(private readonly provider: TranscriptionProvider, private readonly notify: Notify) { }

    async start(): Promise<void> {
        try {
            // il primo blocco si prenota subito: se il limite è raggiunto non si apre nemmeno Deepgram
            await this.reserveBlock();
            const stream = await this.provider.open({
                onPartial: text => this.notify({ type: 'partial', text }),
                onFinal: segments => this.notify({ type: 'final', segments }),
                onClose: err => {
                    if (err) {
                        console.error(err);
                    }
                    this.end(err ? 'unavailable' : this.endReason);
                }
            });
            // l'app potrebbe essersi scollegata durante l'attesa
            if (this.ended) {
                stream.abort();
                return;
            }
            this.stream = stream;
            this.resetIdleTimer();
            this.notify({ type: 'ready' });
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

    private async reserveBlock(): Promise<void> {
        await usageSrv.reserve('render', { bytes: BLOCK_TRAFFIC });
        await usageSrv.reserve('deepgram', { microDollars: BLOCK_COST });
        this.reservedBytes += BLOCK_BYTES;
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

    constructor(private readonly provider: TranscriptionProvider = deepgramProvider) { }

    // una sola registrazione alla volta: se l'app si ricollega, la vecchia si chiude
    // e non continua a consumare credito
    open(notify: Notify): TranscriptionSession {
        this.current?.abort('replaced');
        const session = new TranscriptionSession(this.provider, message => {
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
