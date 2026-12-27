import { analysisCategories } from "./analysis.entity";

const text = { type: 'string' };
const optional = { type: ['string', 'null'] };
const list = (items: object) => ({ type: 'array', items });
// Groq richiede che tutti i campi siano obbligatori: quelli facoltativi possono essere null
const object = (properties: Record<string, object>) => ({
    type: 'object',
    properties,
    required: Object.keys(properties),
    additionalProperties: false
});

const summary = {
    title: text,
    category: { type: 'string', enum: analysisCategories },
    summary: text,
    keyPoints: list(text)
};

export const summarySchema = object(summary);

export const analysisSchema = object({
    ...summary,
    tasks: list(object({ text, assignee: optional, date: optional, time: optional })),
    events: list(object({ text, date: optional, time: optional })),
    decisions: list(text)
});
