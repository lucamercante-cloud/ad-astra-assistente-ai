import { NextFunction, Response } from "express";
import { TypedRequest } from "../../lib/typed-request.interface";
import { AnalyzeDto, MergeDto } from "./analysis.dto";
import analysisSrv from "./analysis.service";

export const analyze = async (req: TypedRequest<AnalyzeDto>, res: Response, next: NextFunction) => {
    try {
        const { text, recordedOn } = req.body;
        const analysis = await analysisSrv.analyze(text, recordedOn);
        res.json(analysis);
    } catch (err) {
        next(err);
    }
}

export const merge = async (req: TypedRequest<MergeDto>, res: Response, next: NextFunction) => {
    try {
        const { summaries } = req.body;
        const summary = await analysisSrv.merge(summaries);
        res.json(summary);
    } catch (err) {
        next(err);
    }
}
