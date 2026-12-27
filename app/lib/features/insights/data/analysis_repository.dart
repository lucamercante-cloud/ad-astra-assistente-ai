import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database.dart';
import '../domain/analysis.dart';

final analysisRepositoryProvider = Provider(
  (ref) => AnalysisRepository(ref.watch(databaseProvider)),
);

final analysisResultProvider = StreamProvider.autoDispose
    .family<Analysis?, int>(
      (ref, id) => ref.watch(analysisRepositoryProvider).watch(id),
    );

class AnalysisRepository {
  AnalysisRepository(this._db);

  final AppDatabase _db;

  /// Parte fittizia: segna che l'analisi è stata richiesta e non è finita.
  static const _marker = -1;

  Future<void> markRequested(int id) => savePart(id, _marker, const {});

  /// Conserva la risposta così com'è: se l'app si chiude si riparte da qui.
  Future<void> savePart(int id, int part, Map<String, dynamic> json) => _db
      .into(_db.analysisParts)
      .insertOnConflictUpdate(
        AnalysisPartsCompanion.insert(
          transcriptId: id,
          part: part,
          content: jsonEncode(json),
        ),
      );

  Future<Map<int, Map<String, dynamic>>> loadParts(int id) async {
    final rows =
        await (_db.select(_db.analysisParts)..where(
              (row) =>
                  row.transcriptId.equals(id) & row.part.equals(_marker).not(),
            ))
            .get();
    return {
      for (final row in rows)
        row.part: jsonDecode(row.content) as Map<String, dynamic>,
    };
  }

  Future<List<int>> findUnfinished() async {
    final query = _db.selectOnly(_db.analysisParts, distinct: true)
      ..addColumns([_db.analysisParts.transcriptId]);
    final rows = await query.get();
    return [for (final row in rows) row.read(_db.analysisParts.transcriptId)!];
  }

  Future<void> clearParts(int id) => (_db.delete(
    _db.analysisParts,
  )..where((row) => row.transcriptId.equals(id))).go();

  Future<void> saveResult(int id, Analysis analysis) =>
      _db.transaction(() async {
        await (_db.update(
          _db.transcripts,
        )..where((row) => row.id.equals(id))).write(
          TranscriptsCompanion(
            autoTitle: Value(analysis.title),
            category: Value(analysis.category),
            summary: Value(analysis.summary),
          ),
        );
        await (_db.delete(
          _db.analysisItems,
        )..where((row) => row.transcriptId.equals(id))).go();
        await _db.batch((batch) {
          batch.insertAll(_db.analysisItems, [
            for (final item in analysis.items)
              AnalysisItemsCompanion.insert(
                transcriptId: id,
                kind: item.kind,
                content: item.text,
                assignee: Value(item.assignee),
                date: Value(item.date),
                time: Value(item.time),
              ),
          ]);
        });
        await clearParts(id);
      });

  Future<void> setDone(int itemId, bool done) =>
      _updateItem(itemId, AnalysisItemsCompanion(done: Value(done)));

  Future<void> setInCalendar(int itemId) => _updateItem(
    itemId,
    const AnalysisItemsCompanion(inCalendar: Value(true)),
  );

  /// null finché la trascrizione non è stata analizzata.
  Stream<Analysis?> watch(int id) {
    final query =
        _db.select(_db.transcripts).join([
            leftOuterJoin(
              _db.analysisItems,
              _db.analysisItems.transcriptId.equalsExp(_db.transcripts.id),
            ),
          ])
          ..where(_db.transcripts.id.equals(id))
          ..orderBy([OrderingTerm.asc(_db.analysisItems.id)]);

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final transcript = rows.first.readTable(_db.transcripts);
      final summary = transcript.summary;
      if (summary == null) return null;
      return Analysis(
        title: transcript.autoTitle ?? '',
        category: transcript.category ?? '',
        summary: summary,
        items: [
          for (final row in rows)
            if (row.readTableOrNull(_db.analysisItems) case final item?)
              AnalysisItem(
                id: item.id,
                kind: item.kind,
                text: item.content,
                assignee: item.assignee,
                date: item.date,
                time: item.time,
                done: item.done,
                inCalendar: item.inCalendar,
              ),
        ],
      );
    });
  }

  Future<void> _updateItem(int itemId, AnalysisItemsCompanion values) =>
      (_db.update(
        _db.analysisItems,
      )..where((row) => row.id.equals(itemId))).write(values);
}
