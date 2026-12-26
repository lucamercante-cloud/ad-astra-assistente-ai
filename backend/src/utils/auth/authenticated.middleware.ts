import { createHash, timingSafeEqual } from "crypto";
import { NextFunction, Request, Response } from "express";
import { UnauthorizedError } from "../../errors/unauthorized.error";

const hash = (value: string) => createHash('sha256').update(value).digest();

// separata dal middleware perché servirà anche all'apertura del WebSocket
export const isValidAuthorization = (header?: string): boolean => {
    const appToken = process.env.APP_TOKEN;
    if (!appToken || !header?.startsWith('Bearer ')) {
        return false;
    }
    const token = header.slice('Bearer '.length);
    // confronto a tempo costante: non rivela quanti caratteri sono corretti
    return timingSafeEqual(hash(token), hash(appToken));
}

export const isAuthenticated = (req: Request, res: Response, next: NextFunction) => {
    if (!isValidAuthorization(req.headers.authorization)) {
        next(new UnauthorizedError());
        return;
    }
    next();
}
