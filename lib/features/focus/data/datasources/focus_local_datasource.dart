import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/focus_session.dart';

abstract class FocusLocalDatasource {
  Future<List<FocusSession>> getSessions({required DateTime from, required DateTime to});
  Future<FocusSession> saveSession(FocusSession session);
  Future<void> deleteSession(String id);
}

class FocusLocalDatasourceImpl implements FocusLocalDatasource {
  AppDatabase get _db => DatabaseService.instance;

  @override
  Future<List<FocusSession>> getSessions({
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (_db.select(_db.focusSessions)
          ..where((t) => t.startTime.isBetweenValues(from, to))
          ..orderBy([(t) => OrderingTerm.desc(t.startTime)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<FocusSession> saveSession(FocusSession session) async {
    await _db.into(_db.focusSessions).insertOnConflictUpdate(
      FocusSessionsCompanion.insert(
        id: session.id,
        startTime: session.startTime,
        endTime: session.endTime,
        plannedMinutes: session.plannedMinutes,
        completed: Value(session.completed),
        tag: Value(session.tag),
        createdAt: session.createdAt,
      ),
    );
    return session;
  }

  @override
  Future<void> deleteSession(String id) async {
    await (_db.delete(_db.focusSessions)..where((t) => t.id.equals(id))).go();
  }

  FocusSession _toEntity(DbFocusSession row) => FocusSession(
        id: row.id,
        startTime: row.startTime,
        endTime: row.endTime,
        plannedMinutes: row.plannedMinutes,
        completed: row.completed,
        tag: row.tag,
        createdAt: row.createdAt,
      );
}
