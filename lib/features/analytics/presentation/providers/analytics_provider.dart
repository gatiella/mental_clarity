import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/analytics_local_datasource.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../domain/entities/insight.dart';
import '../../domain/repositories/analytics_repository.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) =>
    AnalyticsRepositoryImpl(
        localDatasource: AnalyticsLocalDatasourceImpl()));

/// Loads insights from DB — if empty, auto-calculates first then returns.
/// This means the empty state only shows when there's genuinely not enough
/// data logged yet, not just because refresh was never tapped.
final insightsProvider = FutureProvider<List<Insight>>((ref) async {
  final repo = ref.watch(analyticsRepositoryProvider);

  // First read from DB
  final result = await repo.getInsights();
  final existing = result.fold((f) => throw Exception(f.message), (v) => v);

  // If empty, try to calculate now (user may have data but never refreshed)
  if (existing.isEmpty) {
    final refreshResult = await repo.refreshInsights();
    refreshResult.fold((f) => throw Exception(f.message), (_) {});

    // Read again after calculation
    final fresh = await repo.getInsights();
    return fresh.fold((f) => throw Exception(f.message), (v) => v);
  }

  return existing;
});

final refreshInsightsProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  final result = await repo.refreshInsights();
  result.fold((f) => throw Exception(f.message), (_) {});
});