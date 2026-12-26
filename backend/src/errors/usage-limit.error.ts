import { NextFunction, Request, Response } from 'express';

export class UsageLimitError extends Error {
    constructor(service: string) {
        super(`Usage limit reached for ${service}`);
        this.name = 'UsageLimit';
    }
}

export const UsageLimitHandler = (err: Error, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof UsageLimitError) {
        res.status(429);
        res.json({
            error: err.name,
            message: err.message
        })
    }
    else {
        next(err);
    }
}
