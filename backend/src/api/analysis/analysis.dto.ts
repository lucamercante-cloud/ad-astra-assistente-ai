import { ArrayMaxSize, ArrayMinSize, IsArray, IsISO8601, IsString, Length } from "class-validator";

export class AnalyzeDto {
    @IsString()
    @Length(1, 13000)
    text: string;

    // giorno della registrazione, serve per capire "domani" o "venerdì"
    @IsISO8601({ strict: true })
    @Length(10, 10)
    recordedOn: string;
}

export class MergeDto {
    @IsArray()
    @ArrayMinSize(2)
    @ArrayMaxSize(30)
    @IsString({ each: true })
    @Length(1, 2000, { each: true })
    summaries: string[];
}
