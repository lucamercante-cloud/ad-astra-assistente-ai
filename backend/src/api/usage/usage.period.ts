import { UsagePeriod } from "./usage.entity";

// data e ora "da orologio" nel fuso indicato, espresse come se fossero UTC
const toLocal = (date: Date, timeZone: string): Date => {
    const parts = new Intl.DateTimeFormat('en-US', {
        timeZone,
        hourCycle: 'h23',
        year: 'numeric', month: 'numeric', day: 'numeric',
        hour: 'numeric', minute: 'numeric', second: 'numeric'
    }).formatToParts(date);
    const get = (type: string) => Number(parts.find(part => part.type === type)!.value);
    return new Date(Date.UTC(get('year'), get('month') - 1, get('day'), get('hour'), get('minute'), get('second')));
}

// identifica il periodo in corso: quando cambia, il contatore riparte da zero
export const getPeriodKey = (period: UsagePeriod, now: Date, timeZone = 'UTC'): string => {
    const local = toLocal(now, timeZone).toISOString();
    switch (period) {
        case 'minute': return local.slice(0, 16);
        case 'hour': return local.slice(0, 13);
        case 'day': return local.slice(0, 10);
        case 'month': return local.slice(0, 7);
        case 'total': return 'total';
    }
}

export const getRenewalDate = (period: UsagePeriod, now: Date, timeZone = 'UTC'): Date | null => {
    if (period === 'total') {
        return null;
    }

    const next = toLocal(now, timeZone);
    if (period === 'minute') {
        next.setUTCMinutes(next.getUTCMinutes() + 1, 0, 0);
    } else if (period === 'hour') {
        next.setUTCHours(next.getUTCHours() + 1, 0, 0, 0);
    } else if (period === 'day') {
        next.setUTCHours(24, 0, 0, 0);
    } else {
        next.setUTCHours(0, 0, 0, 0);
        next.setUTCMonth(next.getUTCMonth() + 1, 1);
    }

    // da ora locale a UTC, con lo scarto del fuso in quel momento
    const offset = toLocal(next, timeZone).getTime() - next.getTime();
    return new Date(next.getTime() - offset);
}
