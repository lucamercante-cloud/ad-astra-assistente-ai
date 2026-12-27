import { Router } from "express";
import analysisRouter from "./analysis/analysis.router";
import usageRouter from "./usage/usage.router";

const router = Router();

router.use('/analysis', analysisRouter);
router.use('/usage', usageRouter);

export default router;
