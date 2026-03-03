import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/sleep_entry.dart';

abstract class SleepLocalDatasource {
  Future<List<SleepEntry>> getSleepEntries({required DateTime from, required DateTime to});
  Future<SleepEntry> saveSleepEntry(SleepEntry entry);
  Future<void> deleteSleepEntry(String id);
}

class SleepLocalDatasourceImpl implements SleepLocalDatasource {
  AppDatabase get _db => DatabaseService.instance;

  @override
  Future<List<SleepEntry>> getSleepEntries({
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (_db.select(_db.sleepEntries)
          ..where((t) => t.bedtime.isBetweenValues(from, to))
          ..orderBy([(t) => OrderingTerm.desc(t.bedtime)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<SleepEntry> saveSleepEntry(SleepEntry entry) async {
    await _db.into(_db.sleepEntries).insertOnConflictUpdate(
      SleepEntriesCompanion.insert(
        id: entry.id,
        bedtime: entry.bedtime,
        wakeTime: entry.wakeTime,
        qualityScore: entry.qualityScore,
        fromHealthKit: Value(entry.fromHealthKit),
        createdAt: entry.createdAt,
      ),
    );
    return entry;
  }

  @override
  Future<void> deleteSleepEntry(String id) async {
    await (_db.delete(_db.sleepEntries)..where((t) => t.id.equals(id))).go();
  }

  SleepEntry _toEntity(DbSleepEntry row) => SleepEntry(
        id: row.id,
        bedtime: row.bedtime,
        wakeTime: row.wakeTime,
        qualityScore: row.qualityScore,
        fromHealthKit: row.fromHealthKit,
        createdAt: row.createdAt,
      );
}
