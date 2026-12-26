import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

@DriftDatabase(tables: [Transcripts, Segments, SpeakerNames])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ad_astra'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // SQLite controlla i collegamenti tra tabelle solo se glielo si chiede.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
