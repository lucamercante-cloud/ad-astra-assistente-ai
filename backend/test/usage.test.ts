import { after, before, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'crypto';
import mongoose from 'mongoose';
import { usageLimits } from '../src/api/usage/usage.limits';
import usageSrv from '../src/api/usage/usage.service';
import { UsageModel } from '../src/api/usage/usage.model';
import { UsageService } from '../src/api/usage/usage.entity';
import { UsageLimitError } from '../src/errors/usage-limit.error';
import { UsageUnavailableError } from '../src/errors/usage-unavailable.error';

// sempre MongoDB locale e un database temporaneo: MONGODB_URI non viene letta di proposito
const testUri = `mongodb://127.0.0.1:27017/ad-astra-test-${randomUUID()}`;
const now = new Date('2026-03-10T10:30:00Z');

const statusOf = async (service: UsageService, date = now) =>
    (await usageSrv.list(date)).find(status => status.service === service)!;

before(async () => {
    mongoose.set('bufferCommands', false);
    await mongoose.connect(testUri, { serverSelectionTimeoutMS: 5000 });
});

beforeEach(async () => {
    await UsageModel.deleteMany();
});

after(async () => {
    if (mongoose.connection.readyState !== 1) {
        await mongoose.connect(testUri);
    }
    await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
});

test('conta gli usi e calcola la percentuale', async () => {
    await usageSrv.reserve('plantnet', { requests: 1 }, now);
    await usageSrv.reserve('plantnet', { requests: 49 }, now);

    const status = await statusOf('plantnet');
    assert.equal(status.available, true);
    assert.equal(status.limits[0].used, 50);
    assert.equal(status.limits[0].percentage, 10);
    assert.equal(status.limits[0].renewsAt?.toISOString(), '2026-03-11T00:00:00.000Z');
});

test('arriva alla soglia esatta e poi blocca', async () => {
    await usageSrv.reserve('plantnet', { requests: 450 }, now);
    await assert.rejects(usageSrv.reserve('plantnet', { requests: 1 }, now), UsageLimitError);

    const status = await statusOf('plantnet');
    assert.equal(status.limits[0].used, 450);
    assert.equal(status.available, false);
});

test('richieste contemporanee non superano la soglia', async () => {
    // si parte senza documento, per provare anche la creazione contemporanea
    const results = await Promise.allSettled(
        Array.from({ length: 100 }, () => usageSrv.reserve('plantnet', { requests: 10 }, now))
    );
    const rejected = results.filter(result => result.status === 'rejected');

    assert.equal(results.length - rejected.length, 45);
    assert.ok(rejected.every(result => result.reason instanceof UsageLimitError));
    assert.equal((await statusOf('plantnet')).limits[0].used, 450);
});

test('se un limite è superato non aggiorna nemmeno gli altri', async () => {
    await usageSrv.reserve('groq-whisper', { requests: 1, audioSeconds: 1600 }, now);
    await assert.rejects(usageSrv.reserve('groq-whisper', { requests: 1, audioSeconds: 30 }, now), UsageLimitError);

    const { limits } = await statusOf('groq-whisper');
    assert.deepEqual(limits.map(limit => limit.used), [1, 1600, 1600]);
});

test('ogni limite si rinnova con il proprio periodo', async () => {
    await usageSrv.reserve('groq-whisper', { requests: 1, audioSeconds: 1600 }, now);

    const nextHour = new Date('2026-03-10T11:00:00Z');
    await usageSrv.reserve('groq-whisper', { requests: 1, audioSeconds: 100 }, nextHour);
    assert.deepEqual((await statusOf('groq-whisper', nextHour)).limits.map(limit => limit.used), [2, 100, 1700]);

    const nextDay = new Date('2026-03-11T00:00:00Z');
    assert.deepEqual((await statusOf('groq-whisper', nextDay)).limits.map(limit => limit.used), [0, 0, 0]);
});

test('il credito Deepgram non si rinnova', async () => {
    await usageSrv.reserve('deepgram', { microDollars: 180_000_000 }, now);
    const later = new Date('2030-01-01T00:00:00Z');

    await assert.rejects(usageSrv.reserve('deepgram', { microDollars: 1 }, later), UsageLimitError);
    assert.equal((await statusOf('deepgram', later)).limits[0].renewsAt, null);
});

test('il mese di Google cambia a mezzanotte del Pacifico, anche con ora legale', async () => {
    await usageSrv.reserve('vision', { requests: 900 }, new Date('2026-03-20T00:00:00Z'));

    const before = new Date('2026-04-01T06:59:59Z');
    await assert.rejects(usageSrv.reserve('vision', { requests: 1 }, before), UsageLimitError);
    assert.equal((await statusOf('vision', before)).limits[0].renewsAt?.toISOString(), '2026-04-01T07:00:00.000Z');

    await usageSrv.reserve('vision', { requests: 1 }, new Date('2026-04-01T07:00:00Z'));

    const december = new Date('2026-12-31T12:00:00Z');
    assert.equal((await statusOf('vision', december)).limits[0].renewsAt?.toISOString(), '2027-01-01T08:00:00.000Z');
});

test('blocca i servizi non configurati e le quantità non valide', async () => {
    const configured = usageLimits.plantnet;
    usageLimits.plantnet = [];
    try {
        await assert.rejects(usageSrv.reserve('plantnet', { requests: 1 }, now), UsageLimitError);
    } finally {
        usageLimits.plantnet = configured;
    }
    for (const requests of [undefined, 0, -1, 1.5, NaN]) {
        await assert.rejects(usageSrv.reserve('plantnet', { requests }, now), /Invalid requests amount/);
    }
});

test('senza database la prenotazione viene rifiutata', async () => {
    await mongoose.disconnect();
    try {
        await assert.rejects(usageSrv.reserve('plantnet', { requests: 1 }, now), UsageUnavailableError);
    } finally {
        await mongoose.connect(testUri);
    }
});
