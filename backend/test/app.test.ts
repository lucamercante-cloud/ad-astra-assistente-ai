import 'reflect-metadata';
import { after, before, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer, Server } from 'http';
import { AddressInfo } from 'net';
import mongoose from 'mongoose';
import app from '../src/app';

// qui il database non viene mai collegato: serve anche a provare il blocco
mongoose.set('bufferCommands', false);

let server: Server;
let url: string;

const get = (path: string, authorization?: string) =>
    fetch(url + path, { headers: authorization ? { authorization } : {} });

before(async () => {
    server = createServer(app);
    await new Promise<void>(resolve => server.listen(0, '127.0.0.1', resolve));
    url = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

after(() => {
    server.closeAllConnections();
    server.close();
});

beforeEach(() => {
    process.env.APP_TOKEN = 'token-di-prova';
});

test('/health risponde senza token', async () => {
    const res = await get('/health');
    assert.equal(res.status, 200);
    assert.deepEqual(await res.json(), { status: 'ok' });
});

test('/api rifiuta token mancante, errato o senza Bearer', async () => {
    for (const header of [undefined, 'Bearer sbagliato', 'Bearer ', 'token-di-prova']) {
        const res = await get('/api/usage', header);
        assert.equal(res.status, 401, `header: ${header}`);
        assert.equal((await res.json()).error, 'Unauthorized');
    }
});

test('senza APP_TOKEN rifiuta tutto', async () => {
    delete process.env.APP_TOKEN;
    for (const header of ['Bearer token-di-prova', 'Bearer ', 'Bearer undefined']) {
        assert.equal((await get('/api/usage', header)).status, 401);
    }
});

test('con il token corretto ma senza database risponde 503', async () => {
    const res = await get('/api/usage', 'Bearer token-di-prova');
    assert.equal(res.status, 503);
    assert.equal((await res.json()).error, 'UsageUnavailable');
});

test('rotta inesistente e JSON non valido', async () => {
    assert.equal((await get('/api/altro', 'Bearer token-di-prova')).status, 404);

    const res = await fetch(url + '/api/usage', {
        method: 'POST',
        headers: { authorization: 'Bearer token-di-prova', 'content-type': 'application/json' },
        body: '{non valido'
    });
    assert.equal(res.status, 400);
});
