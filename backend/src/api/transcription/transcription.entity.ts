// una frase, o parte di frase, detta dalla stessa persona
export type TranscriptSegment = {
    speaker: number | null;
    text: string;
    start: number;  // secondi dall'inizio della sessione
}

export type TranscriptionServiceName = 'deepgram' | 'groq';

// 'auto': Deepgram e, se non è utilizzabile, Groq
export type TranscriptionChoice = 'auto' | TranscriptionServiceName;

export type TranscriptionEndReason = 'completed' | 'limit' | 'unavailable' | 'idle' | 'replaced';

// messaggi inviati all'app sul WebSocket
export type TranscriptionMessage =
    | { type: 'ready', service: TranscriptionServiceName }
    | { type: 'partial', text: string }                     // provvisorio, può ancora cambiare
    // definitivo, da salvare; end: secondi di audio già elaborati, che l'app può dimenticare
    | { type: 'final', segments: TranscriptSegment[], end: number }
    | { type: 'end', reason: TranscriptionEndReason };
