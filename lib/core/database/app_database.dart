import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ── Tables ────────────────────────────────────────────────────────────────────

@DataClassName('DbSleepEntry')
class SleepEntries extends Table {
  TextColumn get id           => text()();
  DateTimeColumn get bedtime  => dateTime()();
  DateTimeColumn get wakeTime => dateTime().named('wake_time')();
  RealColumn get qualityScore => real().named('quality_score')();
  BoolColumn get fromHealthKit => boolean().named('from_health_kit').withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbStressEntry')
class StressEntries extends Table {
  TextColumn get id        => text()();
  DateTimeColumn get date  => dateTime()();
  IntColumn get level      => integer()();
  TextColumn get notes     => text().nullable()();
  RealColumn get hrvMs     => real().named('hrv_ms').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbFocusSession')
class FocusSessions extends Table {
  TextColumn get id            => text()();
  DateTimeColumn get startTime => dateTime().named('start_time')();
  DateTimeColumn get endTime   => dateTime().named('end_time')();
  IntColumn get plannedMinutes => integer().named('planned_minutes')();
  BoolColumn get completed     => boolean().withDefault(const Constant(false))();
  TextColumn get tag           => text().nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbJournalEntry')
class JournalEntries extends Table {
  TextColumn get id        => text()();
  DateTimeColumn get date  => dateTime()();
  IntColumn get moodIndex  => integer().named('mood_index')();
  TextColumn get body      => text().nullable()();
  TextColumn get tags      => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbInsight')
class InsightsTable extends Table {
  @override
  String get tableName => 'insights';

  TextColumn get id            => text()();
  IntColumn get categoryIndex  => integer().named('category_index')();
  TextColumn get headline      => text()();
  TextColumn get detail        => text()();
  RealColumn get correlation   => real()();
  DateTimeColumn get calculatedAt => dateTime().named('calculated_at')();
  BoolColumn get isPro         => boolean().named('is_pro').withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Database ──────────────────────────────────────────────────────────────────

@DriftDatabase(tables: [
  SleepEntries,
  StressEntries,
  FocusSessions,
  JournalEntries,
  InsightsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mental_clarity');
  }

  Future<void> clearAll() async {
    await transaction(() async {
      await delete(sleepEntries).go();
      await delete(stressEntries).go();
      await delete(focusSessions).go();
      await delete(journalEntries).go();
      await delete(insightsTable).go();
    });
  }
}