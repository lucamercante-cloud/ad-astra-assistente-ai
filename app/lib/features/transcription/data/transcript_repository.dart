import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database.dart';
import '../domain/transcript.dart';

final transcriptRepositoryProvider = Provider(
  (ref) => TranscriptRepository(ref.watch(databaseProvider)),
);

/// StreamProvider: come FutureProvider, ma il valore si aggiorna da solo a ogni
/// modifica del database.
final transcriptListProvider =
    StreamProvider.autoDispose<List<TranscriptSummary>>(
      (ref) => ref.watch(transcriptRepositoryProvider).watchAll(),
    );

/// `family` crea un provider diverso per ogni id.
final transcriptProvider = StreamProvider.autoDispose.family<Transcript?, int>(
  (ref, id) => ref.watch(transcriptRepositoryProvider).watch(id),
);

class TranscriptRepository {
  TranscriptRepository(this._db);

  final AppDatabase _db;

  static const _photo = 'foto';

  Future<int> create({required String service, required DateTime startedAt}) =>
      _db
          .into(_db.transcripts)
          .insert(
            TranscriptsCompanion.insert(startedAt: startedAt, service: service),
          );

  /// Le foto stanno nella stessa tabella: archivio e analisi sono uguali.
  Future<int> createFromPhoto(
    String text,
    DateTime takenAt, {
    String? title,
    String? category,
  }) => _db.transaction(() async {
    final id = await create(service: _photo, startedAt: takenAt);
    await _update(
      id,
      TranscriptsCompanion(title: Value(title), category: Value(category)),
    );
    await addSegments(id, [
      TranscriptSegment(speaker: null, text: text, start: 0),
    ], duration: Duration.zero);
    return id;
  });

  /// Salva i testi appena arrivano: un'interruzione non li fa perdere.
  Future<void> addSegments(
    int id,
    List<TranscriptSegment> segments, {
    required Duration duration,
  }) => _db.transaction(() async {
    await _db.batch((batch) {
      batch.insertAll(_db.segments, [
        for (final segment in segments)
          SegmentsCompanion.insert(
            transcriptId: id,
            speaker: Value(segment.speaker),
            content: segment.text,
            startSeconds: segment.start,
          ),
      ]);
    });
    await setDuration(id, duration);
  });

  Future<void> setDuration(int id, Duration duration) => _update(
    id,
    TranscriptsCompanion(durationSeconds: Value(duration.inSeconds)),
  );

  Future<void> rename(int id, String title) {
    final trimmed = title.trim();
    return _update(
      id,
      TranscriptsCompanion(title: Value(trimmed.isEmpty ? null : trimmed)),
    );
  }

  Future<void> renameSpeaker(int id, int speaker, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      await (_db.delete(_db.speakerNames)..where(
            (row) => row.transcriptId.equals(id) & row.speaker.equals(speaker),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.speakerNames)
        .insertOnConflictUpdate(
          SpeakerNamesCompanion.insert(
            transcriptId: id,
            speaker: speaker,
            name: trimmed,
          ),
        );
  }

  Future<bool> hasText(int id) async {
    final query = _db.select(_db.segments)
      ..where((row) => row.transcriptId.equals(id))
      ..limit(1);
    return (await query.getSingleOrNull()) != null;
  }

  /// Testi e nomi si eliminano insieme (onDelete: cascade).
  Future<void> delete(int id) =>
      (_db.delete(_db.transcripts)..where((row) => row.id.equals(id))).go();

  Stream<List<TranscriptSummary>> watchAll() {
    final query = _db.select(_db.transcripts)
      ..orderBy([(row) => OrderingTerm.desc(row.startedAt)]);
    return query.watch().map((rows) => rows.map(_toSummary).toList());
  }

  Stream<Transcript?> watch(int id) {
    final names = _db.speakerNames;
    final query =
        _db.select(_db.transcripts).join([
            leftOuterJoin(
              _db.segments,
              _db.segments.transcriptId.equalsExp(_db.transcripts.id),
            ),
            leftOuterJoin(
              names,
              names.transcriptId.equalsExp(_db.transcripts.id) &
                  names.speaker.equalsExp(_db.segments.speaker),
            ),
          ])
          ..where(_db.transcripts.id.equals(id))
          ..orderBy([OrderingTerm.asc(_db.segments.id)]);

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final segments = <TranscriptSegment>[];
      final speakerNames = <int, String>{};
      for (final row in rows) {
        final segment = row.readTableOrNull(_db.segments);
        final name = row.readTableOrNull(names);
        if (segment != null) {
          segments.add(
            TranscriptSegment(
              speaker: segment.speaker,
              text: segment.content,
              start: segment.startSeconds,
            ),
          );
        }
        if (name != null) speakerNames[name.speaker] = name.name;
      }
      return Transcript(
        summary: _toSummary(rows.first.readTable(_db.transcripts)),
        segments: segments,
        speakerNames: speakerNames,
      );
    });
  }

  Future<void> _update(int id, TranscriptsCompanion values) => (_db.update(
    _db.transcripts,
  )..where((row) => row.id.equals(id))).write(values);

  TranscriptSummary _toSummary(TranscriptRow row) => TranscriptSummary(
    id: row.id,
    title: row.title ?? row.autoTitle,
    startedAt: row.startedAt,
    duration: Duration(seconds: row.durationSeconds),
    category: row.category,
    isPhoto: row.service == _photo,
    isAnalyzed: row.summary != null,
  );
}
