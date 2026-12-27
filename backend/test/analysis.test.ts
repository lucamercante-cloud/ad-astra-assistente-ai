import 'reflect-metadata';
import { after, before, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'crypto';
import { createServer, Server } from 'http';
import { AddressInfo } from 'net';
import mongoose from 'mongoose';
import app from '../src/app';
import analysisSrv from '../src/api/analysis/analysis.service';
import { getPeriodKey, getRenewalDate } from '../src/api/usage/usage.period';
import { UsageModel } from '../src/api/usage/usage.model';
import usageSrv from '../src/api/usage/usage.service';
import { GroqTextProvider } from '../src/providers/groq-text.provider';

const testUri = `mongodb://127.0.0.1:27017/ad-astra-test-${randomUUID()}`;

let server: Server;
let groq: Server;
let url: string;

// finto Groq
let requests: any[];
let answer: { status: number, headers?: Record<string, string>, content?: string };

const result = {
    title: 'Consegna del progetto', category: 'Lavoro', summary: 'Riassunto.', keyPoints: ['Punto'],
    tasks: [
        { text: 'Preparare la relazione', assignee: 'Anna', date: '2026-12-30', time: '25:00' },
        { text: 'Chiamare', assignee: null, date: '2026-02-30', time: '10:00' }
    ],
    events: [{ text: 'Riunione', date: '2026-12-29', time: '15:00' }],
    decisions: []
};

const post = (path: string, body: object, token = 'token-di-prova') => fetch(url + path, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body)
});

const start = async (target: Server) => {
    await new Promise<void>(resolve => target.listen(0, '127.0.0.1', resolve));
    return `http://127.0.0.1:${(target.address() as AddressInfo).port}`;
};

before(async () => {
    process.env.APP_TOKEN = 'token-di-prova';
    process.env.GROQ_API_KEY = 'chiave-finta';
    await mongoose.connect(testUri, { serverSelectionTimeoutMS: 5000 });
    groq = createServer(async (req, res) => {
        let body = '';
        for await (const chunk of req) {
            body += chunk;
        }
        requests.push(JSON.parse(body));
        res.writeHead(answer.status, answer.headers);
        res.end(JSON.stringify({ choices: [{ message: { content: answer.content } }] }));
    });
    (analysisSrv as any).provider = new GroqTextProvider(await start(groq));
    server = createServer(app);
    url = await start(server);
});

beforeEach(async () => {
    requests = [];
    answer = { status: 200, content: JSON.stringify(result) };
    await UsageModel.deleteMany();
});

after(async () => {
    for (const target of [server, groq]) {
        target.closeAllConnections();
        target.close();
    }
    await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
});

test('analizza il testo, scarta le date impossibili e conta i token', async () => {
    const res = await post('/api/analysis', { text: 'Ci vediamo martedì alle 15.', recordedOn: '2026-12-27' });
    assert.equal(res.status, 200);
    const analysis = await res.json();
    assert.deepEqual(analysis.tasks[0], { text: 'Preparare la relazione', assignee: 'Anna', date: '2026-12-30', time: null });
    assert.deepEqual([analysis.tasks[1].date, analysis.tasks[1].time], [null, null]);
    assert.deepEqual(analysis.events, result.events);

    const [request] = requests;
    assert.equal(request.response_format.json_schema.strict, true);
    assert.match(request.messages[0].content, /domenica 2026-12-27 \(oggi\).*martedì 2026-12-29/);
    assert.equal(request.messages[1].content, 'Ci vediamo martedì alle 15.');

    const limits = (await usageSrv.list()).find(usage => usage.service === 'groq-text')!.limits;
    assert.equal(limits[0].used, 1);
    assert.ok(limits[2].used > 2200 && limits[2].used < 4000);
});

test('la parte più lunga ammessa sta nel limite al minuto, la seconda aspetta', async () => {
    const body = { text: 'a'.repeat(12000), recordedOn: '2026-12-27' };
    // le due richieste devono cadere nello stesso minuto
    const left = 60_000 - Date.now() % 60_000;
    if (left < 1500) {
        await new Promise(resolve => setTimeout(resolve, left + 50));
    }
    assert.equal((await post('/api/analysis', body)).status, 200);
    const second = await post('/api/analysis', body);
    assert.equal(second.status, 429);
    const retryAfter = Number(second.headers.get('retry-after'));
    assert.ok(retryAfter >= 1 && retryAfter <= 60);
    assert.equal(requests.length, 1);
});

test('unisce i riassunti', async () => {
    const res = await post('/api/analysis/merge', { summaries: ['Prima parte', 'Seconda parte'] });
    assert.equal(res.status, 200);
    assert.equal(requests[0].messages[1].content, 'Parte 1:\nPrima parte\n\nParte 2:\nSeconda parte');
});

test('rifiuta richieste non valide senza chiamare Groq', async () => {
    const recordedOn = '2026-12-27';
    for (const body of [{}, { text: '', recordedOn }, { text: 'a'.repeat(13001), recordedOn }, { text: 'a', recordedOn: '2026-02-30' }, { text: 'a', recordedOn: 'oggi' }]) {
        assert.equal((await post('/api/analysis', body)).status, 400, JSON.stringify(body).slice(0, 60));
    }
    assert.equal((await post('/api/analysis/merge', { summaries: ['una'] })).status, 400);
    assert.equal((await post('/api/analysis', { text: 'a', recordedOn }, 'sbagliato')).status, 401);
    assert.equal(requests.length, 0);
});

test('distingue limite di Groq, errore e risposta illeggibile', async () => {
    const body = { text: 'a', recordedOn: '2026-12-27' };
    answer = { status: 429, headers: { 'retry-after': '12' } };
    const limited = await post('/api/analysis', body);
    assert.deepEqual([limited.status, limited.headers.get('retry-after')], [429, '12']);

    for (const wrong of [{ status: 500 }, { status: 200, content: '{"title":' }]) {
        await UsageModel.deleteMany();
        answer = wrong;
        const res = await post('/api/analysis', body);
        assert.equal(res.status, 502);
        assert.equal((await res.json()).error, 'ExternalService');
    }
});

test('il limite al minuto si rinnova al minuto successivo', () => {
    const now = new Date('2026-12-31T23:59:20Z');
    assert.equal(getPeriodKey('minute', now), '2026-12-31T23:59');
    assert.equal(getRenewalDate('minute', now)!.toISOString(), '2027-01-01T00:00:00.000Z');
});
