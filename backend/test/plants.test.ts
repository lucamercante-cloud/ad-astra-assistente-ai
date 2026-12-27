import 'reflect-metadata';
import { after, before, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'crypto';
import { createServer, Server } from 'http';
import { AddressInfo } from 'net';
import mongoose from 'mongoose';
import app from '../src/app';
import plantsSrv from '../src/api/plants/plants.service';
import { UsageModel } from '../src/api/usage/usage.model';
import usageSrv from '../src/api/usage/usage.service';
import { PlantnetProvider } from '../src/providers/plantnet.provider';

const testUri = `mongodb://127.0.0.1:27017/ad-astra-test-${randomUUID()}`;
const photo = Buffer.concat([Buffer.from([0xff, 0xd8, 0xff]), Buffer.alloc(1000, 7)]);

let server: Server;
let plantnet: Server;
let url: string;

// finto Pl@ntNet
let requests: { url: URL, body: string }[];
let answer: { status: number, body?: string };

const species = (name: string, score: number, commonNames?: string[]) => ({
    score,
    species: { scientificNameWithoutAuthor: name, commonNames, family: { scientificNameWithoutAuthor: 'Fagaceae' } }
});

const identify = (body: Buffer | string = photo, { organ = 'leaf', type = 'image/jpeg', token = 'token-di-prova' } = {}) =>
    fetch(`${url}/api/plants?organ=${organ}`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${token}`, 'Content-Type': type },
        body: typeof body === 'string' ? body : new Uint8Array(body)
    });

const start = async (target: Server) => {
    await new Promise<void>(resolve => target.listen(0, '127.0.0.1', resolve));
    return `http://127.0.0.1:${(target.address() as AddressInfo).port}`;
};

const usedRequests = async () => (await usageSrv.list()).find(usage => usage.service === 'plantnet')!.limits[0].used;

before(async () => {
    process.env.APP_TOKEN = 'token-di-prova';
    process.env.PLANTNET_API_KEY = 'chiave-finta';
    await mongoose.connect(testUri, { serverSelectionTimeoutMS: 5000 });
    plantnet = createServer(async (req, res) => {
        const chunks: Buffer[] = [];
        for await (const chunk of req) {
            chunks.push(chunk);
        }
        requests.push({ url: new URL(req.url!, 'http://localhost'), body: Buffer.concat(chunks).toString('latin1') });
        res.writeHead(answer.status);
        res.end(answer.body);
    });
    (plantsSrv as any).provider = new PlantnetProvider(await start(plantnet));
    server = createServer(app);
    url = await start(server);
});

beforeEach(async () => {
    requests = [];
    answer = {
        status: 200,
        body: JSON.stringify({ results: [species('Quercus robur', 0.87, ['Farnia', 'Quercia comune']), species('Quercus petraea', 0.05)] })
    };
    await UsageModel.deleteMany();
});

after(async () => {
    for (const target of [server, plantnet]) {
        target.closeAllConnections();
        target.close();
    }
    await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
});

test('inoltra la foto e restituisce le specie', async () => {
    const res = await identify();
    assert.equal(res.status, 200);
    assert.deepEqual(await res.json(), [
        { scientificName: 'Quercus robur', commonNames: ['Farnia', 'Quercia comune'], family: 'Fagaceae', score: 0.87 },
        { scientificName: 'Quercus petraea', commonNames: [], family: 'Fagaceae', score: 0.05 }
    ]);

    const [request] = requests;
    assert.equal(request.url.searchParams.get('lang'), 'it');
    assert.equal(request.url.searchParams.get('nb-results'), '3');
    assert.match(request.body, /name="organs"\r\n\r\nleaf\r\n/);
    assert.ok(request.body.includes(photo.toString('latin1')));
    assert.equal(await usedRequests(), 1);
});

test('senza specie riconosciute restituisce un elenco vuoto', async () => {
    answer = { status: 404, body: '{"message":"Species Not Found"}' };
    const res = await identify();
    assert.equal(res.status, 200);
    assert.deepEqual(await res.json(), []);
});

test('rifiuta richieste non valide senza consumare la quota', async () => {
    assert.equal((await identify(photo, { organ: 'radice' })).status, 400);
    assert.equal((await identify(Buffer.from('non è una foto'))).status, 400);
    assert.equal((await identify('{}', { type: 'application/json' })).status, 400);
    assert.equal((await identify(Buffer.concat([photo, Buffer.alloc(3 * 1024 * 1024)]))).status, 413);
    assert.equal((await identify(photo, { token: 'sbagliato' })).status, 401);
    assert.equal(requests.length, 0);
    assert.equal(await usedRequests(), 0);
});

test('distingue limite, errore e risposta illeggibile, senza mostrare la chiave', async (t) => {
    const log = t.mock.method(console, 'error', () => { });
    for (const [status, body, expected] of [[429, '', 429], [401, '', 502], [500, '', 502], [200, '<html>', 502], [200, '{}', 502]] as const) {
        answer = { status, body };
        assert.equal((await identify()).status, expected, `${status} ${body}`);
    }

    const working = (plantsSrv as any).provider;
    (plantsSrv as any).provider = new PlantnetProvider('http://127.0.0.1:1');
    assert.equal((await identify()).status, 502);
    (plantsSrv as any).provider = working;
    assert.ok(!JSON.stringify(log.mock.calls.map(call => call.arguments.map(String))).includes('chiave-finta'));
});

test('alla soglia giornaliera si ferma prima di chiamare Pl@ntNet', async () => {
    await usageSrv.reserve('plantnet', { requests: 450 });
    const res = await identify();
    assert.equal(res.status, 429);
    assert.ok(Number(res.headers.get('retry-after')) > 0);
    assert.equal(requests.length, 0);
});
