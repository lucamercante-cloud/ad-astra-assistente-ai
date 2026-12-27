import bodyParser from "body-parser";
import { NextFunction, Request, Response } from "express";
import { InvalidImageError } from "../errors/invalid-image.error";

const JPEG_START = Buffer.from([0xff, 0xd8, 0xff]);

const checkJpeg = (req: Request, res: Response, next: NextFunction) => {
    const isJpeg = Buffer.isBuffer(req.body) && req.body.subarray(0, 3).equals(JPEG_START);
    next(isJpeg ? undefined : new InvalidImageError());
}

// l'app invia la foto già rimpicciolita, come corpo della richiesta
export const readImage = [bodyParser.raw({ type: 'image/jpeg', limit: '3mb' }), checkJpeg];
