import { Router } from "express";
import { readImage } from "../../utils/image-middleware";
import { validate } from "../../utils/validation-middleware";
import { identify } from "./plants.controller";
import { IdentifyPlantDto } from "./plants.dto";

const router = Router();

router.post('/', validate(IdentifyPlantDto, 'query'), readImage, identify);

export default router;
