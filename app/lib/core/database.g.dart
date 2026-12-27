// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TranscriptsTable extends Transcripts
    with TableInfo<$TranscriptsTable, TranscriptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranscriptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta(
    'service',
  );
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autoTitleMeta = const VerificationMeta(
    'autoTitle',
  );
  @override
  late final GeneratedColumn<String> autoTitle = GeneratedColumn<String>(
    'auto_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startedAt,
    durationSeconds,
    service,
    autoTitle,
    category,
    summary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transcripts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranscriptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('auto_title')) {
      context.handle(
        _autoTitleMeta,
        autoTitle.isAcceptableOrUnknown(data['auto_title']!, _autoTitleMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TranscriptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranscriptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      service: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      autoTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_title'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
    );
  }

  @override
  $TranscriptsTable createAlias(String alias) {
    return $TranscriptsTable(attachedDatabase, alias);
  }
}

class TranscriptRow extends DataClass implements Insertable<TranscriptRow> {
  final int id;
  final String? title;
  final DateTime startedAt;
  final int durationSeconds;
  final String service;
  final String? autoTitle;
  final String? category;
  final String? summary;
  const TranscriptRow({
    required this.id,
    this.title,
    required this.startedAt,
    required this.durationSeconds,
    required this.service,
    this.autoTitle,
    this.category,
    this.summary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['service'] = Variable<String>(service);
    if (!nullToAbsent || autoTitle != null) {
      map['auto_title'] = Variable<String>(autoTitle);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    return map;
  }

  TranscriptsCompanion toCompanion(bool nullToAbsent) {
    return TranscriptsCompanion(
      id: Value(id),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      startedAt: Value(startedAt),
      durationSeconds: Value(durationSeconds),
      service: Value(service),
      autoTitle: autoTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(autoTitle),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
    );
  }

  factory TranscriptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranscriptRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String?>(json['title']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      service: serializer.fromJson<String>(json['service']),
      autoTitle: serializer.fromJson<String?>(json['autoTitle']),
      category: serializer.fromJson<String?>(json['category']),
      summary: serializer.fromJson<String?>(json['summary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String?>(title),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'service': serializer.toJson<String>(service),
      'autoTitle': serializer.toJson<String?>(autoTitle),
      'category': serializer.toJson<String?>(category),
      'summary': serializer.toJson<String?>(summary),
    };
  }

  TranscriptRow copyWith({
    int? id,
    Value<String?> title = const Value.absent(),
    DateTime? startedAt,
    int? durationSeconds,
    String? service,
    Value<String?> autoTitle = const Value.absent(),
    Value<String?> category = const Value.absent(),
    Value<String?> summary = const Value.absent(),
  }) => TranscriptRow(
    id: id ?? this.id,
    title: title.present ? title.value : this.title,
    startedAt: startedAt ?? this.startedAt,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    service: service ?? this.service,
    autoTitle: autoTitle.present ? autoTitle.value : this.autoTitle,
    category: category.present ? category.value : this.category,
    summary: summary.present ? summary.value : this.summary,
  );
  TranscriptRow copyWithCompanion(TranscriptsCompanion data) {
    return TranscriptRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      service: data.service.present ? data.service.value : this.service,
      autoTitle: data.autoTitle.present ? data.autoTitle.value : this.autoTitle,
      category: data.category.present ? data.category.value : this.category,
      summary: data.summary.present ? data.summary.value : this.summary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranscriptRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('service: $service, ')
          ..write('autoTitle: $autoTitle, ')
          ..write('category: $category, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    startedAt,
    durationSeconds,
    service,
    autoTitle,
    category,
    summary,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranscriptRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.service == this.service &&
          other.autoTitle == this.autoTitle &&
          other.category == this.category &&
          other.summary == this.summary);
}

class TranscriptsCompanion extends UpdateCompanion<TranscriptRow> {
  final Value<int> id;
  final Value<String?> title;
  final Value<DateTime> startedAt;
  final Value<int> durationSeconds;
  final Value<String> service;
  final Value<String?> autoTitle;
  final Value<String?> category;
  final Value<String?> summary;
  const TranscriptsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.service = const Value.absent(),
    this.autoTitle = const Value.absent(),
    this.category = const Value.absent(),
    this.summary = const Value.absent(),
  });
  TranscriptsCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    required DateTime startedAt,
    this.durationSeconds = const Value.absent(),
    required String service,
    this.autoTitle = const Value.absent(),
    this.category = const Value.absent(),
    this.summary = const Value.absent(),
  }) : startedAt = Value(startedAt),
       service = Value(service);
  static Insertable<TranscriptRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? startedAt,
    Expression<int>? durationSeconds,
    Expression<String>? service,
    Expression<String>? autoTitle,
    Expression<String>? category,
    Expression<String>? summary,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (service != null) 'service': service,
      if (autoTitle != null) 'auto_title': autoTitle,
      if (category != null) 'category': category,
      if (summary != null) 'summary': summary,
    });
  }

  TranscriptsCompanion copyWith({
    Value<int>? id,
    Value<String?>? title,
    Value<DateTime>? startedAt,
    Value<int>? durationSeconds,
    Value<String>? service,
    Value<String?>? autoTitle,
    Value<String?>? category,
    Value<String?>? summary,
  }) {
    return TranscriptsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      service: service ?? this.service,
      autoTitle: autoTitle ?? this.autoTitle,
      category: category ?? this.category,
      summary: summary ?? this.summary,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (autoTitle.present) {
      map['auto_title'] = Variable<String>(autoTitle.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranscriptsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('service: $service, ')
          ..write('autoTitle: $autoTitle, ')
          ..write('category: $category, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }
}

class $SegmentsTable extends Segments
    with TableInfo<$SegmentsTable, SegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _transcriptIdMeta = const VerificationMeta(
    'transcriptId',
  );
  @override
  late final GeneratedColumn<int> transcriptId = GeneratedColumn<int>(
    'transcript_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transcripts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _speakerMeta = const VerificationMeta(
    'speaker',
  );
  @override
  late final GeneratedColumn<int> speaker = GeneratedColumn<int>(
    'speaker',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startSecondsMeta = const VerificationMeta(
    'startSeconds',
  );
  @override
  late final GeneratedColumn<double> startSeconds = GeneratedColumn<double>(
    'start_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transcriptId,
    speaker,
    content,
    startSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transcript_id')) {
      context.handle(
        _transcriptIdMeta,
        transcriptId.isAcceptableOrUnknown(
          data['transcript_id']!,
          _transcriptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptIdMeta);
    }
    if (data.containsKey('speaker')) {
      context.handle(
        _speakerMeta,
        speaker.isAcceptableOrUnknown(data['speaker']!, _speakerMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('start_seconds')) {
      context.handle(
        _startSecondsMeta,
        startSeconds.isAcceptableOrUnknown(
          data['start_seconds']!,
          _startSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startSecondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      transcriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transcript_id'],
      )!,
      speaker: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speaker'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      startSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_seconds'],
      )!,
    );
  }

  @override
  $SegmentsTable createAlias(String alias) {
    return $SegmentsTable(attachedDatabase, alias);
  }
}

class SegmentRow extends DataClass implements Insertable<SegmentRow> {
  final int id;
  final int transcriptId;
  final int? speaker;
  final String content;
  final double startSeconds;
  const SegmentRow({
    required this.id,
    required this.transcriptId,
    this.speaker,
    required this.content,
    required this.startSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transcript_id'] = Variable<int>(transcriptId);
    if (!nullToAbsent || speaker != null) {
      map['speaker'] = Variable<int>(speaker);
    }
    map['content'] = Variable<String>(content);
    map['start_seconds'] = Variable<double>(startSeconds);
    return map;
  }

  SegmentsCompanion toCompanion(bool nullToAbsent) {
    return SegmentsCompanion(
      id: Value(id),
      transcriptId: Value(transcriptId),
      speaker: speaker == null && nullToAbsent
          ? const Value.absent()
          : Value(speaker),
      content: Value(content),
      startSeconds: Value(startSeconds),
    );
  }

  factory SegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentRow(
      id: serializer.fromJson<int>(json['id']),
      transcriptId: serializer.fromJson<int>(json['transcriptId']),
      speaker: serializer.fromJson<int?>(json['speaker']),
      content: serializer.fromJson<String>(json['content']),
      startSeconds: serializer.fromJson<double>(json['startSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transcriptId': serializer.toJson<int>(transcriptId),
      'speaker': serializer.toJson<int?>(speaker),
      'content': serializer.toJson<String>(content),
      'startSeconds': serializer.toJson<double>(startSeconds),
    };
  }

  SegmentRow copyWith({
    int? id,
    int? transcriptId,
    Value<int?> speaker = const Value.absent(),
    String? content,
    double? startSeconds,
  }) => SegmentRow(
    id: id ?? this.id,
    transcriptId: transcriptId ?? this.transcriptId,
    speaker: speaker.present ? speaker.value : this.speaker,
    content: content ?? this.content,
    startSeconds: startSeconds ?? this.startSeconds,
  );
  SegmentRow copyWithCompanion(SegmentsCompanion data) {
    return SegmentRow(
      id: data.id.present ? data.id.value : this.id,
      transcriptId: data.transcriptId.present
          ? data.transcriptId.value
          : this.transcriptId,
      speaker: data.speaker.present ? data.speaker.value : this.speaker,
      content: data.content.present ? data.content.value : this.content,
      startSeconds: data.startSeconds.present
          ? data.startSeconds.value
          : this.startSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentRow(')
          ..write('id: $id, ')
          ..write('transcriptId: $transcriptId, ')
          ..write('speaker: $speaker, ')
          ..write('content: $content, ')
          ..write('startSeconds: $startSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, transcriptId, speaker, content, startSeconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentRow &&
          other.id == this.id &&
          other.transcriptId == this.transcriptId &&
          other.speaker == this.speaker &&
          other.content == this.content &&
          other.startSeconds == this.startSeconds);
}

class SegmentsCompanion extends UpdateCompanion<SegmentRow> {
  final Value<int> id;
  final Value<int> transcriptId;
  final Value<int?> speaker;
  final Value<String> content;
  final Value<double> startSeconds;
  const SegmentsCompanion({
    this.id = const Value.absent(),
    this.transcriptId = const Value.absent(),
    this.speaker = const Value.absent(),
    this.content = const Value.absent(),
    this.startSeconds = const Value.absent(),
  });
  SegmentsCompanion.insert({
    this.id = const Value.absent(),
    required int transcriptId,
    this.speaker = const Value.absent(),
    required String content,
    required double startSeconds,
  }) : transcriptId = Value(transcriptId),
       content = Value(content),
       startSeconds = Value(startSeconds);
  static Insertable<SegmentRow> custom({
    Expression<int>? id,
    Expression<int>? transcriptId,
    Expression<int>? speaker,
    Expression<String>? content,
    Expression<double>? startSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transcriptId != null) 'transcript_id': transcriptId,
      if (speaker != null) 'speaker': speaker,
      if (content != null) 'content': content,
      if (startSeconds != null) 'start_seconds': startSeconds,
    });
  }

  SegmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? transcriptId,
    Value<int?>? speaker,
    Value<String>? content,
    Value<double>? startSeconds,
  }) {
    return SegmentsCompanion(
      id: id ?? this.id,
      transcriptId: transcriptId ?? this.transcriptId,
      speaker: speaker ?? this.speaker,
      content: content ?? this.content,
      startSeconds: startSeconds ?? this.startSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transcriptId.present) {
      map['transcript_id'] = Variable<int>(transcriptId.value);
    }
    if (speaker.present) {
      map['speaker'] = Variable<int>(speaker.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (startSeconds.present) {
      map['start_seconds'] = Variable<double>(startSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SegmentsCompanion(')
          ..write('id: $id, ')
          ..write('transcriptId: $transcriptId, ')
          ..write('speaker: $speaker, ')
          ..write('content: $content, ')
          ..write('startSeconds: $startSeconds')
          ..write(')'))
        .toString();
  }
}

class $SpeakerNamesTable extends SpeakerNames
    with TableInfo<$SpeakerNamesTable, SpeakerNameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeakerNamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transcriptIdMeta = const VerificationMeta(
    'transcriptId',
  );
  @override
  late final GeneratedColumn<int> transcriptId = GeneratedColumn<int>(
    'transcript_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transcripts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _speakerMeta = const VerificationMeta(
    'speaker',
  );
  @override
  late final GeneratedColumn<int> speaker = GeneratedColumn<int>(
    'speaker',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [transcriptId, speaker, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'speaker_names';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeakerNameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transcript_id')) {
      context.handle(
        _transcriptIdMeta,
        transcriptId.isAcceptableOrUnknown(
          data['transcript_id']!,
          _transcriptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptIdMeta);
    }
    if (data.containsKey('speaker')) {
      context.handle(
        _speakerMeta,
        speaker.isAcceptableOrUnknown(data['speaker']!, _speakerMeta),
      );
    } else if (isInserting) {
      context.missing(_speakerMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transcriptId, speaker};
  @override
  SpeakerNameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeakerNameRow(
      transcriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transcript_id'],
      )!,
      speaker: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speaker'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SpeakerNamesTable createAlias(String alias) {
    return $SpeakerNamesTable(attachedDatabase, alias);
  }
}

class SpeakerNameRow extends DataClass implements Insertable<SpeakerNameRow> {
  final int transcriptId;
  final int speaker;
  final String name;
  const SpeakerNameRow({
    required this.transcriptId,
    required this.speaker,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transcript_id'] = Variable<int>(transcriptId);
    map['speaker'] = Variable<int>(speaker);
    map['name'] = Variable<String>(name);
    return map;
  }

  SpeakerNamesCompanion toCompanion(bool nullToAbsent) {
    return SpeakerNamesCompanion(
      transcriptId: Value(transcriptId),
      speaker: Value(speaker),
      name: Value(name),
    );
  }

  factory SpeakerNameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeakerNameRow(
      transcriptId: serializer.fromJson<int>(json['transcriptId']),
      speaker: serializer.fromJson<int>(json['speaker']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transcriptId': serializer.toJson<int>(transcriptId),
      'speaker': serializer.toJson<int>(speaker),
      'name': serializer.toJson<String>(name),
    };
  }

  SpeakerNameRow copyWith({int? transcriptId, int? speaker, String? name}) =>
      SpeakerNameRow(
        transcriptId: transcriptId ?? this.transcriptId,
        speaker: speaker ?? this.speaker,
        name: name ?? this.name,
      );
  SpeakerNameRow copyWithCompanion(SpeakerNamesCompanion data) {
    return SpeakerNameRow(
      transcriptId: data.transcriptId.present
          ? data.transcriptId.value
          : this.transcriptId,
      speaker: data.speaker.present ? data.speaker.value : this.speaker,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeakerNameRow(')
          ..write('transcriptId: $transcriptId, ')
          ..write('speaker: $speaker, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transcriptId, speaker, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeakerNameRow &&
          other.transcriptId == this.transcriptId &&
          other.speaker == this.speaker &&
          other.name == this.name);
}

class SpeakerNamesCompanion extends UpdateCompanion<SpeakerNameRow> {
  final Value<int> transcriptId;
  final Value<int> speaker;
  final Value<String> name;
  final Value<int> rowid;
  const SpeakerNamesCompanion({
    this.transcriptId = const Value.absent(),
    this.speaker = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpeakerNamesCompanion.insert({
    required int transcriptId,
    required int speaker,
    required String name,
    this.rowid = const Value.absent(),
  }) : transcriptId = Value(transcriptId),
       speaker = Value(speaker),
       name = Value(name);
  static Insertable<SpeakerNameRow> custom({
    Expression<int>? transcriptId,
    Expression<int>? speaker,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transcriptId != null) 'transcript_id': transcriptId,
      if (speaker != null) 'speaker': speaker,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpeakerNamesCompanion copyWith({
    Value<int>? transcriptId,
    Value<int>? speaker,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return SpeakerNamesCompanion(
      transcriptId: transcriptId ?? this.transcriptId,
      speaker: speaker ?? this.speaker,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transcriptId.present) {
      map['transcript_id'] = Variable<int>(transcriptId.value);
    }
    if (speaker.present) {
      map['speaker'] = Variable<int>(speaker.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeakerNamesCompanion(')
          ..write('transcriptId: $transcriptId, ')
          ..write('speaker: $speaker, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalysisPartsTable extends AnalysisParts
    with TableInfo<$AnalysisPartsTable, AnalysisPartRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisPartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transcriptIdMeta = const VerificationMeta(
    'transcriptId',
  );
  @override
  late final GeneratedColumn<int> transcriptId = GeneratedColumn<int>(
    'transcript_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transcripts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _partMeta = const VerificationMeta('part');
  @override
  late final GeneratedColumn<int> part = GeneratedColumn<int>(
    'part',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [transcriptId, part, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisPartRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transcript_id')) {
      context.handle(
        _transcriptIdMeta,
        transcriptId.isAcceptableOrUnknown(
          data['transcript_id']!,
          _transcriptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptIdMeta);
    }
    if (data.containsKey('part')) {
      context.handle(
        _partMeta,
        part.isAcceptableOrUnknown(data['part']!, _partMeta),
      );
    } else if (isInserting) {
      context.missing(_partMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transcriptId, part};
  @override
  AnalysisPartRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisPartRow(
      transcriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transcript_id'],
      )!,
      part: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}part'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $AnalysisPartsTable createAlias(String alias) {
    return $AnalysisPartsTable(attachedDatabase, alias);
  }
}

class AnalysisPartRow extends DataClass implements Insertable<AnalysisPartRow> {
  final int transcriptId;
  final int part;
  final String content;
  const AnalysisPartRow({
    required this.transcriptId,
    required this.part,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transcript_id'] = Variable<int>(transcriptId);
    map['part'] = Variable<int>(part);
    map['content'] = Variable<String>(content);
    return map;
  }

  AnalysisPartsCompanion toCompanion(bool nullToAbsent) {
    return AnalysisPartsCompanion(
      transcriptId: Value(transcriptId),
      part: Value(part),
      content: Value(content),
    );
  }

  factory AnalysisPartRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisPartRow(
      transcriptId: serializer.fromJson<int>(json['transcriptId']),
      part: serializer.fromJson<int>(json['part']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transcriptId': serializer.toJson<int>(transcriptId),
      'part': serializer.toJson<int>(part),
      'content': serializer.toJson<String>(content),
    };
  }

  AnalysisPartRow copyWith({int? transcriptId, int? part, String? content}) =>
      AnalysisPartRow(
        transcriptId: transcriptId ?? this.transcriptId,
        part: part ?? this.part,
        content: content ?? this.content,
      );
  AnalysisPartRow copyWithCompanion(AnalysisPartsCompanion data) {
    return AnalysisPartRow(
      transcriptId: data.transcriptId.present
          ? data.transcriptId.value
          : this.transcriptId,
      part: data.part.present ? data.part.value : this.part,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisPartRow(')
          ..write('transcriptId: $transcriptId, ')
          ..write('part: $part, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transcriptId, part, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisPartRow &&
          other.transcriptId == this.transcriptId &&
          other.part == this.part &&
          other.content == this.content);
}

class AnalysisPartsCompanion extends UpdateCompanion<AnalysisPartRow> {
  final Value<int> transcriptId;
  final Value<int> part;
  final Value<String> content;
  final Value<int> rowid;
  const AnalysisPartsCompanion({
    this.transcriptId = const Value.absent(),
    this.part = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnalysisPartsCompanion.insert({
    required int transcriptId,
    required int part,
    required String content,
    this.rowid = const Value.absent(),
  }) : transcriptId = Value(transcriptId),
       part = Value(part),
       content = Value(content);
  static Insertable<AnalysisPartRow> custom({
    Expression<int>? transcriptId,
    Expression<int>? part,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transcriptId != null) 'transcript_id': transcriptId,
      if (part != null) 'part': part,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnalysisPartsCompanion copyWith({
    Value<int>? transcriptId,
    Value<int>? part,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return AnalysisPartsCompanion(
      transcriptId: transcriptId ?? this.transcriptId,
      part: part ?? this.part,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transcriptId.present) {
      map['transcript_id'] = Variable<int>(transcriptId.value);
    }
    if (part.present) {
      map['part'] = Variable<int>(part.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisPartsCompanion(')
          ..write('transcriptId: $transcriptId, ')
          ..write('part: $part, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalysisItemsTable extends AnalysisItems
    with TableInfo<$AnalysisItemsTable, AnalysisItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _transcriptIdMeta = const VerificationMeta(
    'transcriptId',
  );
  @override
  late final GeneratedColumn<int> transcriptId = GeneratedColumn<int>(
    'transcript_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transcripts (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AnalysisItemKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AnalysisItemKind>($AnalysisItemsTable.$converterkind);
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assigneeMeta = const VerificationMeta(
    'assignee',
  );
  @override
  late final GeneratedColumn<String> assignee = GeneratedColumn<String>(
    'assignee',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _inCalendarMeta = const VerificationMeta(
    'inCalendar',
  );
  @override
  late final GeneratedColumn<bool> inCalendar = GeneratedColumn<bool>(
    'in_calendar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_calendar" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transcriptId,
    kind,
    content,
    assignee,
    date,
    time,
    done,
    inCalendar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transcript_id')) {
      context.handle(
        _transcriptIdMeta,
        transcriptId.isAcceptableOrUnknown(
          data['transcript_id']!,
          _transcriptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('assignee')) {
      context.handle(
        _assigneeMeta,
        assignee.isAcceptableOrUnknown(data['assignee']!, _assigneeMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('in_calendar')) {
      context.handle(
        _inCalendarMeta,
        inCalendar.isAcceptableOrUnknown(data['in_calendar']!, _inCalendarMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalysisItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      transcriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transcript_id'],
      )!,
      kind: $AnalysisItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      assignee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      ),
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      inCalendar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_calendar'],
      )!,
    );
  }

  @override
  $AnalysisItemsTable createAlias(String alias) {
    return $AnalysisItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AnalysisItemKind, String, String> $converterkind =
      const EnumNameConverter<AnalysisItemKind>(AnalysisItemKind.values);
}

class AnalysisItemRow extends DataClass implements Insertable<AnalysisItemRow> {
  final int id;
  final int transcriptId;
  final AnalysisItemKind kind;
  final String content;
  final String? assignee;
  final DateTime? date;
  final String? time;
  final bool done;
  final bool inCalendar;
  const AnalysisItemRow({
    required this.id,
    required this.transcriptId,
    required this.kind,
    required this.content,
    this.assignee,
    this.date,
    this.time,
    required this.done,
    required this.inCalendar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transcript_id'] = Variable<int>(transcriptId);
    {
      map['kind'] = Variable<String>(
        $AnalysisItemsTable.$converterkind.toSql(kind),
      );
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || assignee != null) {
      map['assignee'] = Variable<String>(assignee);
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<DateTime>(date);
    }
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(time);
    }
    map['done'] = Variable<bool>(done);
    map['in_calendar'] = Variable<bool>(inCalendar);
    return map;
  }

  AnalysisItemsCompanion toCompanion(bool nullToAbsent) {
    return AnalysisItemsCompanion(
      id: Value(id),
      transcriptId: Value(transcriptId),
      kind: Value(kind),
      content: Value(content),
      assignee: assignee == null && nullToAbsent
          ? const Value.absent()
          : Value(assignee),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
      done: Value(done),
      inCalendar: Value(inCalendar),
    );
  }

  factory AnalysisItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisItemRow(
      id: serializer.fromJson<int>(json['id']),
      transcriptId: serializer.fromJson<int>(json['transcriptId']),
      kind: $AnalysisItemsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      content: serializer.fromJson<String>(json['content']),
      assignee: serializer.fromJson<String?>(json['assignee']),
      date: serializer.fromJson<DateTime?>(json['date']),
      time: serializer.fromJson<String?>(json['time']),
      done: serializer.fromJson<bool>(json['done']),
      inCalendar: serializer.fromJson<bool>(json['inCalendar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transcriptId': serializer.toJson<int>(transcriptId),
      'kind': serializer.toJson<String>(
        $AnalysisItemsTable.$converterkind.toJson(kind),
      ),
      'content': serializer.toJson<String>(content),
      'assignee': serializer.toJson<String?>(assignee),
      'date': serializer.toJson<DateTime?>(date),
      'time': serializer.toJson<String?>(time),
      'done': serializer.toJson<bool>(done),
      'inCalendar': serializer.toJson<bool>(inCalendar),
    };
  }

  AnalysisItemRow copyWith({
    int? id,
    int? transcriptId,
    AnalysisItemKind? kind,
    String? content,
    Value<String?> assignee = const Value.absent(),
    Value<DateTime?> date = const Value.absent(),
    Value<String?> time = const Value.absent(),
    bool? done,
    bool? inCalendar,
  }) => AnalysisItemRow(
    id: id ?? this.id,
    transcriptId: transcriptId ?? this.transcriptId,
    kind: kind ?? this.kind,
    content: content ?? this.content,
    assignee: assignee.present ? assignee.value : this.assignee,
    date: date.present ? date.value : this.date,
    time: time.present ? time.value : this.time,
    done: done ?? this.done,
    inCalendar: inCalendar ?? this.inCalendar,
  );
  AnalysisItemRow copyWithCompanion(AnalysisItemsCompanion data) {
    return AnalysisItemRow(
      id: data.id.present ? data.id.value : this.id,
      transcriptId: data.transcriptId.present
          ? data.transcriptId.value
          : this.transcriptId,
      kind: data.kind.present ? data.kind.value : this.kind,
      content: data.content.present ? data.content.value : this.content,
      assignee: data.assignee.present ? data.assignee.value : this.assignee,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
      done: data.done.present ? data.done.value : this.done,
      inCalendar: data.inCalendar.present
          ? data.inCalendar.value
          : this.inCalendar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisItemRow(')
          ..write('id: $id, ')
          ..write('transcriptId: $transcriptId, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('assignee: $assignee, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('done: $done, ')
          ..write('inCalendar: $inCalendar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transcriptId,
    kind,
    content,
    assignee,
    date,
    time,
    done,
    inCalendar,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisItemRow &&
          other.id == this.id &&
          other.transcriptId == this.transcriptId &&
          other.kind == this.kind &&
          other.content == this.content &&
          other.assignee == this.assignee &&
          other.date == this.date &&
          other.time == this.time &&
          other.done == this.done &&
          other.inCalendar == this.inCalendar);
}

class AnalysisItemsCompanion extends UpdateCompanion<AnalysisItemRow> {
  final Value<int> id;
  final Value<int> transcriptId;
  final Value<AnalysisItemKind> kind;
  final Value<String> content;
  final Value<String?> assignee;
  final Value<DateTime?> date;
  final Value<String?> time;
  final Value<bool> done;
  final Value<bool> inCalendar;
  const AnalysisItemsCompanion({
    this.id = const Value.absent(),
    this.transcriptId = const Value.absent(),
    this.kind = const Value.absent(),
    this.content = const Value.absent(),
    this.assignee = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.done = const Value.absent(),
    this.inCalendar = const Value.absent(),
  });
  AnalysisItemsCompanion.insert({
    this.id = const Value.absent(),
    required int transcriptId,
    required AnalysisItemKind kind,
    required String content,
    this.assignee = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.done = const Value.absent(),
    this.inCalendar = const Value.absent(),
  }) : transcriptId = Value(transcriptId),
       kind = Value(kind),
       content = Value(content);
  static Insertable<AnalysisItemRow> custom({
    Expression<int>? id,
    Expression<int>? transcriptId,
    Expression<String>? kind,
    Expression<String>? content,
    Expression<String>? assignee,
    Expression<DateTime>? date,
    Expression<String>? time,
    Expression<bool>? done,
    Expression<bool>? inCalendar,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transcriptId != null) 'transcript_id': transcriptId,
      if (kind != null) 'kind': kind,
      if (content != null) 'content': content,
      if (assignee != null) 'assignee': assignee,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (done != null) 'done': done,
      if (inCalendar != null) 'in_calendar': inCalendar,
    });
  }

  AnalysisItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? transcriptId,
    Value<AnalysisItemKind>? kind,
    Value<String>? content,
    Value<String?>? assignee,
    Value<DateTime?>? date,
    Value<String?>? time,
    Value<bool>? done,
    Value<bool>? inCalendar,
  }) {
    return AnalysisItemsCompanion(
      id: id ?? this.id,
      transcriptId: transcriptId ?? this.transcriptId,
      kind: kind ?? this.kind,
      content: content ?? this.content,
      assignee: assignee ?? this.assignee,
      date: date ?? this.date,
      time: time ?? this.time,
      done: done ?? this.done,
      inCalendar: inCalendar ?? this.inCalendar,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transcriptId.present) {
      map['transcript_id'] = Variable<int>(transcriptId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AnalysisItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (assignee.present) {
      map['assignee'] = Variable<String>(assignee.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (inCalendar.present) {
      map['in_calendar'] = Variable<bool>(inCalendar.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisItemsCompanion(')
          ..write('id: $id, ')
          ..write('transcriptId: $transcriptId, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('assignee: $assignee, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('done: $done, ')
          ..write('inCalendar: $inCalendar')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TranscriptsTable transcripts = $TranscriptsTable(this);
  late final $SegmentsTable segments = $SegmentsTable(this);
  late final $SpeakerNamesTable speakerNames = $SpeakerNamesTable(this);
  late final $AnalysisPartsTable analysisParts = $AnalysisPartsTable(this);
  late final $AnalysisItemsTable analysisItems = $AnalysisItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transcripts,
    segments,
    speakerNames,
    analysisParts,
    analysisItems,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transcripts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('segments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transcripts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('speaker_names', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transcripts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('analysis_parts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transcripts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('analysis_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TranscriptsTableCreateCompanionBuilder =
    TranscriptsCompanion Function({
      Value<int> id,
      Value<String?> title,
      required DateTime startedAt,
      Value<int> durationSeconds,
      required String service,
      Value<String?> autoTitle,
      Value<String?> category,
      Value<String?> summary,
    });
typedef $$TranscriptsTableUpdateCompanionBuilder =
    TranscriptsCompanion Function({
      Value<int> id,
      Value<String?> title,
      Value<DateTime> startedAt,
      Value<int> durationSeconds,
      Value<String> service,
      Value<String?> autoTitle,
      Value<String?> category,
      Value<String?> summary,
    });

final class $$TranscriptsTableReferences
    extends BaseReferences<_$AppDatabase, $TranscriptsTable, TranscriptRow> {
  $$TranscriptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SegmentsTable, List<SegmentRow>>
  _segmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.segments,
    aliasName: 'transcripts__id__segments__transcript_id',
  );

  $$SegmentsTableProcessedTableManager get segmentsRefs {
    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.transcriptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_segmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SpeakerNamesTable, List<SpeakerNameRow>>
  _speakerNamesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.speakerNames,
    aliasName: 'transcripts__id__speaker_names__transcript_id',
  );

  $$SpeakerNamesTableProcessedTableManager get speakerNamesRefs {
    final manager = $$SpeakerNamesTableTableManager(
      $_db,
      $_db.speakerNames,
    ).filter((f) => f.transcriptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_speakerNamesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnalysisPartsTable, List<AnalysisPartRow>>
  _analysisPartsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisParts,
    aliasName: 'transcripts__id__analysis_parts__transcript_id',
  );

  $$AnalysisPartsTableProcessedTableManager get analysisPartsRefs {
    final manager = $$AnalysisPartsTableTableManager(
      $_db,
      $_db.analysisParts,
    ).filter((f) => f.transcriptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_analysisPartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnalysisItemsTable, List<AnalysisItemRow>>
  _analysisItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisItems,
    aliasName: 'transcripts__id__analysis_items__transcript_id',
  );

  $$AnalysisItemsTableProcessedTableManager get analysisItemsRefs {
    final manager = $$AnalysisItemsTableTableManager(
      $_db,
      $_db.analysisItems,
    ).filter((f) => f.transcriptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_analysisItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TranscriptsTableFilterComposer
    extends Composer<_$AppDatabase, $TranscriptsTable> {
  $$TranscriptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoTitle => $composableBuilder(
    column: $table.autoTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> segmentsRefs(
    Expression<bool> Function($$SegmentsTableFilterComposer f) f,
  ) {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> speakerNamesRefs(
    Expression<bool> Function($$SpeakerNamesTableFilterComposer f) f,
  ) {
    final $$SpeakerNamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.speakerNames,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeakerNamesTableFilterComposer(
            $db: $db,
            $table: $db.speakerNames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> analysisPartsRefs(
    Expression<bool> Function($$AnalysisPartsTableFilterComposer f) f,
  ) {
    final $$AnalysisPartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisParts,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisPartsTableFilterComposer(
            $db: $db,
            $table: $db.analysisParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> analysisItemsRefs(
    Expression<bool> Function($$AnalysisItemsTableFilterComposer f) f,
  ) {
    final $$AnalysisItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisItems,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisItemsTableFilterComposer(
            $db: $db,
            $table: $db.analysisItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TranscriptsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranscriptsTable> {
  $$TranscriptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoTitle => $composableBuilder(
    column: $table.autoTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranscriptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranscriptsTable> {
  $$TranscriptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<String> get autoTitle =>
      $composableBuilder(column: $table.autoTitle, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  Expression<T> segmentsRefs<T extends Object>(
    Expression<T> Function($$SegmentsTableAnnotationComposer a) f,
  ) {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> speakerNamesRefs<T extends Object>(
    Expression<T> Function($$SpeakerNamesTableAnnotationComposer a) f,
  ) {
    final $$SpeakerNamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.speakerNames,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeakerNamesTableAnnotationComposer(
            $db: $db,
            $table: $db.speakerNames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> analysisPartsRefs<T extends Object>(
    Expression<T> Function($$AnalysisPartsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisPartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisParts,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisPartsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> analysisItemsRefs<T extends Object>(
    Expression<T> Function($$AnalysisItemsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisItems,
      getReferencedColumn: (t) => t.transcriptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TranscriptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranscriptsTable,
          TranscriptRow,
          $$TranscriptsTableFilterComposer,
          $$TranscriptsTableOrderingComposer,
          $$TranscriptsTableAnnotationComposer,
          $$TranscriptsTableCreateCompanionBuilder,
          $$TranscriptsTableUpdateCompanionBuilder,
          (TranscriptRow, $$TranscriptsTableReferences),
          TranscriptRow,
          PrefetchHooks Function({
            bool segmentsRefs,
            bool speakerNamesRefs,
            bool analysisPartsRefs,
            bool analysisItemsRefs,
          })
        > {
  $$TranscriptsTableTableManager(_$AppDatabase db, $TranscriptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranscriptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranscriptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranscriptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<String?> autoTitle = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> summary = const Value.absent(),
              }) => TranscriptsCompanion(
                id: id,
                title: title,
                startedAt: startedAt,
                durationSeconds: durationSeconds,
                service: service,
                autoTitle: autoTitle,
                category: category,
                summary: summary,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required DateTime startedAt,
                Value<int> durationSeconds = const Value.absent(),
                required String service,
                Value<String?> autoTitle = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> summary = const Value.absent(),
              }) => TranscriptsCompanion.insert(
                id: id,
                title: title,
                startedAt: startedAt,
                durationSeconds: durationSeconds,
                service: service,
                autoTitle: autoTitle,
                category: category,
                summary: summary,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TranscriptsTable, TranscriptRow>(table),
                  $$TranscriptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                segmentsRefs = false,
                speakerNamesRefs = false,
                analysisPartsRefs = false,
                analysisItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (segmentsRefs) db.segments,
                    if (speakerNamesRefs) db.speakerNames,
                    if (analysisPartsRefs) db.analysisParts,
                    if (analysisItemsRefs) db.analysisItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (segmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          TranscriptRow,
                          $TranscriptsTable,
                          SegmentRow,
                          $SegmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TranscriptsTableReferences
                              ._segmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TranscriptsTableReferences(
                                db,
                                table,
                                p0,
                              ).segmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'transcript_id',
                          typedResults: items,
                        ),
                      if (speakerNamesRefs)
                        await $_getPrefetchedDataByColumns<
                          TranscriptRow,
                          $TranscriptsTable,
                          SpeakerNameRow,
                          $SpeakerNamesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TranscriptsTableReferences
                              ._speakerNamesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TranscriptsTableReferences(
                                db,
                                table,
                                p0,
                              ).speakerNamesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'transcript_id',
                          typedResults: items,
                        ),
                      if (analysisPartsRefs)
                        await $_getPrefetchedDataByColumns<
                          TranscriptRow,
                          $TranscriptsTable,
                          AnalysisPartRow,
                          $AnalysisPartsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TranscriptsTableReferences
                              ._analysisPartsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TranscriptsTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisPartsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'transcript_id',
                          typedResults: items,
                        ),
                      if (analysisItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          TranscriptRow,
                          $TranscriptsTable,
                          AnalysisItemRow,
                          $AnalysisItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TranscriptsTableReferences
                              ._analysisItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TranscriptsTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'transcript_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TranscriptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranscriptsTable,
      TranscriptRow,
      $$TranscriptsTableFilterComposer,
      $$TranscriptsTableOrderingComposer,
      $$TranscriptsTableAnnotationComposer,
      $$TranscriptsTableCreateCompanionBuilder,
      $$TranscriptsTableUpdateCompanionBuilder,
      (TranscriptRow, $$TranscriptsTableReferences),
      TranscriptRow,
      PrefetchHooks Function({
        bool segmentsRefs,
        bool speakerNamesRefs,
        bool analysisPartsRefs,
        bool analysisItemsRefs,
      })
    >;
typedef $$SegmentsTableCreateCompanionBuilder = SegmentsCompanion Function({
  Value<int> id,
  required int transcriptId,
  Value<int?> speaker,
  required String content,
  required double startSeconds,
});
typedef $$SegmentsTableUpdateCompanionBuilder = SegmentsCompanion Function({
  Value<int> id,
  Value<int> transcriptId,
  Value<int?> speaker,
  Value<String> content,
  Value<double> startSeconds,
});

final class $$SegmentsTableReferences
    extends BaseReferences<_$AppDatabase, $SegmentsTable, SegmentRow> {
  $$SegmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TranscriptsTable _transcriptIdTable(_$AppDatabase db) =>
      db.transcripts.createAlias('segments__transcript_id__transcripts__id');

  $$TranscriptsTableProcessedTableManager get transcriptId {
    final $_column = $_itemColumn<int>('transcript_id')!;

    final manager = $$TranscriptsTableTableManager(
      $_db,
      $_db.transcripts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transcriptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SegmentsTableFilterComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startSeconds => $composableBuilder(
    column: $table.startSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$TranscriptsTableFilterComposer get transcriptId {
    final $$TranscriptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableFilterComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startSeconds => $composableBuilder(
    column: $table.startSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$TranscriptsTableOrderingComposer get transcriptId {
    final $$TranscriptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableOrderingComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get speaker =>
      $composableBuilder(column: $table.speaker, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<double> get startSeconds => $composableBuilder(
    column: $table.startSeconds,
    builder: (column) => column,
  );

  $$TranscriptsTableAnnotationComposer get transcriptId {
    final $$TranscriptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableAnnotationComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SegmentsTable,
          SegmentRow,
          $$SegmentsTableFilterComposer,
          $$SegmentsTableOrderingComposer,
          $$SegmentsTableAnnotationComposer,
          $$SegmentsTableCreateCompanionBuilder,
          $$SegmentsTableUpdateCompanionBuilder,
          (SegmentRow, $$SegmentsTableReferences),
          SegmentRow,
          PrefetchHooks Function({bool transcriptId})
        > {
  $$SegmentsTableTableManager(_$AppDatabase db, $SegmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> transcriptId = const Value.absent(),
                Value<int?> speaker = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<double> startSeconds = const Value.absent(),
              }) => SegmentsCompanion(
                id: id,
                transcriptId: transcriptId,
                speaker: speaker,
                content: content,
                startSeconds: startSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int transcriptId,
                Value<int?> speaker = const Value.absent(),
                required String content,
                required double startSeconds,
              }) => SegmentsCompanion.insert(
                id: id,
                transcriptId: transcriptId,
                speaker: speaker,
                content: content,
                startSeconds: startSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SegmentsTable, SegmentRow>(table),
                  $$SegmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transcriptId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transcriptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.transcriptId,
                        referencedTable: $$SegmentsTableReferences
                            ._transcriptIdTable(db),
                        referencedColumn: $$SegmentsTableReferences
                            ._transcriptIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SegmentsTable,
      SegmentRow,
      $$SegmentsTableFilterComposer,
      $$SegmentsTableOrderingComposer,
      $$SegmentsTableAnnotationComposer,
      $$SegmentsTableCreateCompanionBuilder,
      $$SegmentsTableUpdateCompanionBuilder,
      (SegmentRow, $$SegmentsTableReferences),
      SegmentRow,
      PrefetchHooks Function({bool transcriptId})
    >;
typedef $$SpeakerNamesTableCreateCompanionBuilder =
    SpeakerNamesCompanion Function({
      required int transcriptId,
      required int speaker,
      required String name,
      Value<int> rowid,
    });
typedef $$SpeakerNamesTableUpdateCompanionBuilder =
    SpeakerNamesCompanion Function({
      Value<int> transcriptId,
      Value<int> speaker,
      Value<String> name,
      Value<int> rowid,
    });

final class $$SpeakerNamesTableReferences
    extends BaseReferences<_$AppDatabase, $SpeakerNamesTable, SpeakerNameRow> {
  $$SpeakerNamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TranscriptsTable _transcriptIdTable(_$AppDatabase db) => db
      .transcripts
      .createAlias('speaker_names__transcript_id__transcripts__id');

  $$TranscriptsTableProcessedTableManager get transcriptId {
    final $_column = $_itemColumn<int>('transcript_id')!;

    final manager = $$TranscriptsTableTableManager(
      $_db,
      $_db.transcripts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transcriptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SpeakerNamesTableFilterComposer
    extends Composer<_$AppDatabase, $SpeakerNamesTable> {
  $$SpeakerNamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$TranscriptsTableFilterComposer get transcriptId {
    final $$TranscriptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableFilterComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeakerNamesTableOrderingComposer
    extends Composer<_$AppDatabase, $SpeakerNamesTable> {
  $$SpeakerNamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$TranscriptsTableOrderingComposer get transcriptId {
    final $$TranscriptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableOrderingComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeakerNamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpeakerNamesTable> {
  $$SpeakerNamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get speaker =>
      $composableBuilder(column: $table.speaker, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$TranscriptsTableAnnotationComposer get transcriptId {
    final $$TranscriptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableAnnotationComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeakerNamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpeakerNamesTable,
          SpeakerNameRow,
          $$SpeakerNamesTableFilterComposer,
          $$SpeakerNamesTableOrderingComposer,
          $$SpeakerNamesTableAnnotationComposer,
          $$SpeakerNamesTableCreateCompanionBuilder,
          $$SpeakerNamesTableUpdateCompanionBuilder,
          (SpeakerNameRow, $$SpeakerNamesTableReferences),
          SpeakerNameRow,
          PrefetchHooks Function({bool transcriptId})
        > {
  $$SpeakerNamesTableTableManager(_$AppDatabase db, $SpeakerNamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeakerNamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeakerNamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeakerNamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transcriptId = const Value.absent(),
                Value<int> speaker = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpeakerNamesCompanion(
                transcriptId: transcriptId,
                speaker: speaker,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int transcriptId,
                required int speaker,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => SpeakerNamesCompanion.insert(
                transcriptId: transcriptId,
                speaker: speaker,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeakerNamesTable, SpeakerNameRow>(table),
                  $$SpeakerNamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transcriptId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transcriptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.transcriptId,
                        referencedTable: $$SpeakerNamesTableReferences
                            ._transcriptIdTable(db),
                        referencedColumn: $$SpeakerNamesTableReferences
                            ._transcriptIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SpeakerNamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpeakerNamesTable,
      SpeakerNameRow,
      $$SpeakerNamesTableFilterComposer,
      $$SpeakerNamesTableOrderingComposer,
      $$SpeakerNamesTableAnnotationComposer,
      $$SpeakerNamesTableCreateCompanionBuilder,
      $$SpeakerNamesTableUpdateCompanionBuilder,
      (SpeakerNameRow, $$SpeakerNamesTableReferences),
      SpeakerNameRow,
      PrefetchHooks Function({bool transcriptId})
    >;
typedef $$AnalysisPartsTableCreateCompanionBuilder =
    AnalysisPartsCompanion Function({
      required int transcriptId,
      required int part,
      required String content,
      Value<int> rowid,
    });
typedef $$AnalysisPartsTableUpdateCompanionBuilder =
    AnalysisPartsCompanion Function({
      Value<int> transcriptId,
      Value<int> part,
      Value<String> content,
      Value<int> rowid,
    });

final class $$AnalysisPartsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AnalysisPartsTable, AnalysisPartRow> {
  $$AnalysisPartsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TranscriptsTable _transcriptIdTable(_$AppDatabase db) => db
      .transcripts
      .createAlias('analysis_parts__transcript_id__transcripts__id');

  $$TranscriptsTableProcessedTableManager get transcriptId {
    final $_column = $_itemColumn<int>('transcript_id')!;

    final manager = $$TranscriptsTableTableManager(
      $_db,
      $_db.transcripts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transcriptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnalysisPartsTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisPartsTable> {
  $$AnalysisPartsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  $$TranscriptsTableFilterComposer get transcriptId {
    final $$TranscriptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableFilterComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisPartsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisPartsTable> {
  $$AnalysisPartsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  $$TranscriptsTableOrderingComposer get transcriptId {
    final $$TranscriptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableOrderingComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisPartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisPartsTable> {
  $$AnalysisPartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get part =>
      $composableBuilder(column: $table.part, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  $$TranscriptsTableAnnotationComposer get transcriptId {
    final $$TranscriptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableAnnotationComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisPartsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisPartsTable,
          AnalysisPartRow,
          $$AnalysisPartsTableFilterComposer,
          $$AnalysisPartsTableOrderingComposer,
          $$AnalysisPartsTableAnnotationComposer,
          $$AnalysisPartsTableCreateCompanionBuilder,
          $$AnalysisPartsTableUpdateCompanionBuilder,
          (AnalysisPartRow, $$AnalysisPartsTableReferences),
          AnalysisPartRow,
          PrefetchHooks Function({bool transcriptId})
        > {
  $$AnalysisPartsTableTableManager(_$AppDatabase db, $AnalysisPartsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisPartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisPartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysisPartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> transcriptId = const Value.absent(),
                Value<int> part = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnalysisPartsCompanion(
                transcriptId: transcriptId,
                part: part,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int transcriptId,
                required int part,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => AnalysisPartsCompanion.insert(
                transcriptId: transcriptId,
                part: part,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalysisPartsTable, AnalysisPartRow>(table),
                  $$AnalysisPartsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transcriptId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transcriptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.transcriptId,
                        referencedTable: $$AnalysisPartsTableReferences
                            ._transcriptIdTable(db),
                        referencedColumn: $$AnalysisPartsTableReferences
                            ._transcriptIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnalysisPartsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisPartsTable,
      AnalysisPartRow,
      $$AnalysisPartsTableFilterComposer,
      $$AnalysisPartsTableOrderingComposer,
      $$AnalysisPartsTableAnnotationComposer,
      $$AnalysisPartsTableCreateCompanionBuilder,
      $$AnalysisPartsTableUpdateCompanionBuilder,
      (AnalysisPartRow, $$AnalysisPartsTableReferences),
      AnalysisPartRow,
      PrefetchHooks Function({bool transcriptId})
    >;
typedef $$AnalysisItemsTableCreateCompanionBuilder =
    AnalysisItemsCompanion Function({
      Value<int> id,
      required int transcriptId,
      required AnalysisItemKind kind,
      required String content,
      Value<String?> assignee,
      Value<DateTime?> date,
      Value<String?> time,
      Value<bool> done,
      Value<bool> inCalendar,
    });
typedef $$AnalysisItemsTableUpdateCompanionBuilder =
    AnalysisItemsCompanion Function({
      Value<int> id,
      Value<int> transcriptId,
      Value<AnalysisItemKind> kind,
      Value<String> content,
      Value<String?> assignee,
      Value<DateTime?> date,
      Value<String?> time,
      Value<bool> done,
      Value<bool> inCalendar,
    });

final class $$AnalysisItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AnalysisItemsTable, AnalysisItemRow> {
  $$AnalysisItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TranscriptsTable _transcriptIdTable(_$AppDatabase db) => db
      .transcripts
      .createAlias('analysis_items__transcript_id__transcripts__id');

  $$TranscriptsTableProcessedTableManager get transcriptId {
    final $_column = $_itemColumn<int>('transcript_id')!;

    final manager = $$TranscriptsTableTableManager(
      $_db,
      $_db.transcripts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transcriptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnalysisItemsTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisItemsTable> {
  $$AnalysisItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AnalysisItemKind, AnalysisItemKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignee => $composableBuilder(
    column: $table.assignee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inCalendar => $composableBuilder(
    column: $table.inCalendar,
    builder: (column) => ColumnFilters(column),
  );

  $$TranscriptsTableFilterComposer get transcriptId {
    final $$TranscriptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableFilterComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisItemsTable> {
  $$AnalysisItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignee => $composableBuilder(
    column: $table.assignee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inCalendar => $composableBuilder(
    column: $table.inCalendar,
    builder: (column) => ColumnOrderings(column),
  );

  $$TranscriptsTableOrderingComposer get transcriptId {
    final $$TranscriptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableOrderingComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisItemsTable> {
  $$AnalysisItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AnalysisItemKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get assignee =>
      $composableBuilder(column: $table.assignee, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<bool> get inCalendar => $composableBuilder(
    column: $table.inCalendar,
    builder: (column) => column,
  );

  $$TranscriptsTableAnnotationComposer get transcriptId {
    final $$TranscriptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptId,
      referencedTable: $db.transcripts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptsTableAnnotationComposer(
            $db: $db,
            $table: $db.transcripts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisItemsTable,
          AnalysisItemRow,
          $$AnalysisItemsTableFilterComposer,
          $$AnalysisItemsTableOrderingComposer,
          $$AnalysisItemsTableAnnotationComposer,
          $$AnalysisItemsTableCreateCompanionBuilder,
          $$AnalysisItemsTableUpdateCompanionBuilder,
          (AnalysisItemRow, $$AnalysisItemsTableReferences),
          AnalysisItemRow,
          PrefetchHooks Function({bool transcriptId})
        > {
  $$AnalysisItemsTableTableManager(_$AppDatabase db, $AnalysisItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysisItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> transcriptId = const Value.absent(),
                Value<AnalysisItemKind> kind = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> assignee = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<String?> time = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<bool> inCalendar = const Value.absent(),
              }) => AnalysisItemsCompanion(
                id: id,
                transcriptId: transcriptId,
                kind: kind,
                content: content,
                assignee: assignee,
                date: date,
                time: time,
                done: done,
                inCalendar: inCalendar,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int transcriptId,
                required AnalysisItemKind kind,
                required String content,
                Value<String?> assignee = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<String?> time = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<bool> inCalendar = const Value.absent(),
              }) => AnalysisItemsCompanion.insert(
                id: id,
                transcriptId: transcriptId,
                kind: kind,
                content: content,
                assignee: assignee,
                date: date,
                time: time,
                done: done,
                inCalendar: inCalendar,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalysisItemsTable, AnalysisItemRow>(table),
                  $$AnalysisItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transcriptId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transcriptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.transcriptId,
                        referencedTable: $$AnalysisItemsTableReferences
                            ._transcriptIdTable(db),
                        referencedColumn: $$AnalysisItemsTableReferences
                            ._transcriptIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnalysisItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisItemsTable,
      AnalysisItemRow,
      $$AnalysisItemsTableFilterComposer,
      $$AnalysisItemsTableOrderingComposer,
      $$AnalysisItemsTableAnnotationComposer,
      $$AnalysisItemsTableCreateCompanionBuilder,
      $$AnalysisItemsTableUpdateCompanionBuilder,
      (AnalysisItemRow, $$AnalysisItemsTableReferences),
      AnalysisItemRow,
      PrefetchHooks Function({bool transcriptId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TranscriptsTableTableManager get transcripts =>
      $$TranscriptsTableTableManager(_db, _db.transcripts);
  $$SegmentsTableTableManager get segments =>
      $$SegmentsTableTableManager(_db, _db.segments);
  $$SpeakerNamesTableTableManager get speakerNames =>
      $$SpeakerNamesTableTableManager(_db, _db.speakerNames);
  $$AnalysisPartsTableTableManager get analysisParts =>
      $$AnalysisPartsTableTableManager(_db, _db.analysisParts);
  $$AnalysisItemsTableTableManager get analysisItems =>
      $$AnalysisItemsTableTableManager(_db, _db.analysisItems);
}
