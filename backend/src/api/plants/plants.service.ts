import plantnetProvider, { PlantnetProvider } from "../../providers/plantnet.provider";
import usageSrv from "../usage/usage.service";
import { PlantOrgan } from "./plants.dto";
import { Plant } from "./plants.entity";

export class PlantsService {
    constructor(private readonly provider: PlantnetProvider = plantnetProvider) { }

    // la foto resta in memoria solo per la durata della richiesta
    async identify(image: Buffer, organ: PlantOrgan): Promise<Plant[]> {
        await usageSrv.reserve('plantnet', { requests: 1 });
        return this.provider.identify(image, organ);
    }
}

export default new PlantsService();
