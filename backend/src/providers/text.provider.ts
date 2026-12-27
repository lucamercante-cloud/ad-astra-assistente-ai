import { UsageService } from "../api/usage/usage.entity";

export type TextRequest = {
    instructions: string;
    text: string;
    // JSON Schema della risposta: il modello è obbligato a rispettarlo
    schema: object;
    maxAnswerTokens: number;
}

// interfaccia comune: per cambiare servizio si scrive un altro provider
export interface TextProvider {
    readonly usageService: UsageService;
    // stima per eccesso dei token che la richiesta può consumare
    estimateTokens(request: TextRequest): number;
    generate<T>(request: TextRequest): Promise<T>;
}
