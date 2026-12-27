import { UsageLimitError } from "../../errors/usage-limit.error";
import { UsageUnavailableError } from "../../errors/usage-unavailable.error";
import { UsageAmounts, UsageCounter, UsageLimit, UsageService, UsageStatus } from "./usage.entity";
import { usageLimits } from "./usage.limits";
import { UsageModel } from "./usage.model";
import { getPeriodKey, getRenewalDate } from "./usage.period";

export class UsagesService {
    // Prenota l'uso PRIMA di chiamare il servizio esterno. La prenotazione non si
    // annulla se la chiamata fallisce: meglio contare in più che superare la quota.
    async reserve(service: UsageService, amounts: UsageAmounts, now = new Date()): Promise<void> {
        const limits = usageLimits[service];
        if (limits.length === 0) {
            throw new UsageLimitError(service);
        }

        const conditions: object[] = [];
        const counters: Record<string, object> = {};

        for (const limit of limits) {
            const amount = amounts[limit.unit];
            if (!Number.isSafeInteger(amount) || amount! <= 0) {
                throw new Error(`Invalid ${limit.unit} amount for ${service}`);
            }

            const key = this.getCounterKey(limit);
            const period = getPeriodKey(limit.period, now, limit.timeZone);
            // valore usato nel periodo in corso, zero se il contatore è di un periodo passato
            const used = {
                $cond: [
                    { $eq: [`$counters.${key}.period`, period] },
                    `$counters.${key}.used`,
                    0
                ]
            };

            conditions.push({ $lte: [{ $add: [used, amount] }, limit.threshold] });
            counters[`counters.${key}`] = { period, used: { $add: [used, amount] } };
        }

        const updated = await this.query(async () => {
            await this.ensureExists(service);
            // controllo e aggiornamento insieme: due richieste contemporanee non superano la soglia
            return UsageModel.findOneAndUpdate(
                { _id: service, $expr: { $and: conditions } },
                [{ $set: counters }],
                { updatePipeline: true }
            );
        });

        if (!updated) {
            throw new UsageLimitError(service, await this.getRetryAfter(service, amounts, now));
        }
    }

    // secondi fino al rinnovo di tutti i limiti che bloccano la richiesta
    private async getRetryAfter(service: UsageService, amounts: UsageAmounts, now: Date): Promise<number | undefined> {
        const usage = await this.query(() => UsageModel.findById(service).exec());
        const renewals = usageLimits[service]
            .filter(limit => {
                const used = this.getUsed(limit, usage?.counters?.[this.getCounterKey(limit)], now);
                return used + amounts[limit.unit]! > limit.threshold;
            })
            .map(limit => getRenewalDate(limit.period, now, limit.timeZone));

        if (renewals.includes(null)) {
            return undefined;
        }
        const seconds = renewals.map(date => Math.ceil((date!.getTime() - now.getTime()) / 1000));
        return Math.max(1, ...seconds);
    }

    async list(now = new Date()): Promise<UsageStatus[]> {
        const usages = await this.query(() => UsageModel.find().exec());

        return (Object.keys(usageLimits) as UsageService[]).map(service => {
            const counters = usages.find(usage => usage._id === service)?.counters ?? {};
            const limits = usageLimits[service].map(limit => {
                const used = this.getUsed(limit, counters[this.getCounterKey(limit)], now);
                return {
                    unit: limit.unit,
                    period: limit.period,
                    used,
                    quota: limit.quota,
                    threshold: limit.threshold,
                    percentage: Math.round(used / limit.quota * 1000) / 10,
                    renewsAt: getRenewalDate(limit.period, now, limit.timeZone)
                };
            });

            return {
                service,
                available: limits.length > 0 && limits.every(limit => limit.used < limit.threshold),
                limits
            };
        });
    }

    private getCounterKey(limit: UsageLimit): string {
        return `${limit.unit}_${limit.period}`;
    }

    private getUsed(limit: UsageLimit, counter: UsageCounter | undefined, now: Date): number {
        const period = getPeriodKey(limit.period, now, limit.timeZone);
        return counter?.period === period ? counter.used : 0;
    }

    private async ensureExists(service: UsageService): Promise<void> {
        try {
            await UsageModel.updateOne({ _id: service }, { $setOnInsert: { counters: {} } }, { upsert: true });
        } catch (err: any) {
            // 11000: un'altra richiesta ha creato il documento nello stesso momento
            if (err.code !== 11000) {
                throw err;
            }
        }
    }

    // se il database non risponde si blocca tutto: senza contatore si rischierebbe un addebito
    private async query<T>(operation: () => Promise<T>): Promise<T> {
        try {
            return await operation();
        } catch (err) {
            console.error(err);
            throw new UsageUnavailableError();
        }
    }
}

export default new UsagesService();
