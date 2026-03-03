import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/database_service.dart';
import '../../domain/entities/insight.dart';

abstract class AnalyticsLocalDatasource {
  Future<List<Insight>> getInsights();
  Future<void> saveInsight(Insight insight);
  Future<void> clearInsights();
}

class AnalyticsLocalDatasourceImpl implements AnalyticsLocalDatasource {
  AppDatabase get _db => DatabaseService.instance;

  @override
  Future<List<Insight>> getInsights() async {
    final rows = await (_db.select(_db.insightsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.calculatedAt)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<void> saveInsight(Insight insight) async {
    await _db.into(_db.insightsTable).insertOnConflictUpdate(
      InsightsTableCompanion.insert(
        id: insight.id,
        categoryIndex: insight.category.index,
        headline: insight.headline,
        detail: insight.detail,
        correlation: insight.correlation,
        calculatedAt: insight.calculatedAt,
        isPro: Value(insight.isPro),
      ),
    );
  }

  @override
  Future<void> clearInsights() async {
    await _db.delete(_db.insightsTable).go();
  }

  Insight _toEntity(DbInsight row) => Insight(
        id: row.id,
        category: InsightCategory.values[row.categoryIndex],
        headline: row.headline,
        detail: row.detail,
        correlation: row.correlation,
        calculatedAt: row.calculatedAt,
        isPro: row.isPro,
      );
}
