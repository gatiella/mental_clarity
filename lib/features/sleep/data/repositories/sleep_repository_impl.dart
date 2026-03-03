import 'package:dartz/dartz.dart';
import 'package:health/health.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/repositories/sleep_repository.dart';
import '../datasources/sleep_local_datasource.dart';

class SleepRepositoryImpl implements SleepRepository {
  final SleepLocalDatasource localDatasource;
  final Health health;

  SleepRepositoryImpl({required this.localDatasource, required this.health});

  @override
  Future<Either<Failure, List<SleepEntry>>> getSleepEntries({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final entries = await localDatasource.getSleepEntries(from: from, to: to);
      return Right(entries);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SleepEntry>> saveSleepEntry(SleepEntry entry) async {
    try {
      final saved = await localDatasource.saveSleepEntry(entry);
      return Right(saved);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSleepEntry(String id) async {
    try {
      await localDatasource.deleteSleepEntry(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SleepEntry>>> syncFromHealthPlatform({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final types = [HealthDataType.SLEEP_ASLEEP];
      final perms = types.map((_) => HealthDataAccess.READ).toList();
      final granted = await health.requestAuthorization(types, permissions: perms);
      if (!granted) return Left(const HealthPermissionFailure());

      final data = await health.getHealthDataFromTypes(
        startTime: from,
        endTime: to,
        types: types,
      );

      final entries = data.map((p) => SleepEntry(
            id: const Uuid().v4(),
            bedtime: p.dateFrom,
            wakeTime: p.dateTo,
            qualityScore: 3.0,
            fromHealthKit: true,
            createdAt: DateTime.now(),
          )).toList();

      for (final e in entries) {
        await localDatasource.saveSleepEntry(e);
      }
      return Right(entries);
    } catch (e) {
      return Left(HealthPermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getWeeklyAverageDuration() async {
    try {
      final to   = DateTime.now();
      final from = to.subtract(const Duration(days: 7));
      final entries = await localDatasource.getSleepEntries(from: from, to: to);
      if (entries.isEmpty) return const Right(0.0);
      final avg = entries.map((e) => e.durationHours).reduce((a, b) => a + b) /
          entries.length;
      return Right(avg);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
