import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/stress_entry.dart';

abstract class StressLocalDatasource {
  Future<List<StressEntry>> getStressEntries({required DateTime from, required DateTime to});
  Future<StressEntry> saveStressEntry(StressEntry entry);
  Future<void> deleteStressEntry(String id);
}

class StressLocalDatasourceImpl implements StressLocalDatasource {
  AppDatabase get _db => DatabaseService.instance;

  @override
  Future<List<StressEntry>> getStressEntries({
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (_db.select(_db.stressEntries)
          ..where((t) => t.date.isBetweenValues(from, to))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<StressEntry> saveStressEntry(StressEntry entry) async {
    await _db.into(_db.stressEntries).insertOnConflictUpdate(
      StressEntriesCompanion.insert(
        id: entry.id,
        date: entry.date,
        level: entry.level,
        notes: Value(entry.notes),
        hrvMs: Value(entry.hrvMs),
        createdAt: entry.createdAt,
      ),
    );
    return entry;
  }

  @override
  Future<void> deleteStressEntry(String id) async {
    await (_db.delete(_db.stressEntries)..where((t) => t.id.equals(id))).go();
  }

  StressEntry _toEntity(DbStressEntry row) => StressEntry(
        id: row.id,
        date: row.date,
        level: row.level,
        notes: row.notes,
        hrvMs: row.hrvMs,
        createdAt: row.createdAt,
      );
}
