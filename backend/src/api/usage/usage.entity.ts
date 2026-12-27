export type UsageService = 'deepgram' | 'groq-text' | 'groq-whisper' | 'plantnet' | 'vision' | 'render';

export type UsageUnit = 'requests' | 'audioSeconds' | 'microDollars' | 'bytes' | 'tokens';

export type UsagePeriod = 'minute' | 'hour' | 'day' | 'month' | 'total';

// quanto consuma una chiamata, per ogni unità contata dal servizio
export type UsageAmounts = Partial<Record<UsageUnit, number>>;

export type UsageLimit = {
    unit: UsageUnit;
    period: UsagePeriod;
    quota: number;      // quota gratuita del servizio
    threshold: number;  // soglia oltre la quale il backend blocca
    timeZone?: string;  // fuso in cui si rinnova la quota, UTC se manca
}

export type UsageCounter = {
    period: string;
    used: number;
}

export type Usage = {
    id: UsageService;
    counters: Record<string, UsageCounter>;
}

export type UsageLimitStatus = {
    unit: UsageUnit;
    period: UsagePeriod;
    used: number;
    quota: number;
    threshold: number;
    percentage: number;
    renewsAt: Date | null;
}

export type UsageStatus = {
    service: UsageService;
    available: boolean;
    limits: UsageLimitStatus[];
}
