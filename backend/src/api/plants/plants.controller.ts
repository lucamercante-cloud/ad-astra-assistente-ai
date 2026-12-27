import { NextFunction, Response } from "express";
import { TypedRequest } from "../../lib/typed-request.interface";
import { IdentifyPlantDto } from "./plants.dto";
import plantsSrv from "./plants.service";

export const identify = async (req: TypedRequest<Buffer, IdentifyPlantDto>, res: Response, next: NextFunction) => {
    try {
        const plants = await plantsSrv.identify(req.body, req.query.organ);
        res.json(plants);
    } catch (err) {
        next(err);
    }
}
