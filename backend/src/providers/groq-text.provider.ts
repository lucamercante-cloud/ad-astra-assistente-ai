import { ExternalServiceError } from "../errors/external-service.error";
import { UsageLimitError } from "../errors/usage-limit.error";
import { TextProvider, TextRequest } from "./text.provider";

const MODEL = 'openai/gpt-oss-120b';
const REQUEST_TIMEOUT = 60_000;

// in italiano un token vale in media più di 3 caratteri
const CHARS_PER_TOKEN = 3;
const FIXED_TOKENS = 100;

export class GroqTextProvider implements TextProvider {
    readonly usageService = 'groq-text';

    constructor(private readonly url = 'https://api.groq.com/openai/v1/chat/completions') { }

    estimateTokens({ instructions, text, schema, maxAnswerTokens }: TextRequest): number {
        const chars = instructions.length + text.length + JSON.stringify(schema).length;
        return Math.ceil(chars / CHARS_PER_TOKEN) + FIXED_TOKENS + maxAnswerTokens;
    }

    async generate<T>({ instructions, text, schema, maxAnswerTokens }: TextRequest): Promise<T> {
        if (!process.env.GROQ_API_KEY) {
            throw new Error('GROQ_API_KEY is not set');
        }

        let res: Response;
        try {
            res = await fetch(this.url, {
                method: 'POST',
                headers: {
                    Authorization: `Bearer ${process.env.GROQ_API_KEY}`,
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    model: MODEL,
                    messages: [
                        { role: 'system', content: instructions },
                        { role: 'user', content: text }
                    ],
                    temperature: 0.2,
                    reasoning_effort: 'low',
                    include_reasoning: false,
                    max_completion_tokens: maxAnswerTokens,
                    response_format: {
                        type: 'json_schema',
                        json_schema: { name: 'risposta', strict: true, schema }
                    }
                }),
                signal: AbortSignal.timeout(REQUEST_TIMEOUT)
            });
        } catch (err) {
            console.error(err);
            throw new ExternalServiceError('groq-text');
        }

        if (res.status === 429) {
            throw new UsageLimitError('groq-text', Math.ceil(Number(res.headers.get('retry-after'))) || 60);
        }
        if (!res.ok) {
            // solo il codice: il messaggio di Groq può contenere parti della conversazione
            console.error(`Groq responded with ${res.status}`);
            throw new ExternalServiceError('groq-text');
        }

        try {
            const body = await res.json() as { choices: { message: { content: string } }[] };
            return JSON.parse(body.choices[0].message.content) as T;
        } catch {
            console.error('Invalid Groq answer');
            throw new ExternalServiceError('groq-text');
        }
    }
}

export default new GroqTextProvider();
