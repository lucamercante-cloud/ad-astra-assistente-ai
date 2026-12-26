import { Request, Response, NextFunction } from "express";

export const genericErrorHandler = (err: Error & { status?: number }, req: Request, res: Response, next: NextFunction) => {
    // errori di body-parser: JSON non valido o richiesta troppo grande
    if (err.status && err.status >= 400 && err.status < 500) {
        res.status(err.status);
        res.json({
            error: 'BadRequest',
            message: 'Invalid request'
        });
        return;
    }

    // il dettaglio resta nei log, al client va un messaggio generico
    console.error(err);
    res.status(500);
    res.json({
        error: 'InternalServerError',
        message: 'Internal server error'
    });
}
