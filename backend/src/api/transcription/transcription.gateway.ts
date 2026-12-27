import { IncomingMessage, Server } from "http";
import { Duplex } from "stream";
import { RawData, WebSocket, WebSocketServer } from "ws";
import { isValidAuthorization } from "../../utils/auth/authenticated.middleware";
import { TranscriptionChoice } from "./transcription.entity";
import transcriptionSrv, { TranscriptionService } from "./transcription.service";

const STREAM_PATH = '/api/transcription/stream';
const CHOICES: TranscriptionChoice[] = ['auto', 'deepgram', 'groq'];
const PING_INTERVAL = 20_000;

const reject = (socket: Duplex, status: string) => {
    socket.end(`HTTP/1.1 ${status}\r\nConnection: close\r\nContent-Length: 0\r\n\r\n`);
}

const handleConnection = (socket: WebSocket, service: TranscriptionService, choice: TranscriptionChoice) => {
    const session = service.open(choice, message => {
        if (socket.readyState !== WebSocket.OPEN) {
            return;
        }
        socket.send(JSON.stringify(message));
        if (message.type === 'end') {
            socket.close(1000);
        }
    });

    // se il telefono perde la rete la connessione può restare aperta a vuoto
    let alive = true;
    const ping = setInterval(() => {
        if (!alive) {
            socket.terminate();
            return;
        }
        alive = false;
        socket.ping();
    }, PING_INTERVAL);

    socket.on('pong', () => {
        alive = true;
    });
    socket.on('message', (data: RawData, isBinary: boolean) => {
        alive = true;
        if (isBinary) {
            session.sendAudio(data as Buffer);
        } else if (data.toString() === '{"type":"stop"}') {
            session.stop();
        }
    });
    socket.on('error', err => console.error(err));
    socket.on('close', () => {
        clearInterval(ping);
        session.abort();
    });

    session.start();
}

// il WebSocket non passa da express: percorso e token si controllano qui
export const attachTranscriptionGateway = (server: Server, service: TranscriptionService = transcriptionSrv) => {
    const wss = new WebSocketServer({ noServer: true, maxPayload: 256 * 1024 });

    server.on('upgrade', (req: IncomingMessage, socket: Duplex, head: Buffer) => {
        socket.on('error', err => console.error(err));

        if (!isValidAuthorization(req.headers.authorization)) {
            reject(socket, '401 Unauthorized');
            return;
        }
        const [path, query] = (req.url ?? '').split('?');
        if (path !== STREAM_PATH) {
            reject(socket, '404 Not Found');
            return;
        }
        const choice = (new URLSearchParams(query).get('service') ?? 'auto') as TranscriptionChoice;
        if (!CHOICES.includes(choice)) {
            reject(socket, '400 Bad Request');
            return;
        }
        wss.handleUpgrade(req, socket, head, ws => handleConnection(ws, service, choice));
    });
}
