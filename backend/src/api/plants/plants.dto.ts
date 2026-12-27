import { IsIn } from "class-validator";

export const plantOrgans = ['auto', 'leaf', 'flower', 'fruit', 'bark'] as const;
export type PlantOrgan = typeof plantOrgans[number];

export class IdentifyPlantDto {
    // parte della pianta nella foto; con "auto" la riconosce Pl@ntNet
    @IsIn(plantOrgans)
    organ: PlantOrgan;
}
