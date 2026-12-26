import { NextFunction, Response } from "express";
import { TypedRequest } from "../../lib/typed-request.interface";
import usageSrv from "./usage.service";

export const list = async (req: TypedRequest, res: Response, next: NextFunction) => {
    try {
        const results = await usageSrv.list();
        res.json(results);
    } catch (err) {
        next(err);
    }
}
