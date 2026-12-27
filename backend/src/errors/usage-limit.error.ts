import { NextFunction, Request, Response } from 'express';

export class UsageLimitError extends Error {
    // retryAfter: secondi dopo i quali riprovare; manca se la quota non si rinnova
    constructor(service: string, public readonly retryAfter?: number) {
        super(`Usage limit reached for ${service}`);
        this.name = 'UsageLimit';
    }
}

export const UsageLimitHandler = (err: Error, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof UsageLimitError) {
        res.status(429);
        if (err.retryAfter !== undefined) {
            res.set('Retry-After', String(err.retryAfter));
        }
        res.json({
            error: err.name,
            message: err.message
        })
    }
    else {
        next(err);
    }
}
