import { Router } from "express";
import { list } from "./usage.controller";

const router = Router();

router.get('/', list);

export default router;
