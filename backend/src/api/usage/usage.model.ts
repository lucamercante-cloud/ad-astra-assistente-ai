import { model, Schema } from "mongoose";
import { Usage } from "./usage.entity";

export interface UsageDocument extends Omit<Usage, 'id'> {
    _id: string;
}

// un documento per servizio: così tutti i suoi limiti si aggiornano in una sola operazione atomica
const usageSchema = new Schema<UsageDocument>({
    _id: String,
    counters: { type: Schema.Types.Mixed, default: {} }
}, { minimize: false });

usageSchema.set('toJSON', {
    virtuals: true,
    transform: (_, ret: any) => {
        delete ret._id;
        delete ret.__v;
        return ret;
    }
});

export const UsageModel = model<UsageDocument>('Usage', usageSchema);
