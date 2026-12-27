import { Router } from "express";
import { validate } from "../../utils/validation-middleware";
import { analyze, merge } from "./analysis.controller";
import { AnalyzeDto, MergeDto } from "./analysis.dto";

const router = Router();

router.post('/', validate(AnalyzeDto, 'body'), analyze);
router.post('/merge', validate(MergeDto, 'body'), merge);

export default router;
