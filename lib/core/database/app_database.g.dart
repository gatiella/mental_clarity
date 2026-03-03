// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SleepEntriesTable extends SleepEntries
    with TableInfo<$SleepEntriesTable, DbSleepEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bedtimeMeta =
      const VerificationMeta('bedtime');
  @override
  late final GeneratedColumn<DateTime> bedtime = GeneratedColumn<DateTime>(
      'bedtime', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _wakeTimeMeta =
      const VerificationMeta('wakeTime');
  @override
  late final GeneratedColumn<DateTime> wakeTime = GeneratedColumn<DateTime>(
      'wake_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _qualityScoreMeta =
      const VerificationMeta('qualityScore');
  @override
  late final GeneratedColumn<double> qualityScore = GeneratedColumn<double>(
      'quality_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fromHealthKitMeta =
      const VerificationMeta('fromHealthKit');
  @override
  late final GeneratedColumn<bool> fromHealthKit = GeneratedColumn<bool>(
      'from_health_kit', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("from_health_kit" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, bedtime, wakeTime, qualityScore, fromHealthKit, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_entries';
  @override
  VerificationContext validateIntegrity(Insertable<DbSleepEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bedtime')) {
      context.handle(_bedtimeMeta,
          bedtime.isAcceptableOrUnknown(data['bedtime']!, _bedtimeMeta));
    } else if (isInserting) {
      context.missing(_bedtimeMeta);
    }
    if (data.containsKey('wake_time')) {
      context.handle(_wakeTimeMeta,
          wakeTime.isAcceptableOrUnknown(data['wake_time']!, _wakeTimeMeta));
    } else if (isInserting) {
      context.missing(_wakeTimeMeta);
    }
    if (data.containsKey('quality_score')) {
      context.handle(
          _qualityScoreMeta,
          qualityScore.isAcceptableOrUnknown(
              data['quality_score']!, _qualityScoreMeta));
    } else if (isInserting) {
      context.missing(_qualityScoreMeta);
    }
    if (data.containsKey('from_health_kit')) {
      context.handle(
          _fromHealthKitMeta,
          fromHealthKit.isAcceptableOrUnknown(
              data['from_health_kit']!, _fromHealthKitMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbSleepEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbSleepEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bedtime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}bedtime'])!,
      wakeTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}wake_time'])!,
      qualityScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quality_score'])!,
      fromHealthKit: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}from_health_kit'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SleepEntriesTable createAlias(String alias) {
    return $SleepEntriesTable(attachedDatabase, alias);
  }
}

class DbSleepEntry extends DataClass implements Insertable<DbSleepEntry> {
  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;
  final double qualityScore;
  final bool fromHealthKit;
  final DateTime createdAt;
  const DbSleepEntry(
      {required this.id,
      required this.bedtime,
      required this.wakeTime,
      required this.qualityScore,
      required this.fromHealthKit,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bedtime'] = Variable<DateTime>(bedtime);
    map['wake_time'] = Variable<DateTime>(wakeTime);
    map['quality_score'] = Variable<double>(qualityScore);
    map['from_health_kit'] = Variable<bool>(fromHealthKit);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SleepEntriesCompanion toCompanion(bool nullToAbsent) {
    return SleepEntriesCompanion(
      id: Value(id),
      bedtime: Value(bedtime),
      wakeTime: Value(wakeTime),
      qualityScore: Value(qualityScore),
      fromHealthKit: Value(fromHealthKit),
      createdAt: Value(createdAt),
    );
  }

  factory DbSleepEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbSleepEntry(
      id: serializer.fromJson<String>(json['id']),
      bedtime: serializer.fromJson<DateTime>(json['bedtime']),
      wakeTime: serializer.fromJson<DateTime>(json['wakeTime']),
      qualityScore: serializer.fromJson<double>(json['qualityScore']),
      fromHealthKit: serializer.fromJson<bool>(json['fromHealthKit']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bedtime': serializer.toJson<DateTime>(bedtime),
      'wakeTime': serializer.toJson<DateTime>(wakeTime),
      'qualityScore': serializer.toJson<double>(qualityScore),
      'fromHealthKit': serializer.toJson<bool>(fromHealthKit),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbSleepEntry copyWith(
          {String? id,
          DateTime? bedtime,
          DateTime? wakeTime,
          double? qualityScore,
          bool? fromHealthKit,
          DateTime? createdAt}) =>
      DbSleepEntry(
        id: id ?? this.id,
        bedtime: bedtime ?? this.bedtime,
        wakeTime: wakeTime ?? this.wakeTime,
        qualityScore: qualityScore ?? this.qualityScore,
        fromHealthKit: fromHealthKit ?? this.fromHealthKit,
        createdAt: createdAt ?? this.createdAt,
      );
  DbSleepEntry copyWithCompanion(SleepEntriesCompanion data) {
    return DbSleepEntry(
      id: data.id.present ? data.id.value : this.id,
      bedtime: data.bedtime.present ? data.bedtime.value : this.bedtime,
      wakeTime: data.wakeTime.present ? data.wakeTime.value : this.wakeTime,
      qualityScore: data.qualityScore.present
          ? data.qualityScore.value
          : this.qualityScore,
      fromHealthKit: data.fromHealthKit.present
          ? data.fromHealthKit.value
          : this.fromHealthKit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbSleepEntry(')
          ..write('id: $id, ')
          ..write('bedtime: $bedtime, ')
          ..write('wakeTime: $wakeTime, ')
          ..write('qualityScore: $qualityScore, ')
          ..write('fromHealthKit: $fromHealthKit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, bedtime, wakeTime, qualityScore, fromHealthKit, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbSleepEntry &&
          other.id == this.id &&
          other.bedtime == this.bedtime &&
          other.wakeTime == this.wakeTime &&
          other.qualityScore == this.qualityScore &&
          other.fromHealthKit == this.fromHealthKit &&
          other.createdAt == this.createdAt);
}

class SleepEntriesCompanion extends UpdateCompanion<DbSleepEntry> {
  final Value<String> id;
  final Value<DateTime> bedtime;
  final Value<DateTime> wakeTime;
  final Value<double> qualityScore;
  final Value<bool> fromHealthKit;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SleepEntriesCompanion({
    this.id = const Value.absent(),
    this.bedtime = const Value.absent(),
    this.wakeTime = const Value.absent(),
    this.qualityScore = const Value.absent(),
    this.fromHealthKit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepEntriesCompanion.insert({
    required String id,
    required DateTime bedtime,
    required DateTime wakeTime,
    required double qualityScore,
    this.fromHealthKit = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bedtime = Value(bedtime),
        wakeTime = Value(wakeTime),
        qualityScore = Value(qualityScore),
        createdAt = Value(createdAt);
  static Insertable<DbSleepEntry> custom({
    Expression<String>? id,
    Expression<DateTime>? bedtime,
    Expression<DateTime>? wakeTime,
    Expression<double>? qualityScore,
    Expression<bool>? fromHealthKit,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bedtime != null) 'bedtime': bedtime,
      if (wakeTime != null) 'wake_time': wakeTime,
      if (qualityScore != null) 'quality_score': qualityScore,
      if (fromHealthKit != null) 'from_health_kit': fromHealthKit,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepEntriesCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? bedtime,
      Value<DateTime>? wakeTime,
      Value<double>? qualityScore,
      Value<bool>? fromHealthKit,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return SleepEntriesCompanion(
      id: id ?? this.id,
      bedtime: bedtime ?? this.bedtime,
      wakeTime: wakeTime ?? this.wakeTime,
      qualityScore: qualityScore ?? this.qualityScore,
      fromHealthKit: fromHealthKit ?? this.fromHealthKit,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bedtime.present) {
      map['bedtime'] = Variable<DateTime>(bedtime.value);
    }
    if (wakeTime.present) {
      map['wake_time'] = Variable<DateTime>(wakeTime.value);
    }
    if (qualityScore.present) {
      map['quality_score'] = Variable<double>(qualityScore.value);
    }
    if (fromHealthKit.present) {
      map['from_health_kit'] = Variable<bool>(fromHealthKit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntriesCompanion(')
          ..write('id: $id, ')
          ..write('bedtime: $bedtime, ')
          ..write('wakeTime: $wakeTime, ')
          ..write('qualityScore: $qualityScore, ')
          ..write('fromHealthKit: $fromHealthKit, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StressEntriesTable extends StressEntries
    with TableInfo<$StressEntriesTable, DbStressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
      'level', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hrvMsMeta = const VerificationMeta('hrvMs');
  @override
  late final GeneratedColumn<double> hrvMs = GeneratedColumn<double>(
      'hrv_ms', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, level, notes, hrvMs, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stress_entries';
  @override
  VerificationContext validateIntegrity(Insertable<DbStressEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('hrv_ms')) {
      context.handle(
          _hrvMsMeta, hrvMs.isAcceptableOrUnknown(data['hrv_ms']!, _hrvMsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbStressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbStressEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}level'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      hrvMs: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}hrv_ms']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $StressEntriesTable createAlias(String alias) {
    return $StressEntriesTable(attachedDatabase, alias);
  }
}

class DbStressEntry extends DataClass implements Insertable<DbStressEntry> {
  final String id;
  final DateTime date;
  final int level;
  final String? notes;
  final double? hrvMs;
  final DateTime createdAt;
  const DbStressEntry(
      {required this.id,
      required this.date,
      required this.level,
      this.notes,
      this.hrvMs,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['level'] = Variable<int>(level);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || hrvMs != null) {
      map['hrv_ms'] = Variable<double>(hrvMs);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StressEntriesCompanion toCompanion(bool nullToAbsent) {
    return StressEntriesCompanion(
      id: Value(id),
      date: Value(date),
      level: Value(level),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      hrvMs:
          hrvMs == null && nullToAbsent ? const Value.absent() : Value(hrvMs),
      createdAt: Value(createdAt),
    );
  }

  factory DbStressEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbStressEntry(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      level: serializer.fromJson<int>(json['level']),
      notes: serializer.fromJson<String?>(json['notes']),
      hrvMs: serializer.fromJson<double?>(json['hrvMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'level': serializer.toJson<int>(level),
      'notes': serializer.toJson<String?>(notes),
      'hrvMs': serializer.toJson<double?>(hrvMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbStressEntry copyWith(
          {String? id,
          DateTime? date,
          int? level,
          Value<String?> notes = const Value.absent(),
          Value<double?> hrvMs = const Value.absent(),
          DateTime? createdAt}) =>
      DbStressEntry(
        id: id ?? this.id,
        date: date ?? this.date,
        level: level ?? this.level,
        notes: notes.present ? notes.value : this.notes,
        hrvMs: hrvMs.present ? hrvMs.value : this.hrvMs,
        createdAt: createdAt ?? this.createdAt,
      );
  DbStressEntry copyWithCompanion(StressEntriesCompanion data) {
    return DbStressEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      level: data.level.present ? data.level.value : this.level,
      notes: data.notes.present ? data.notes.value : this.notes,
      hrvMs: data.hrvMs.present ? data.hrvMs.value : this.hrvMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbStressEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('level: $level, ')
          ..write('notes: $notes, ')
          ..write('hrvMs: $hrvMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, level, notes, hrvMs, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbStressEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.level == this.level &&
          other.notes == this.notes &&
          other.hrvMs == this.hrvMs &&
          other.createdAt == this.createdAt);
}

class StressEntriesCompanion extends UpdateCompanion<DbStressEntry> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<int> level;
  final Value<String?> notes;
  final Value<double?> hrvMs;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StressEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.level = const Value.absent(),
    this.notes = const Value.absent(),
    this.hrvMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StressEntriesCompanion.insert({
    required String id,
    required DateTime date,
    required int level,
    this.notes = const Value.absent(),
    this.hrvMs = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        level = Value(level),
        createdAt = Value(createdAt);
  static Insertable<DbStressEntry> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<int>? level,
    Expression<String>? notes,
    Expression<double>? hrvMs,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (level != null) 'level': level,
      if (notes != null) 'notes': notes,
      if (hrvMs != null) 'hrv_ms': hrvMs,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StressEntriesCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<int>? level,
      Value<String?>? notes,
      Value<double?>? hrvMs,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return StressEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      level: level ?? this.level,
      notes: notes ?? this.notes,
      hrvMs: hrvMs ?? this.hrvMs,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (hrvMs.present) {
      map['hrv_ms'] = Variable<double>(hrvMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StressEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('level: $level, ')
          ..write('notes: $notes, ')
          ..write('hrvMs: $hrvMs, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusSessionsTable extends FocusSessions
    with TableInfo<$FocusSessionsTable, DbFocusSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startTimeMeta =
      const VerificationMeta('startTime');
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
      'start_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endTimeMeta =
      const VerificationMeta('endTime');
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
      'end_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _plannedMinutesMeta =
      const VerificationMeta('plannedMinutes');
  @override
  late final GeneratedColumn<int> plannedMinutes = GeneratedColumn<int>(
      'planned_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
      'tag', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, startTime, endTime, plannedMinutes, completed, tag, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<DbFocusSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(_startTimeMeta,
          startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta));
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(_endTimeMeta,
          endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta));
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('planned_minutes')) {
      context.handle(
          _plannedMinutesMeta,
          plannedMinutes.isAcceptableOrUnknown(
              data['planned_minutes']!, _plannedMinutesMeta));
    } else if (isInserting) {
      context.missing(_plannedMinutesMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    }
    if (data.containsKey('tag')) {
      context.handle(
          _tagMeta, tag.isAcceptableOrUnknown(data['tag']!, _tagMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbFocusSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbFocusSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      startTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_time'])!,
      endTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_time'])!,
      plannedMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}planned_minutes'])!,
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      tag: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $FocusSessionsTable createAlias(String alias) {
    return $FocusSessionsTable(attachedDatabase, alias);
  }
}

class DbFocusSession extends DataClass implements Insertable<DbFocusSession> {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final int plannedMinutes;
  final bool completed;
  final String? tag;
  final DateTime createdAt;
  const DbFocusSession(
      {required this.id,
      required this.startTime,
      required this.endTime,
      required this.plannedMinutes,
      required this.completed,
      this.tag,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start_time'] = Variable<DateTime>(startTime);
    map['end_time'] = Variable<DateTime>(endTime);
    map['planned_minutes'] = Variable<int>(plannedMinutes);
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FocusSessionsCompanion toCompanion(bool nullToAbsent) {
    return FocusSessionsCompanion(
      id: Value(id),
      startTime: Value(startTime),
      endTime: Value(endTime),
      plannedMinutes: Value(plannedMinutes),
      completed: Value(completed),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      createdAt: Value(createdAt),
    );
  }

  factory DbFocusSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbFocusSession(
      id: serializer.fromJson<String>(json['id']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      plannedMinutes: serializer.fromJson<int>(json['plannedMinutes']),
      completed: serializer.fromJson<bool>(json['completed']),
      tag: serializer.fromJson<String?>(json['tag']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime>(endTime),
      'plannedMinutes': serializer.toJson<int>(plannedMinutes),
      'completed': serializer.toJson<bool>(completed),
      'tag': serializer.toJson<String?>(tag),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbFocusSession copyWith(
          {String? id,
          DateTime? startTime,
          DateTime? endTime,
          int? plannedMinutes,
          bool? completed,
          Value<String?> tag = const Value.absent(),
          DateTime? createdAt}) =>
      DbFocusSession(
        id: id ?? this.id,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        plannedMinutes: plannedMinutes ?? this.plannedMinutes,
        completed: completed ?? this.completed,
        tag: tag.present ? tag.value : this.tag,
        createdAt: createdAt ?? this.createdAt,
      );
  DbFocusSession copyWithCompanion(FocusSessionsCompanion data) {
    return DbFocusSession(
      id: data.id.present ? data.id.value : this.id,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      plannedMinutes: data.plannedMinutes.present
          ? data.plannedMinutes.value
          : this.plannedMinutes,
      completed: data.completed.present ? data.completed.value : this.completed,
      tag: data.tag.present ? data.tag.value : this.tag,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbFocusSession(')
          ..write('id: $id, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('plannedMinutes: $plannedMinutes, ')
          ..write('completed: $completed, ')
          ..write('tag: $tag, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, startTime, endTime, plannedMinutes, completed, tag, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbFocusSession &&
          other.id == this.id &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.plannedMinutes == this.plannedMinutes &&
          other.completed == this.completed &&
          other.tag == this.tag &&
          other.createdAt == this.createdAt);
}

class FocusSessionsCompanion extends UpdateCompanion<DbFocusSession> {
  final Value<String> id;
  final Value<DateTime> startTime;
  final Value<DateTime> endTime;
  final Value<int> plannedMinutes;
  final Value<bool> completed;
  final Value<String?> tag;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FocusSessionsCompanion({
    this.id = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.plannedMinutes = const Value.absent(),
    this.completed = const Value.absent(),
    this.tag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusSessionsCompanion.insert({
    required String id,
    required DateTime startTime,
    required DateTime endTime,
    required int plannedMinutes,
    this.completed = const Value.absent(),
    this.tag = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        startTime = Value(startTime),
        endTime = Value(endTime),
        plannedMinutes = Value(plannedMinutes),
        createdAt = Value(createdAt);
  static Insertable<DbFocusSession> custom({
    Expression<String>? id,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<int>? plannedMinutes,
    Expression<bool>? completed,
    Expression<String>? tag,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (plannedMinutes != null) 'planned_minutes': plannedMinutes,
      if (completed != null) 'completed': completed,
      if (tag != null) 'tag': tag,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusSessionsCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? startTime,
      Value<DateTime>? endTime,
      Value<int>? plannedMinutes,
      Value<bool>? completed,
      Value<String?>? tag,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return FocusSessionsCompanion(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      completed: completed ?? this.completed,
      tag: tag ?? this.tag,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (plannedMinutes.present) {
      map['planned_minutes'] = Variable<int>(plannedMinutes.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusSessionsCompanion(')
          ..write('id: $id, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('plannedMinutes: $plannedMinutes, ')
          ..write('completed: $completed, ')
          ..write('tag: $tag, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, DbJournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _moodIndexMeta =
      const VerificationMeta('moodIndex');
  @override
  late final GeneratedColumn<int> moodIndex = GeneratedColumn<int>(
      'mood_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, moodIndex, body, tags, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(Insertable<DbJournalEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mood_index')) {
      context.handle(_moodIndexMeta,
          moodIndex.isAcceptableOrUnknown(data['mood_index']!, _moodIndexMeta));
    } else if (isInserting) {
      context.missing(_moodIndexMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbJournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbJournalEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      moodIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}mood_index'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body']),
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class DbJournalEntry extends DataClass implements Insertable<DbJournalEntry> {
  final String id;
  final DateTime date;
  final int moodIndex;
  final String? body;
  final String tags;
  final DateTime createdAt;
  const DbJournalEntry(
      {required this.id,
      required this.date,
      required this.moodIndex,
      this.body,
      required this.tags,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['mood_index'] = Variable<int>(moodIndex);
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    map['tags'] = Variable<String>(tags);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      date: Value(date),
      moodIndex: Value(moodIndex),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      tags: Value(tags),
      createdAt: Value(createdAt),
    );
  }

  factory DbJournalEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbJournalEntry(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      moodIndex: serializer.fromJson<int>(json['moodIndex']),
      body: serializer.fromJson<String?>(json['body']),
      tags: serializer.fromJson<String>(json['tags']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'moodIndex': serializer.toJson<int>(moodIndex),
      'body': serializer.toJson<String?>(body),
      'tags': serializer.toJson<String>(tags),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbJournalEntry copyWith(
          {String? id,
          DateTime? date,
          int? moodIndex,
          Value<String?> body = const Value.absent(),
          String? tags,
          DateTime? createdAt}) =>
      DbJournalEntry(
        id: id ?? this.id,
        date: date ?? this.date,
        moodIndex: moodIndex ?? this.moodIndex,
        body: body.present ? body.value : this.body,
        tags: tags ?? this.tags,
        createdAt: createdAt ?? this.createdAt,
      );
  DbJournalEntry copyWithCompanion(JournalEntriesCompanion data) {
    return DbJournalEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      moodIndex: data.moodIndex.present ? data.moodIndex.value : this.moodIndex,
      body: data.body.present ? data.body.value : this.body,
      tags: data.tags.present ? data.tags.value : this.tags,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbJournalEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('moodIndex: $moodIndex, ')
          ..write('body: $body, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, moodIndex, body, tags, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbJournalEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.moodIndex == this.moodIndex &&
          other.body == this.body &&
          other.tags == this.tags &&
          other.createdAt == this.createdAt);
}

class JournalEntriesCompanion extends UpdateCompanion<DbJournalEntry> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<int> moodIndex;
  final Value<String?> body;
  final Value<String> tags;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.moodIndex = const Value.absent(),
    this.body = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    required String id,
    required DateTime date,
    required int moodIndex,
    this.body = const Value.absent(),
    this.tags = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        moodIndex = Value(moodIndex),
        createdAt = Value(createdAt);
  static Insertable<DbJournalEntry> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<int>? moodIndex,
    Expression<String>? body,
    Expression<String>? tags,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (moodIndex != null) 'mood_index': moodIndex,
      if (body != null) 'body': body,
      if (tags != null) 'tags': tags,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalEntriesCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? date,
      Value<int>? moodIndex,
      Value<String?>? body,
      Value<String>? tags,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      moodIndex: moodIndex ?? this.moodIndex,
      body: body ?? this.body,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (moodIndex.present) {
      map['mood_index'] = Variable<int>(moodIndex.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('moodIndex: $moodIndex, ')
          ..write('body: $body, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InsightsTableTable extends InsightsTable
    with TableInfo<$InsightsTableTable, DbInsight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsightsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIndexMeta =
      const VerificationMeta('categoryIndex');
  @override
  late final GeneratedColumn<int> categoryIndex = GeneratedColumn<int>(
      'category_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _headlineMeta =
      const VerificationMeta('headline');
  @override
  late final GeneratedColumn<String> headline = GeneratedColumn<String>(
      'headline', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
      'detail', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _correlationMeta =
      const VerificationMeta('correlation');
  @override
  late final GeneratedColumn<double> correlation = GeneratedColumn<double>(
      'correlation', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _calculatedAtMeta =
      const VerificationMeta('calculatedAt');
  @override
  late final GeneratedColumn<DateTime> calculatedAt = GeneratedColumn<DateTime>(
      'calculated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isProMeta = const VerificationMeta('isPro');
  @override
  late final GeneratedColumn<bool> isPro = GeneratedColumn<bool>(
      'is_pro', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_pro" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, categoryIndex, headline, detail, correlation, calculatedAt, isPro];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insights';
  @override
  VerificationContext validateIntegrity(Insertable<DbInsight> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_index')) {
      context.handle(
          _categoryIndexMeta,
          categoryIndex.isAcceptableOrUnknown(
              data['category_index']!, _categoryIndexMeta));
    } else if (isInserting) {
      context.missing(_categoryIndexMeta);
    }
    if (data.containsKey('headline')) {
      context.handle(_headlineMeta,
          headline.isAcceptableOrUnknown(data['headline']!, _headlineMeta));
    } else if (isInserting) {
      context.missing(_headlineMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta,
          detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('correlation')) {
      context.handle(
          _correlationMeta,
          correlation.isAcceptableOrUnknown(
              data['correlation']!, _correlationMeta));
    } else if (isInserting) {
      context.missing(_correlationMeta);
    }
    if (data.containsKey('calculated_at')) {
      context.handle(
          _calculatedAtMeta,
          calculatedAt.isAcceptableOrUnknown(
              data['calculated_at']!, _calculatedAtMeta));
    } else if (isInserting) {
      context.missing(_calculatedAtMeta);
    }
    if (data.containsKey('is_pro')) {
      context.handle(
          _isProMeta, isPro.isAcceptableOrUnknown(data['is_pro']!, _isProMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbInsight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbInsight(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      categoryIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_index'])!,
      headline: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}headline'])!,
      detail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}detail'])!,
      correlation: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}correlation'])!,
      calculatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}calculated_at'])!,
      isPro: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pro'])!,
    );
  }

  @override
  $InsightsTableTable createAlias(String alias) {
    return $InsightsTableTable(attachedDatabase, alias);
  }
}

class DbInsight extends DataClass implements Insertable<DbInsight> {
  final String id;
  final int categoryIndex;
  final String headline;
  final String detail;
  final double correlation;
  final DateTime calculatedAt;
  final bool isPro;
  const DbInsight(
      {required this.id,
      required this.categoryIndex,
      required this.headline,
      required this.detail,
      required this.correlation,
      required this.calculatedAt,
      required this.isPro});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_index'] = Variable<int>(categoryIndex);
    map['headline'] = Variable<String>(headline);
    map['detail'] = Variable<String>(detail);
    map['correlation'] = Variable<double>(correlation);
    map['calculated_at'] = Variable<DateTime>(calculatedAt);
    map['is_pro'] = Variable<bool>(isPro);
    return map;
  }

  InsightsTableCompanion toCompanion(bool nullToAbsent) {
    return InsightsTableCompanion(
      id: Value(id),
      categoryIndex: Value(categoryIndex),
      headline: Value(headline),
      detail: Value(detail),
      correlation: Value(correlation),
      calculatedAt: Value(calculatedAt),
      isPro: Value(isPro),
    );
  }

  factory DbInsight.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbInsight(
      id: serializer.fromJson<String>(json['id']),
      categoryIndex: serializer.fromJson<int>(json['categoryIndex']),
      headline: serializer.fromJson<String>(json['headline']),
      detail: serializer.fromJson<String>(json['detail']),
      correlation: serializer.fromJson<double>(json['correlation']),
      calculatedAt: serializer.fromJson<DateTime>(json['calculatedAt']),
      isPro: serializer.fromJson<bool>(json['isPro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryIndex': serializer.toJson<int>(categoryIndex),
      'headline': serializer.toJson<String>(headline),
      'detail': serializer.toJson<String>(detail),
      'correlation': serializer.toJson<double>(correlation),
      'calculatedAt': serializer.toJson<DateTime>(calculatedAt),
      'isPro': serializer.toJson<bool>(isPro),
    };
  }

  DbInsight copyWith(
          {String? id,
          int? categoryIndex,
          String? headline,
          String? detail,
          double? correlation,
          DateTime? calculatedAt,
          bool? isPro}) =>
      DbInsight(
        id: id ?? this.id,
        categoryIndex: categoryIndex ?? this.categoryIndex,
        headline: headline ?? this.headline,
        detail: detail ?? this.detail,
        correlation: correlation ?? this.correlation,
        calculatedAt: calculatedAt ?? this.calculatedAt,
        isPro: isPro ?? this.isPro,
      );
  DbInsight copyWithCompanion(InsightsTableCompanion data) {
    return DbInsight(
      id: data.id.present ? data.id.value : this.id,
      categoryIndex: data.categoryIndex.present
          ? data.categoryIndex.value
          : this.categoryIndex,
      headline: data.headline.present ? data.headline.value : this.headline,
      detail: data.detail.present ? data.detail.value : this.detail,
      correlation:
          data.correlation.present ? data.correlation.value : this.correlation,
      calculatedAt: data.calculatedAt.present
          ? data.calculatedAt.value
          : this.calculatedAt,
      isPro: data.isPro.present ? data.isPro.value : this.isPro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbInsight(')
          ..write('id: $id, ')
          ..write('categoryIndex: $categoryIndex, ')
          ..write('headline: $headline, ')
          ..write('detail: $detail, ')
          ..write('correlation: $correlation, ')
          ..write('calculatedAt: $calculatedAt, ')
          ..write('isPro: $isPro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, categoryIndex, headline, detail, correlation, calculatedAt, isPro);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbInsight &&
          other.id == this.id &&
          other.categoryIndex == this.categoryIndex &&
          other.headline == this.headline &&
          other.detail == this.detail &&
          other.correlation == this.correlation &&
          other.calculatedAt == this.calculatedAt &&
          other.isPro == this.isPro);
}

class InsightsTableCompanion extends UpdateCompanion<DbInsight> {
  final Value<String> id;
  final Value<int> categoryIndex;
  final Value<String> headline;
  final Value<String> detail;
  final Value<double> correlation;
  final Value<DateTime> calculatedAt;
  final Value<bool> isPro;
  final Value<int> rowid;
  const InsightsTableCompanion({
    this.id = const Value.absent(),
    this.categoryIndex = const Value.absent(),
    this.headline = const Value.absent(),
    this.detail = const Value.absent(),
    this.correlation = const Value.absent(),
    this.calculatedAt = const Value.absent(),
    this.isPro = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InsightsTableCompanion.insert({
    required String id,
    required int categoryIndex,
    required String headline,
    required String detail,
    required double correlation,
    required DateTime calculatedAt,
    this.isPro = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        categoryIndex = Value(categoryIndex),
        headline = Value(headline),
        detail = Value(detail),
        correlation = Value(correlation),
        calculatedAt = Value(calculatedAt);
  static Insertable<DbInsight> custom({
    Expression<String>? id,
    Expression<int>? categoryIndex,
    Expression<String>? headline,
    Expression<String>? detail,
    Expression<double>? correlation,
    Expression<DateTime>? calculatedAt,
    Expression<bool>? isPro,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryIndex != null) 'category_index': categoryIndex,
      if (headline != null) 'headline': headline,
      if (detail != null) 'detail': detail,
      if (correlation != null) 'correlation': correlation,
      if (calculatedAt != null) 'calculated_at': calculatedAt,
      if (isPro != null) 'is_pro': isPro,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InsightsTableCompanion copyWith(
      {Value<String>? id,
      Value<int>? categoryIndex,
      Value<String>? headline,
      Value<String>? detail,
      Value<double>? correlation,
      Value<DateTime>? calculatedAt,
      Value<bool>? isPro,
      Value<int>? rowid}) {
    return InsightsTableCompanion(
      id: id ?? this.id,
      categoryIndex: categoryIndex ?? this.categoryIndex,
      headline: headline ?? this.headline,
      detail: detail ?? this.detail,
      correlation: correlation ?? this.correlation,
      calculatedAt: calculatedAt ?? this.calculatedAt,
      isPro: isPro ?? this.isPro,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryIndex.present) {
      map['category_index'] = Variable<int>(categoryIndex.value);
    }
    if (headline.present) {
      map['headline'] = Variable<String>(headline.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (correlation.present) {
      map['correlation'] = Variable<double>(correlation.value);
    }
    if (calculatedAt.present) {
      map['calculated_at'] = Variable<DateTime>(calculatedAt.value);
    }
    if (isPro.present) {
      map['is_pro'] = Variable<bool>(isPro.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsightsTableCompanion(')
          ..write('id: $id, ')
          ..write('categoryIndex: $categoryIndex, ')
          ..write('headline: $headline, ')
          ..write('detail: $detail, ')
          ..write('correlation: $correlation, ')
          ..write('calculatedAt: $calculatedAt, ')
          ..write('isPro: $isPro, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SleepEntriesTable sleepEntries = $SleepEntriesTable(this);
  late final $StressEntriesTable stressEntries = $StressEntriesTable(this);
  late final $FocusSessionsTable focusSessions = $FocusSessionsTable(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $InsightsTableTable insightsTable = $InsightsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        sleepEntries,
        stressEntries,
        focusSessions,
        journalEntries,
        insightsTable
      ];
}

typedef $$SleepEntriesTableCreateCompanionBuilder = SleepEntriesCompanion
    Function({
  required String id,
  required DateTime bedtime,
  required DateTime wakeTime,
  required double qualityScore,
  Value<bool> fromHealthKit,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SleepEntriesTableUpdateCompanionBuilder = SleepEntriesCompanion
    Function({
  Value<String> id,
  Value<DateTime> bedtime,
  Value<DateTime> wakeTime,
  Value<double> qualityScore,
  Value<bool> fromHealthKit,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SleepEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get bedtime => $composableBuilder(
      column: $table.bedtime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get wakeTime => $composableBuilder(
      column: $table.wakeTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get qualityScore => $composableBuilder(
      column: $table.qualityScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get fromHealthKit => $composableBuilder(
      column: $table.fromHealthKit, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SleepEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get bedtime => $composableBuilder(
      column: $table.bedtime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get wakeTime => $composableBuilder(
      column: $table.wakeTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get qualityScore => $composableBuilder(
      column: $table.qualityScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get fromHealthKit => $composableBuilder(
      column: $table.fromHealthKit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SleepEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get bedtime =>
      $composableBuilder(column: $table.bedtime, builder: (column) => column);

  GeneratedColumn<DateTime> get wakeTime =>
      $composableBuilder(column: $table.wakeTime, builder: (column) => column);

  GeneratedColumn<double> get qualityScore => $composableBuilder(
      column: $table.qualityScore, builder: (column) => column);

  GeneratedColumn<bool> get fromHealthKit => $composableBuilder(
      column: $table.fromHealthKit, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SleepEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SleepEntriesTable,
    DbSleepEntry,
    $$SleepEntriesTableFilterComposer,
    $$SleepEntriesTableOrderingComposer,
    $$SleepEntriesTableAnnotationComposer,
    $$SleepEntriesTableCreateCompanionBuilder,
    $$SleepEntriesTableUpdateCompanionBuilder,
    (
      DbSleepEntry,
      BaseReferences<_$AppDatabase, $SleepEntriesTable, DbSleepEntry>
    ),
    DbSleepEntry,
    PrefetchHooks Function()> {
  $$SleepEntriesTableTableManager(_$AppDatabase db, $SleepEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> bedtime = const Value.absent(),
            Value<DateTime> wakeTime = const Value.absent(),
            Value<double> qualityScore = const Value.absent(),
            Value<bool> fromHealthKit = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepEntriesCompanion(
            id: id,
            bedtime: bedtime,
            wakeTime: wakeTime,
            qualityScore: qualityScore,
            fromHealthKit: fromHealthKit,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime bedtime,
            required DateTime wakeTime,
            required double qualityScore,
            Value<bool> fromHealthKit = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepEntriesCompanion.insert(
            id: id,
            bedtime: bedtime,
            wakeTime: wakeTime,
            qualityScore: qualityScore,
            fromHealthKit: fromHealthKit,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SleepEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SleepEntriesTable,
    DbSleepEntry,
    $$SleepEntriesTableFilterComposer,
    $$SleepEntriesTableOrderingComposer,
    $$SleepEntriesTableAnnotationComposer,
    $$SleepEntriesTableCreateCompanionBuilder,
    $$SleepEntriesTableUpdateCompanionBuilder,
    (
      DbSleepEntry,
      BaseReferences<_$AppDatabase, $SleepEntriesTable, DbSleepEntry>
    ),
    DbSleepEntry,
    PrefetchHooks Function()>;
typedef $$StressEntriesTableCreateCompanionBuilder = StressEntriesCompanion
    Function({
  required String id,
  required DateTime date,
  required int level,
  Value<String?> notes,
  Value<double?> hrvMs,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$StressEntriesTableUpdateCompanionBuilder = StressEntriesCompanion
    Function({
  Value<String> id,
  Value<DateTime> date,
  Value<int> level,
  Value<String?> notes,
  Value<double?> hrvMs,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$StressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $StressEntriesTable> {
  $$StressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get hrvMs => $composableBuilder(
      column: $table.hrvMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$StressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StressEntriesTable> {
  $$StressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get hrvMs => $composableBuilder(
      column: $table.hrvMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$StressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StressEntriesTable> {
  $$StressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get hrvMs =>
      $composableBuilder(column: $table.hrvMs, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StressEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StressEntriesTable,
    DbStressEntry,
    $$StressEntriesTableFilterComposer,
    $$StressEntriesTableOrderingComposer,
    $$StressEntriesTableAnnotationComposer,
    $$StressEntriesTableCreateCompanionBuilder,
    $$StressEntriesTableUpdateCompanionBuilder,
    (
      DbStressEntry,
      BaseReferences<_$AppDatabase, $StressEntriesTable, DbStressEntry>
    ),
    DbStressEntry,
    PrefetchHooks Function()> {
  $$StressEntriesTableTableManager(_$AppDatabase db, $StressEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StressEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StressEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<double?> hrvMs = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StressEntriesCompanion(
            id: id,
            date: date,
            level: level,
            notes: notes,
            hrvMs: hrvMs,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required int level,
            Value<String?> notes = const Value.absent(),
            Value<double?> hrvMs = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              StressEntriesCompanion.insert(
            id: id,
            date: date,
            level: level,
            notes: notes,
            hrvMs: hrvMs,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StressEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StressEntriesTable,
    DbStressEntry,
    $$StressEntriesTableFilterComposer,
    $$StressEntriesTableOrderingComposer,
    $$StressEntriesTableAnnotationComposer,
    $$StressEntriesTableCreateCompanionBuilder,
    $$StressEntriesTableUpdateCompanionBuilder,
    (
      DbStressEntry,
      BaseReferences<_$AppDatabase, $StressEntriesTable, DbStressEntry>
    ),
    DbStressEntry,
    PrefetchHooks Function()>;
typedef $$FocusSessionsTableCreateCompanionBuilder = FocusSessionsCompanion
    Function({
  required String id,
  required DateTime startTime,
  required DateTime endTime,
  required int plannedMinutes,
  Value<bool> completed,
  Value<String?> tag,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$FocusSessionsTableUpdateCompanionBuilder = FocusSessionsCompanion
    Function({
  Value<String> id,
  Value<DateTime> startTime,
  Value<DateTime> endTime,
  Value<int> plannedMinutes,
  Value<bool> completed,
  Value<String?> tag,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FocusSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusSessionsTable> {
  $$FocusSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plannedMinutes => $composableBuilder(
      column: $table.plannedMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tag => $composableBuilder(
      column: $table.tag, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$FocusSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusSessionsTable> {
  $$FocusSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plannedMinutes => $composableBuilder(
      column: $table.plannedMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tag => $composableBuilder(
      column: $table.tag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$FocusSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusSessionsTable> {
  $$FocusSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get plannedMinutes => $composableBuilder(
      column: $table.plannedMinutes, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FocusSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FocusSessionsTable,
    DbFocusSession,
    $$FocusSessionsTableFilterComposer,
    $$FocusSessionsTableOrderingComposer,
    $$FocusSessionsTableAnnotationComposer,
    $$FocusSessionsTableCreateCompanionBuilder,
    $$FocusSessionsTableUpdateCompanionBuilder,
    (
      DbFocusSession,
      BaseReferences<_$AppDatabase, $FocusSessionsTable, DbFocusSession>
    ),
    DbFocusSession,
    PrefetchHooks Function()> {
  $$FocusSessionsTableTableManager(_$AppDatabase db, $FocusSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> startTime = const Value.absent(),
            Value<DateTime> endTime = const Value.absent(),
            Value<int> plannedMinutes = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<String?> tag = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FocusSessionsCompanion(
            id: id,
            startTime: startTime,
            endTime: endTime,
            plannedMinutes: plannedMinutes,
            completed: completed,
            tag: tag,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime startTime,
            required DateTime endTime,
            required int plannedMinutes,
            Value<bool> completed = const Value.absent(),
            Value<String?> tag = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FocusSessionsCompanion.insert(
            id: id,
            startTime: startTime,
            endTime: endTime,
            plannedMinutes: plannedMinutes,
            completed: completed,
            tag: tag,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FocusSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FocusSessionsTable,
    DbFocusSession,
    $$FocusSessionsTableFilterComposer,
    $$FocusSessionsTableOrderingComposer,
    $$FocusSessionsTableAnnotationComposer,
    $$FocusSessionsTableCreateCompanionBuilder,
    $$FocusSessionsTableUpdateCompanionBuilder,
    (
      DbFocusSession,
      BaseReferences<_$AppDatabase, $FocusSessionsTable, DbFocusSession>
    ),
    DbFocusSession,
    PrefetchHooks Function()>;
typedef $$JournalEntriesTableCreateCompanionBuilder = JournalEntriesCompanion
    Function({
  required String id,
  required DateTime date,
  required int moodIndex,
  Value<String?> body,
  Value<String> tags,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$JournalEntriesTableUpdateCompanionBuilder = JournalEntriesCompanion
    Function({
  Value<String> id,
  Value<DateTime> date,
  Value<int> moodIndex,
  Value<String?> body,
  Value<String> tags,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$JournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get moodIndex => $composableBuilder(
      column: $table.moodIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$JournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get moodIndex => $composableBuilder(
      column: $table.moodIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$JournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get moodIndex =>
      $composableBuilder(column: $table.moodIndex, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$JournalEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $JournalEntriesTable,
    DbJournalEntry,
    $$JournalEntriesTableFilterComposer,
    $$JournalEntriesTableOrderingComposer,
    $$JournalEntriesTableAnnotationComposer,
    $$JournalEntriesTableCreateCompanionBuilder,
    $$JournalEntriesTableUpdateCompanionBuilder,
    (
      DbJournalEntry,
      BaseReferences<_$AppDatabase, $JournalEntriesTable, DbJournalEntry>
    ),
    DbJournalEntry,
    PrefetchHooks Function()> {
  $$JournalEntriesTableTableManager(
      _$AppDatabase db, $JournalEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> moodIndex = const Value.absent(),
            Value<String?> body = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              JournalEntriesCompanion(
            id: id,
            date: date,
            moodIndex: moodIndex,
            body: body,
            tags: tags,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime date,
            required int moodIndex,
            Value<String?> body = const Value.absent(),
            Value<String> tags = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              JournalEntriesCompanion.insert(
            id: id,
            date: date,
            moodIndex: moodIndex,
            body: body,
            tags: tags,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$JournalEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $JournalEntriesTable,
    DbJournalEntry,
    $$JournalEntriesTableFilterComposer,
    $$JournalEntriesTableOrderingComposer,
    $$JournalEntriesTableAnnotationComposer,
    $$JournalEntriesTableCreateCompanionBuilder,
    $$JournalEntriesTableUpdateCompanionBuilder,
    (
      DbJournalEntry,
      BaseReferences<_$AppDatabase, $JournalEntriesTable, DbJournalEntry>
    ),
    DbJournalEntry,
    PrefetchHooks Function()>;
typedef $$InsightsTableTableCreateCompanionBuilder = InsightsTableCompanion
    Function({
  required String id,
  required int categoryIndex,
  required String headline,
  required String detail,
  required double correlation,
  required DateTime calculatedAt,
  Value<bool> isPro,
  Value<int> rowid,
});
typedef $$InsightsTableTableUpdateCompanionBuilder = InsightsTableCompanion
    Function({
  Value<String> id,
  Value<int> categoryIndex,
  Value<String> headline,
  Value<String> detail,
  Value<double> correlation,
  Value<DateTime> calculatedAt,
  Value<bool> isPro,
  Value<int> rowid,
});

class $$InsightsTableTableFilterComposer
    extends Composer<_$AppDatabase, $InsightsTableTable> {
  $$InsightsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryIndex => $composableBuilder(
      column: $table.categoryIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get headline => $composableBuilder(
      column: $table.headline, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get correlation => $composableBuilder(
      column: $table.correlation, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get calculatedAt => $composableBuilder(
      column: $table.calculatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPro => $composableBuilder(
      column: $table.isPro, builder: (column) => ColumnFilters(column));
}

class $$InsightsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InsightsTableTable> {
  $$InsightsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryIndex => $composableBuilder(
      column: $table.categoryIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get headline => $composableBuilder(
      column: $table.headline, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get correlation => $composableBuilder(
      column: $table.correlation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get calculatedAt => $composableBuilder(
      column: $table.calculatedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPro => $composableBuilder(
      column: $table.isPro, builder: (column) => ColumnOrderings(column));
}

class $$InsightsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsightsTableTable> {
  $$InsightsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get categoryIndex => $composableBuilder(
      column: $table.categoryIndex, builder: (column) => column);

  GeneratedColumn<String> get headline =>
      $composableBuilder(column: $table.headline, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<double> get correlation => $composableBuilder(
      column: $table.correlation, builder: (column) => column);

  GeneratedColumn<DateTime> get calculatedAt => $composableBuilder(
      column: $table.calculatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isPro =>
      $composableBuilder(column: $table.isPro, builder: (column) => column);
}

class $$InsightsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InsightsTableTable,
    DbInsight,
    $$InsightsTableTableFilterComposer,
    $$InsightsTableTableOrderingComposer,
    $$InsightsTableTableAnnotationComposer,
    $$InsightsTableTableCreateCompanionBuilder,
    $$InsightsTableTableUpdateCompanionBuilder,
    (DbInsight, BaseReferences<_$AppDatabase, $InsightsTableTable, DbInsight>),
    DbInsight,
    PrefetchHooks Function()> {
  $$InsightsTableTableTableManager(_$AppDatabase db, $InsightsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsightsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsightsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsightsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> categoryIndex = const Value.absent(),
            Value<String> headline = const Value.absent(),
            Value<String> detail = const Value.absent(),
            Value<double> correlation = const Value.absent(),
            Value<DateTime> calculatedAt = const Value.absent(),
            Value<bool> isPro = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InsightsTableCompanion(
            id: id,
            categoryIndex: categoryIndex,
            headline: headline,
            detail: detail,
            correlation: correlation,
            calculatedAt: calculatedAt,
            isPro: isPro,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int categoryIndex,
            required String headline,
            required String detail,
            required double correlation,
            required DateTime calculatedAt,
            Value<bool> isPro = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InsightsTableCompanion.insert(
            id: id,
            categoryIndex: categoryIndex,
            headline: headline,
            detail: detail,
            correlation: correlation,
            calculatedAt: calculatedAt,
            isPro: isPro,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$InsightsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InsightsTableTable,
    DbInsight,
    $$InsightsTableTableFilterComposer,
    $$InsightsTableTableOrderingComposer,
    $$InsightsTableTableAnnotationComposer,
    $$InsightsTableTableCreateCompanionBuilder,
    $$InsightsTableTableUpdateCompanionBuilder,
    (DbInsight, BaseReferences<_$AppDatabase, $InsightsTableTable, DbInsight>),
    DbInsight,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SleepEntriesTableTableManager get sleepEntries =>
      $$SleepEntriesTableTableManager(_db, _db.sleepEntries);
  $$StressEntriesTableTableManager get stressEntries =>
      $$StressEntriesTableTableManager(_db, _db.stressEntries);
  $$FocusSessionsTableTableManager get focusSessions =>
      $$FocusSessionsTableTableManager(_db, _db.focusSessions);
  $$JournalEntriesTableTableManager get journalEntries =>
      $$JournalEntriesTableTableManager(_db, _db.journalEntries);
  $$InsightsTableTableTableManager get insightsTable =>
      $$InsightsTableTableTableManager(_db, _db.insightsTable);
}
