import { after, before, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'crypto';
import { createServer, IncomingMessage, Server } from 'http';
import { AddressInfo } from 'net';
import mongoose from 'mongoose';
import WebSocket, { WebSocketServer } from 'ws';
import app from '../src/app';
import { attachTranscriptionGateway } from '../src/api/transcription/transcription.gateway';
import { TranscriptionService } from '../src/api/transcription/transcription.service';
import { UsageModel } from '../src/api/usage/usage.model';
import usageSrv from '../src/api/usage/usage.service';
import { findCut, GroqWhisperProvider } from '../src/providers/groq-whisper.provider';
import { DeepgramProvider, groupBySpeaker } from '../src/providers/deepgram.provider';

const testUri = `mongodb://127.0.0.1:27017/ad-astra-test-${randomUUID()}`;
const SECOND = 32_000;

let server: Server;
let url: string;

// finto Deepgram: registra ciò che riceve e risponde come quello vero
let deepgram: WebSocketServer;
let deepgramServer: Server;
let received: { request?: IncomingMessage, bytes: number, connections: number, socket?: WebSocket };
let rejectWith: number | undefined;

// finto Groq: conserva la durata di ogni file ricevuto
let groq: Server;
let groqFiles: number[];
let groqStatus: number;

const results = (transcript: string, isFinal: boolean) => JSON.stringify({
    type: 'Results',
    is_final: isFinal,
    start: 0,
    duration: 25,
    channel: {
        alternatives: [{
            transcript,
            words: transcript.split(' ').map((word, i) => ({
                word, punctuated_word: word, start: i, speaker: i < 2 ? 0 : 1
            }))
        }]
    }
});

const connect = (token = 'token-di-prova', path = '/api/transcription/stream?service=deepgram') =>
    new WebSocket(url + path, { headers: { Authorization: `Bearer ${token}` } });

// raccoglie i messaggi e permette di aspettarne uno
const listen = (socket: WebSocket) => {
    const messages: any[] = [];
    const waiting: { type: string, resolve: (message: any) => void }[] = [];
    socket.on('message', data => {
        const message = JSON.parse(data.toString());
        messages.push(message);
        for (const item of waiting.filter(item => item.type === message.type)) {
            waiting.splice(waiting.indexOf(item), 1);
            item.resolve(message);
        }
    });
    socket.on('error', () => { });
    return {
        messages,
        next: (type: string) => {
            const found = messages.find(message => message.type === type);
            return found ? Promise.resolve(found) : new Promise<any>(resolve => waiting.push({ type, resolve }));
        }
    };
};

const usedBy = async (service: string) =>
    (await usageSrv.list()).find(usage => usage.service === service)!.limits[0].used;

const connectTo = (service: string) => connect(undefined, `/api/transcription/stream?service=${service}`);

// rumore al posto della voce: il silenzio non viene inviato a Groq
const speech = (seconds: number) => {
    const pcm = Buffer.alloc(seconds * SECOND);
    for (let i = 0; i < pcm.length; i += 2) {
        pcm.writeInt16LE(i % 4 ? 3000 : -3000, i);
    }
    return pcm;
};


const listenOn = (target: Server) => new Promise<number>(resolve =>
    target.listen(0, '127.0.0.1', () => resolve((target.address() as AddressInfo).port)));

before(async () => {
    process.env.APP_TOKEN = 'token-di-prova';
    process.env.DEEPGRAM_API_KEY = 'chiave-finta';
    process.env.GROQ_API_KEY = 'chiave-finta';
    await mongoose.connect(testUri, { serverSelectionTimeoutMS: 5000 });

    deepgramServer = createServer();
    deepgram = new WebSocketServer({ noServer: true });
    deepgramServer.on('upgrade', (req, socket, head) => {
        if (rejectWith) {
            socket.end(`HTTP/1.1 ${rejectWith} Rejected\r\nContent-Length: 0\r\n\r\n`);
            return;
        }
        deepgram.handleUpgrade(req, socket, head, ws => {
            received.request = req;
            received.connections++;
            received.socket = ws;
            ws.on('message', (data: Buffer, isBinary) => {
                if (isBinary) {
                    received.bytes += data.length;
                    ws.send(results('buongiorno a', false));
                } else if (JSON.parse(data.toString()).type === 'CloseStream') {
                    ws.send(results('buongiorno a tutti voi', true));
                    ws.close(1000);
                }
            });
        });
    });
    const port = await listenOn(deepgramServer);

    groq = createServer(async (req, res) => {
        const chunks: Buffer[] = [];
        for await (const chunk of req) {
            chunks.push(chunk);
        }
        const body = Buffer.concat(chunks);
        groqFiles.push(body.readUInt32LE(body.indexOf('WAVEfmt ') + 32) / SECOND);
        res.writeHead(groqStatus, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({
            segments: [
                { start: 1, end: 2, text: ' Prima frase.' },
                { start: 2, end: 3, text: ` Parte ${groqFiles.length}.` },
                { start: 500, end: 501, text: ' Grazie.' }  // inventata: lì non c'è audio
            ]
        }));
    });
    const groqPort = await listenOn(groq);

    server = createServer(app);
    attachTranscriptionGateway(server, new TranscriptionService({
        deepgram: new DeepgramProvider(`ws://127.0.0.1:${port}/v1/listen`),
        groq: new GroqWhisperProvider(`http://127.0.0.1:${groqPort}`)
    }));
    url = `ws://127.0.0.1:${await listenOn(server)}`;
});

beforeEach(async () => {
    received = { bytes: 0, connections: 0 };
    rejectWith = undefined;
    groqFiles = [];
    groqStatus = 200;
    await UsageModel.deleteMany();
});

after(async () => {
    deepgram.clients.forEach(client => client.terminate());
    deepgramServer.close();
    groq.closeAllConnections();
    groq.close();
    server.closeAllConnections();
    server.close();
    await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
});

test('unisce le parole consecutive della stessa persona', () => {
    const word = (text: string, speaker: number, start: number) => ({ word: text, punctuated_word: text, speaker, start });
    assert.deepEqual(groupBySpeaker([word('Ciao,', 0, 0), word('Anna.', 0, 1), word('Ciao!', 1, 2), word('Bene?', 0, 3)]), [
        { speaker: 0, text: 'Ciao, Anna.', start: 0 },
        { speaker: 1, text: 'Ciao!', start: 2 },
        { speaker: 0, text: 'Bene?', start: 3 }
    ]);
});

test('senza token o su un altro percorso la connessione è rifiutata', async () => {
    const statusOf = (socket: WebSocket) => new Promise(resolve => {
        socket.on('unexpected-response', (_, res) => resolve(res.statusCode));
        socket.on('error', () => { });
    });
    assert.equal(await statusOf(connect('sbagliato')), 401);
    assert.equal(await statusOf(connect('token-di-prova', '/api/altro')), 404);
    assert.equal(await statusOf(connectTo('altro')), 400);
    assert.equal(received.connections, 0);
});

test('inoltra l\'audio, restituisce i testi e conta i consumi', async () => {
    const socket = connect();
    const client = listen(socket);
    await client.next('ready');

    // 25 secondi di audio: 3 blocchi da 10
    for (let i = 0; i < 25; i++) {
        socket.send(Buffer.alloc(SECOND));
    }
    assert.equal((await client.next('partial')).text, 'buongiorno a');
    socket.send('{"type":"stop"}');

    assert.deepEqual((await client.next('final')).segments, [
        { speaker: 0, text: 'buongiorno a', start: 0 },
        { speaker: 1, text: 'tutti voi', start: 2 }
    ]);
    assert.equal((await client.next('end')).reason, 'completed');
    assert.equal(received.bytes, 25 * SECOND);
    assert.equal(await usedBy('deepgram'), 3 * 1617);
    assert.equal(await usedBy('render'), 3 * 352_000);

    const params = new URL(received.request!.url!, 'http://x').searchParams;
    assert.equal(params.get('language'), 'it');
    assert.equal(params.get('mip_opt_out'), 'true');
    assert.equal(received.request!.headers.authorization, 'Token chiave-finta');
});

test('con il credito esaurito non apre nemmeno Deepgram', async () => {
    await usageSrv.reserve('deepgram', { microDollars: 180_000_000 });
    const client = listen(connect());
    assert.equal((await client.next('end')).reason, 'limit');
    assert.equal(received.connections, 0);
});

test('se la soglia arriva a metà si ferma e conserva i testi', async () => {
    // resta spazio per due soli blocchi
    await usageSrv.reserve('deepgram', { microDollars: 180_000_000 - 2 * 1617 });
    const socket = connect();
    const client = listen(socket);
    await client.next('ready');
    for (let i = 0; i < 30; i++) {
        socket.send(Buffer.alloc(SECOND));
    }

    assert.equal((await client.next('end')).reason, 'limit');
    assert.equal(client.messages.filter(message => message.type === 'final').length, 1);
    assert.equal(received.bytes, 20 * SECOND);
});

test('se Deepgram rifiuta o cade, l\'app viene avvisata', async () => {
    rejectWith = 402;
    assert.equal((await listen(connect()).next('end')).reason, 'unavailable');

    rejectWith = undefined;
    const client = listen(connect());
    await client.next('ready');
    received.socket!.terminate();
    assert.equal((await client.next('end')).reason, 'unavailable');
});

test('una nuova registrazione chiude quella precedente', async () => {
    const first = listen(connect());
    await first.next('ready');
    const firstDeepgram = received.socket!;
    const closed = new Promise(resolve => firstDeepgram.on('close', resolve));

    const second = connect();
    const client = listen(second);
    await client.next('ready');
    assert.equal((await first.next('end')).reason, 'replaced');
    await closed;

    // anche se l'app sparisce senza avvisare, Deepgram si chiude
    const secondClosed = new Promise(resolve => received.socket!.on('close', resolve));
    second.terminate();
    await secondClosed;
});

test('Groq: divide l\'audio in parti, in ordine, e conta i consumi', async () => {
    const socket = connectTo('groq');
    const client = listen(socket);
    assert.equal((await client.next('ready')).service, 'groq');
    for (let i = 0; i < 100; i++) {
        socket.send(speech(1));
    }
    socket.send('{"type":"stop"}');
    assert.equal((await client.next('end')).reason, 'completed');

    const finals = client.messages.filter(message => message.type === 'final');
    assert.equal(groqFiles.length, 2);
    assert.ok(groqFiles[0] >= 75 && groqFiles[0] <= 80);
    assert.equal(Math.round(groqFiles[0] + groqFiles[1]), 100);
    assert.deepEqual(finals.map(final => final.segments), [
        [{ speaker: null, text: 'Prima frase. Parte 1.', start: 1 }],
        [{ speaker: null, text: 'Prima frase. Parte 2.', start: groqFiles[0] + 1 }]
    ]);
    assert.equal(finals[1].end, 100);

    const limits = (await usageSrv.list()).find(usage => usage.service === 'groq-whisper')!.limits;
    assert.deepEqual(limits.map(limit => limit.used), [2, 150, 150]);
    assert.equal(await usedBy('deepgram'), 0);
});

test('Groq: taglia nella pausa e non invia il silenzio', async () => {
    const audio = speech(80);
    audio.fill(0, 77 * SECOND, 78 * SECOND);
    const cut = findCut(audio) / SECOND;
    assert.ok(cut > 77 && cut < 78);

    const socket = connectTo('groq');
    const client = listen(socket);
    await client.next('ready');
    socket.send(Buffer.alloc(5 * SECOND));
    socket.send('{"type":"stop"}');
    assert.deepEqual((await client.next('final')).segments, []);
    await client.next('end');
    assert.equal(groqFiles.length, 0);
});

test('Groq: se risponde con un errore l\'app viene avvisata', async () => {
    groqStatus = 429;
    const socket = connectTo('groq');
    const client = listen(socket);
    await client.next('ready');
    socket.send(speech(5));
    socket.send('{"type":"stop"}');
    assert.equal((await client.next('end')).reason, 'unavailable');
});

test('automatico: Deepgram, poi Groq se il credito è finito o Deepgram rifiuta', async () => {
    const serviceOf = async () => (await listen(connectTo('auto')).next('ready')).service;
    assert.equal(await serviceOf(), 'deepgram');
    rejectWith = 402;
    assert.equal(await serviceOf(), 'groq');
    rejectWith = undefined;
    await usageSrv.reserve('deepgram', { microDollars: 180_000_000 - await usedBy('deepgram') });
    assert.equal(await serviceOf(), 'groq');
});
