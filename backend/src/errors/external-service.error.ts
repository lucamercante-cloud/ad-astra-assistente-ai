import { NextFunction, Request, Response } from 'express';

export class ExternalServiceError extends Error {
    constructor(service: string) {
        super(`${service} is not available`);
        this.name = 'ExternalService';
    }
}

export const ExternalServiceHandler = (err: Error, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof ExternalServiceError) {
        res.status(502);
        res.json({
            error: err.name,
            message: err.message
        })
    }
    else {
        next(err);
    }
}
