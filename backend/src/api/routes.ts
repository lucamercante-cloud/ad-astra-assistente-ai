import { Router } from "express";
import usageRouter from "./usage/usage.router";

const router = Router();

router.use('/usage', usageRouter);

export default router;
