export type Plant = {
    scientificName: string;
    commonNames: string[];
    family: string;
    // probabilità da 0 a 1
    score: number;
}
