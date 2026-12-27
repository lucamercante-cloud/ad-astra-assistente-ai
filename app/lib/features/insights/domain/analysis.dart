/// Tipi di voce trovati dall'analisi. Il nome si salva nel database.
enum AnalysisItemKind { point, task, event, decision }

class AnalysisItem {
  const AnalysisItem({
    this.id = 0,
    required this.kind,
    required this.text,
    this.assignee,
    this.date,
    this.time,
    this.done = false,
    this.inCalendar = false,
  });

  /// Zero finché la voce non è salvata.
  final int id;
  final AnalysisItemKind kind;
  final String text;
  final String? assignee;

  /// Giorno, senza ora.
  final DateTime? date;

  /// HH:MM, null se l'ora non è stata detta.
  final String? time;
  final bool done;
  final bool inCalendar;
}

class Analysis {
  const Analysis({
    required this.title,
    required this.category,
    required this.summary,
    required this.items,
  });

  /// Legge la risposta del backend. Senza cose da fare, appuntamenti e
  /// decisioni è quella che unisce i riassunti delle parti.
  factory Analysis.fromJson(Map<String, dynamic> json) {
    List<AnalysisItem> texts(String key, AnalysisItemKind kind) => [
      for (final text in json[key] as List? ?? const [])
        AnalysisItem(kind: kind, text: text as String),
    ];
    List<AnalysisItem> dated(String key, AnalysisItemKind kind) => [
      for (final item in json[key] as List? ?? const [])
        AnalysisItem(
          kind: kind,
          text: item['text'] as String,
          assignee: item['assignee'] as String?,
          date: DateTime.tryParse(item['date'] as String? ?? ''),
          time: item['time'] as String?,
        ),
    ];

    return Analysis(
      title: json['title'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      items: [
        ...texts('keyPoints', AnalysisItemKind.point),
        ...dated('tasks', AnalysisItemKind.task),
        ...dated('events', AnalysisItemKind.event),
        ...texts('decisions', AnalysisItemKind.decision),
      ],
    );
  }

  final String title;
  final String category;
  final String summary;
  final List<AnalysisItem> items;

  Iterable<AnalysisItem> ofKind(AnalysisItemKind kind) =>
      items.where((item) => item.kind == kind);

  /// Riassunto e punti principali, per la lettura ad alta voce.
  String get spokenText => [
    summary,
    for (final item in ofKind(AnalysisItemKind.point)) item.text,
  ].join('\n');

  /// Testo della parte da inviare per unire i riassunti.
  String get digest {
    final points = ofKind(AnalysisItemKind.point).map((item) => item.text);
    final text = [summary, ...points].join('\n');
    return text.length > 2000 ? text.substring(0, 2000) : text;
  }

  /// Riassunto da [merged], il resto dalle parti, senza voci ripetute.
  static Analysis join(Analysis merged, List<Analysis> parts) {
    final seen = <String>{};
    return Analysis(
      title: merged.title,
      category: merged.category,
      summary: merged.summary,
      items: [
        ...merged.items,
        for (final item in parts.expand((part) => part.items))
          if (item.kind != AnalysisItemKind.point &&
              seen.add('${item.kind} ${item.text.toLowerCase()} ${item.date}'))
            item,
      ],
    );
  }
}
