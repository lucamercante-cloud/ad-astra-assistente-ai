import { PlantOrgan } from "../api/plants/plants.dto";
import { Plant } from "../api/plants/plants.entity";
import { ExternalServiceError } from "../errors/external-service.error";
import { UsageLimitError } from "../errors/usage-limit.error";

const REQUEST_TIMEOUT = 30_000;
const MAX_RESULTS = 3;
const MAX_NAMES = 4;

type PlantnetAnswer = {
    results: {
        score: number;
        species: {
            scientificNameWithoutAuthor: string;
            commonNames?: string[];
            family?: { scientificNameWithoutAuthor: string };
        };
    }[];
}

export class PlantnetProvider {
    constructor(private readonly url = 'https://my-api.plantnet.org/v2/identify/all') { }

    async identify(image: Buffer, organ: PlantOrgan): Promise<Plant[]> {
        if (!process.env.PLANTNET_API_KEY) {
            throw new Error('PLANTNET_API_KEY is not set');
        }

        const form = new FormData();
        form.append('organs', organ);
        form.append('images', new Blob([new Uint8Array(image)], { type: 'image/jpeg' }), 'foto.jpg');

        const params = new URLSearchParams({
            'api-key': process.env.PLANTNET_API_KEY,
            lang: 'it',
            'nb-results': String(MAX_RESULTS)
        });

        let res: Response;
        try {
            res = await fetch(`${this.url}?${params}`, {
                method: 'POST',
                body: form,
                signal: AbortSignal.timeout(REQUEST_TIMEOUT)
            });
        } catch (err: any) {
            // Pl@ntNet vuole la chiave nell'indirizzo: nei log solo il tipo di errore
            console.error(`Pl@ntNet request failed: ${err.name}`);
            throw new ExternalServiceError('plantnet');
        }

        // nessuna specie trovata, per esempio se nella foto non c'è una pianta
        if (res.status === 404) {
            return [];
        }
        if (res.status === 429) {
            throw new UsageLimitError('plantnet');
        }
        if (!res.ok) {
            console.error(`Pl@ntNet responded with ${res.status}`);
            throw new ExternalServiceError('plantnet');
        }

        try {
            const { results } = await res.json() as PlantnetAnswer;
            return results.slice(0, MAX_RESULTS).map(({ score, species }) => ({
                scientificName: species.scientificNameWithoutAuthor,
                commonNames: (species.commonNames ?? []).slice(0, MAX_NAMES),
                family: species.family?.scientificNameWithoutAuthor ?? '',
                score
            }));
        } catch {
            console.error('Invalid Pl@ntNet answer');
            throw new ExternalServiceError('plantnet');
        }
    }
}

export default new PlantnetProvider();
