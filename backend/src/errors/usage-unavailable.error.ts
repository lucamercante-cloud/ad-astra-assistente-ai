import { NextFunction, Request, Response } from 'express';

export class UsageUnavailableError extends Error {
    constructor() {
        super('Usage counter not available');
        this.name = 'UsageUnavailable';
    }
}

export const UsageUnavailableHandler = (err: Error, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof UsageUnavailableError) {
        res.status(503);
        res.json({
            error: err.name,
            message: err.message
        })
    }
    else {
        next(err);
    }
}
