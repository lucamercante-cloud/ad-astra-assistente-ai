import { NextFunction, Request, Response } from 'express';

export class InvalidImageError extends Error {
    constructor() {
        super('Image must be a JPEG');
        this.name = 'InvalidImage';
    }
}

export const InvalidImageHandler = (err: Error, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof InvalidImageError) {
        res.status(400);
        res.json({
            error: err.name,
            message: err.message
        })
    }
    else {
        next(err);
    }
}
