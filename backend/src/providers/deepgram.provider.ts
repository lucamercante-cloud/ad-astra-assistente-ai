import WebSocket from "ws";
import { TranscriptSegment } from "../api/transcription/transcription.entity";
import { SAMPLE_RATE, TranscriptionHandlers, TranscriptionProvider, TranscriptionStream } from "./transcription.provider";

// Prezzo pieno, non quello in promozione: 0,0077 $ (Nova-3) + 0,0020 $ (chi parla) al minuto.
// https://deepgram.com/pricing, verificato il 26/12/2026
const MICRO_DOLLARS_PER_MINUTE = 9700;
const BLOCK_SECONDS = 10;

const OPEN_TIMEOUT = 10_000;
const FINISH_TIMEOUT = 10_000;
// senza audio Deepgram chiude dopo circa 12 secondi
const KEEP_ALIVE_INTERVAL = 4_000;

type DeepgramWord = {
    word: string;
    punctuated_word?: string;
    speaker?: number;
    start: number;
}

// unisce le parole consecutive della stessa persona
export const groupBySpeaker = (words: DeepgramWord[]): TranscriptSegment[] => {
    const segments: TranscriptSegment[] = [];
    for (const word of words) {
        const speaker = word.speaker ?? null;
        const text = word.punctuated_word ?? word.word;
        const last = segments[segments.length - 1];
        if (last && last.speaker === speaker) {
            last.text += ` ${text}`;
        } else {
            segments.push({ speaker, text, start: word.start });
        }
    }
    return segments;
}

export class DeepgramProvider implements TranscriptionProvider {
    readonly name = 'deepgram';
    readonly usageService = 'deepgram';
    readonly blockSeconds = BLOCK_SECONDS;
    readonly blockUsage = { microDollars: Math.ceil(MICRO_DOLLARS_PER_MINUTE * BLOCK_SECONDS / 60) };

    constructor(private readonly baseUrl = 'wss://api.deepgram.com/v1/listen') { }

    async open(handlers: TranscriptionHandlers): Promise<TranscriptionStream> {
        const apiKey = process.env.DEEPGRAM_API_KEY;
        if (!apiKey) {
            throw new Error('DEEPGRAM_API_KEY is not set');
        }

        const params = new URLSearchParams({
            model: 'nova-3',
            language: 'it',
            encoding: 'linear16',
            sample_rate: String(SAMPLE_RATE),
            channels: '1',
            interim_results: 'true',
            // non smart_format: in italiano trasforma "Secondo me" in "2º me"
            punctuate: 'true',
            diarize_model: 'latest',
            endpointing: '300',
            // esclude l'audio dal programma di miglioramento dei modelli
            mip_opt_out: 'true'
        });

        const socket = new WebSocket(`${this.baseUrl}?${params}`, {
            headers: { Authorization: `Token ${apiKey}` },
            handshakeTimeout: OPEN_TIMEOUT
        });

        await new Promise<void>((resolve, reject) => {
            socket.once('open', resolve);
            socket.once('error', reject);
        });

        return this.createStream(socket, handlers);
    }

    private createStream(socket: WebSocket, handlers: TranscriptionHandlers): TranscriptionStream {
        let finishing = false;
        let failure: Error | undefined;
        let finishTimer: NodeJS.Timeout | undefined;

        const sendControl = (type: 'KeepAlive' | 'CloseStream') => {
            if (socket.readyState === WebSocket.OPEN) {
                socket.send(JSON.stringify({ type }));
            }
        };
        const keepAlive = setInterval(() => sendControl('KeepAlive'), KEEP_ALIVE_INTERVAL);

        socket.on('message', (data, isBinary) => {
            if (isBinary) {
                return;
            }
            try {
                const message = JSON.parse(data.toString());
                const alternative = message.type === 'Results' ? message.channel?.alternatives?.[0] : undefined;
                if (!alternative) {
                    return;
                }
                if (message.is_final) {
                    // anche senza testo: l'app sa che quell'audio è stato elaborato
                    handlers.onFinal(groupBySpeaker(alternative.words ?? []), message.start + message.duration);
                } else if (alternative.transcript) {
                    handlers.onPartial(alternative.transcript);
                }
            } catch (err) {
                console.error('Invalid Deepgram message', err);
            }
        });
        socket.on('error', err => {
            failure = err;
        });
        socket.on('close', code => {
            clearInterval(keepAlive);
            clearTimeout(finishTimer);
            handlers.onClose(finishing ? undefined : failure ?? new Error(`Deepgram closed the connection (${code})`));
        });

        return {
            send: audio => {
                if (!finishing && socket.readyState === WebSocket.OPEN) {
                    socket.send(audio);
                }
            },
            finish: () => {
                if (finishing) {
                    return;
                }
                finishing = true;
                sendControl('CloseStream');
                finishTimer = setTimeout(() => socket.terminate(), FINISH_TIMEOUT);
            },
            abort: () => {
                finishing = true;
                socket.terminate();
            }
        };
    }
}

export default new DeepgramProvider();
