import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/insights/domain/analysis.dart';

// Questo file è generato da Drift a partire dalle tabelle qui sotto:
// dopo ogni modifica eseguire `dart run build_runner build`.
part 'database.g.dart';

/// Ogni classe Table è come uno Schema di mongoose, ma per un database SQL.
@DataClassName('TranscriptRow')
class Transcripts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get durationSeconds => integer().withDefault(const Constant(0))();
  TextColumn get service => text()();

  // Riempiti dall'analisi. Il titolo scritto dall'utente resta in `title`.
  TextColumn get autoTitle => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get summary => text().nullable()();
}

@DataClassName('SegmentRow')
class Segments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transcriptId =>
      integer().references(Transcripts, #id, onDelete: KeyAction.cascade)();
  IntColumn get speaker => integer().nullable()();
  TextColumn get content => text()();
  RealColumn get startSeconds => real()();
}

@DataClassName('SpeakerNameRow')
class SpeakerNames extends Table {
  IntColumn get transcriptId =>
      integer().references(Transcripts, #id, onDelete: KeyAction.cascade)();
  IntColumn get speaker => integer()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {transcriptId, speaker};
}

/// Risposte già ricevute di un'analisi non ancora finita.
@DataClassName('AnalysisPartRow')
class AnalysisParts extends Table {
  IntColumn get transcriptId =>
      integer().references(Transcripts, #id, onDelete: KeyAction.cascade)();
  IntColumn get part => integer()();
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {transcriptId, part};
}

@DataClassName('AnalysisItemRow')
class AnalysisItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transcriptId =>
      integer().references(Transcripts, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<AnalysisItemKind>()();
  TextColumn get content => text()();
  TextColumn get assignee => text().nullable()();
  DateTimeColumn get date => dateTime().nullable()();
  TextColumn get time => text().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  BoolColumn get inCalendar => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(
  tables: [Transcripts, Segments, SpeakerNames, AnalysisParts, AnalysisItems],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ad_astra'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Aggiorna i dati già sul telefono, senza perdere le trascrizioni.
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(transcripts, transcripts.autoTitle);
        await migrator.addColumn(transcripts, transcripts.category);
        await migrator.addColumn(transcripts, transcripts.summary);
        await migrator.createTable(analysisParts);
        await migrator.createTable(analysisItems);
      }
    },
    // SQLite controlla i collegamenti tra tabelle solo se glielo si chiede.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
