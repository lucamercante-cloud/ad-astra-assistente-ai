export const analysisCategories = ['Lavoro', 'Studio', 'Salute', 'Famiglia', 'Casa', 'Finanze', 'Altro'] as const;

export type AnalysisCategory = typeof analysisCategories[number];

export type AnalysisSummary = {
    title: string;
    category: AnalysisCategory;
    summary: string;
    keyPoints: string[];
}

export type AnalysisTask = {
    text: string;
    assignee: string | null;
    date: string | null;  // YYYY-MM-DD
    time: string | null;  // HH:MM
}

export type AnalysisEvent = {
    text: string;
    date: string | null;
    time: string | null;
}

export type Analysis = AnalysisSummary & {
    tasks: AnalysisTask[];
    events: AnalysisEvent[];
    decisions: string[];
}
