import 'dart:convert';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/journal_entry.dart';

abstract class JournalLocalDatasource {
  Future<List<JournalEntry>> getEntries({required DateTime from, required DateTime to});
  Future<JournalEntry> saveEntry(JournalEntry entry);
  Future<void> deleteEntry(String id);
  Future<JournalEntry?> getById(String id);
}

class JournalLocalDatasourceImpl implements JournalLocalDatasource {
  AppDatabase get _db => DatabaseService.instance;

  @override
  Future<List<JournalEntry>> getEntries({
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (_db.select(_db.journalEntries)
          ..where((t) => t.date.isBetweenValues(from, to))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<JournalEntry> saveEntry(JournalEntry entry) async {
    await _db.into(_db.journalEntries).insertOnConflictUpdate(
      JournalEntriesCompanion.insert(
        id: entry.id,
        date: entry.date,
        moodIndex: entry.mood.index,
        body: Value(entry.body),
        tags: Value(jsonEncode(entry.tags)),
        createdAt: entry.createdAt,
      ),
    );
    return entry;
  }

  @override
  Future<void> deleteEntry(String id) async {
    await (_db.delete(_db.journalEntries)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<JournalEntry?> getById(String id) async {
    final row = await (_db.select(_db.journalEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  JournalEntry _toEntity(DbJournalEntry row) {
    final List<dynamic> rawTags = jsonDecode(row.tags);
    return JournalEntry(
      id: row.id,
      date: row.date,
      mood: MoodEmoji.values[row.moodIndex],
      body: row.body,
      tags: rawTags.cast<String>(),
      createdAt: row.createdAt,
    );
  }
}
