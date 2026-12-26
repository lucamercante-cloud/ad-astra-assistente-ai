// una frase, o parte di frase, detta dalla stessa persona
export type TranscriptSegment = {
    speaker: number | null;
    text: string;
    start: number;  // secondi dall'inizio della sessione
}

export type TranscriptionEndReason = 'completed' | 'limit' | 'unavailable' | 'idle' | 'replaced';

// messaggi inviati all'app sul WebSocket
export type TranscriptionMessage =
    | { type: 'ready' }
    | { type: 'partial', text: string }                     // provvisorio, può ancora cambiare
    | { type: 'final', segments: TranscriptSegment[] }      // definitivo, da salvare
    | { type: 'end', reason: TranscriptionEndReason };
