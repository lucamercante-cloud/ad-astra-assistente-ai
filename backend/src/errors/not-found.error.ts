import { NextFunction, Request, Response } from 'express';

export class NotFoundError extends Error {
    constructor() {
        super('Entity not found');
        this.name = 'NotFound';
    }
}

export const NotFoundHandler = (err: Error, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof NotFoundError) {
        res.status(404);
        res.json({
            error: err.name,
            message: err.message
        })
    }
    else {
        next(err);
    }
}