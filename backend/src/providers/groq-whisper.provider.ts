import { TranscriptSegment } from "../api/transcription/transcription.entity";
import { BYTES_PER_SECOND, SAMPLE_RATE, TranscriptionHandlers, TranscriptionProvider, TranscriptionStream } from "./transcription.provider";

// Groq accetta solo file: l'audio si divide in parti da 75-80 secondi.
// Così 100 richieste al giorno bastano per tutti i 7.200 secondi disponibili.
const MIN_BLOCK_SECONDS = 75;
const MAX_BLOCK_BYTES = 80 * BYTES_PER_SECOND;
const REQUEST_TIMEOUT = 30_000;

const WINDOW_BYTES = BYTES_PER_SECOND / 5;
// volume sotto il quale non c'è voce (il massimo è 32767)
const SILENCE_LEVEL = 100;

type GroqSegment = {
    start: number;
    end: number;
    text: string;
}

const getLevel = (pcm: Buffer): number => {
    let sum = 0;
    for (let i = 0; i + 1 < pcm.length; i += 2) {
        sum += pcm.readInt16LE(i) ** 2;
    }
    return Math.sqrt(sum / Math.max(1, pcm.length >> 1));
}

const isSilent = (pcm: Buffer): boolean => {
    for (let i = 0; i < pcm.length; i += WINDOW_BYTES) {
        if (getLevel(pcm.subarray(i, i + WINDOW_BYTES)) > SILENCE_LEVEL) {
            return false;
        }
    }
    return true;
}

// si taglia nel punto più silenzioso, per non spezzare una parola
export const findCut = (pcm: Buffer): number => {
    let cut = MAX_BLOCK_BYTES;
    let lowest = Infinity;
    for (let i = MIN_BLOCK_SECONDS * BYTES_PER_SECOND; i + WINDOW_BYTES <= MAX_BLOCK_BYTES; i += WINDOW_BYTES) {
        const level = getLevel(pcm.subarray(i, i + WINDOW_BYTES));
        if (level < lowest) {
            lowest = level;
            cut = i + WINDOW_BYTES / 2;
        }
    }
    return cut;
}

const toWav = (pcm: Buffer): Buffer<ArrayBuffer> => {
    const header = Buffer.alloc(44);
    header.write('RIFF', 0);
    header.writeUInt32LE(36 + pcm.length, 4);
    header.write('WAVEfmt ', 8);
    header.writeUInt32LE(16, 16);
    header.writeUInt16LE(1, 20);                // PCM
    header.writeUInt16LE(1, 22);                // mono
    header.writeUInt32LE(SAMPLE_RATE, 24);
    header.writeUInt32LE(BYTES_PER_SECOND, 28);
    header.writeUInt16LE(2, 32);
    header.writeUInt16LE(16, 34);
    header.write('data', 36);
    header.writeUInt32LE(pcm.length, 40);
    return Buffer.concat([header, pcm]);
}

export class GroqWhisperProvider implements TranscriptionProvider {
    readonly name = 'groq';
    readonly usageService = 'groq-whisper';
    // si prenota la durata minima di una parte: le richieste reali non sono mai di più
    readonly blockSeconds = MIN_BLOCK_SECONDS;
    readonly blockUsage = { requests: 1, audioSeconds: MIN_BLOCK_SECONDS };

    constructor(private readonly url = 'https://api.groq.com/openai/v1/audio/transcriptions') { }

    async open(handlers: TranscriptionHandlers): Promise<TranscriptionStream> {
        if (!process.env.GROQ_API_KEY) {
            throw new Error('GROQ_API_KEY is not set');
        }

        const controller = new AbortController();
        let audio: Buffer = Buffer.alloc(0);
        let sentBytes = 0;
        let closed = false;
        let queue: Promise<void> = Promise.resolve();

        const close = (err?: Error) => {
            if (!closed) {
                closed = true;
                handlers.onClose(err);
            }
        };

        // una richiesta alla volta, così i testi restano in ordine
        const enqueue = (pcm: Buffer) => {
            const start = sentBytes / BYTES_PER_SECOND;
            sentBytes += pcm.length;
            const end = sentBytes / BYTES_PER_SECOND;
            queue = queue.then(async () => {
                if (closed) {
                    return;
                }
                try {
                    const segments = await this.transcribe(pcm, start, controller.signal);
                    if (!closed) {
                        handlers.onFinal(segments, end);
                    }
                } catch (err) {
                    close(err as Error);
                }
            });
        };

        return {
            send: chunk => {
                audio = Buffer.concat([audio, chunk]);
                while (audio.length >= MAX_BLOCK_BYTES) {
                    const cut = findCut(audio);
                    enqueue(audio.subarray(0, cut));
                    audio = audio.subarray(cut);
                }
            },
            finish: () => {
                if (audio.length > 0) {
                    enqueue(audio);
                    audio = Buffer.alloc(0);
                }
                queue = queue.then(() => close());
            },
            abort: () => {
                closed = true;
                controller.abort();
            }
        };
    }

    private async transcribe(pcm: Buffer, start: number, signal: AbortSignal): Promise<TranscriptSegment[]> {
        if (isSilent(pcm)) {
            return [];
        }

        const form = new FormData();
        form.append('file', new Blob([toWav(pcm)], { type: 'audio/wav' }), 'audio.wav');
        form.append('model', 'whisper-large-v3-turbo');
        form.append('language', 'it');
        form.append('temperature', '0');
        form.append('response_format', 'verbose_json');

        const res = await fetch(this.url, {
            method: 'POST',
            headers: { Authorization: `Bearer ${process.env.GROQ_API_KEY}` },
            body: form,
            signal: AbortSignal.any([signal, AbortSignal.timeout(REQUEST_TIMEOUT)])
        });
        if (!res.ok) {
            throw new Error(`Groq responded with ${res.status}`);
        }

        const { segments } = await res.json() as { segments: GroqSegment[] };
        // nel silenzio Whisper inventa frasi come "Grazie."
        const spoken = segments.filter(segment => !isSilent(pcm.subarray(
            Math.floor(segment.start * SAMPLE_RATE) * 2,
            Math.ceil(segment.end * SAMPLE_RATE) * 2
        )));
        if (spoken.length === 0) {
            return [];
        }
        return [{
            speaker: null,
            text: spoken.map(segment => segment.text.trim()).join(' '),
            start: start + spoken[0].start
        }];
    }
}

export default new GroqWhisperProvider();
