import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/sleep_entry.dart';

abstract class SleepRepository {
  Future<Either<Failure, List<SleepEntry>>> getSleepEntries({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, SleepEntry>> saveSleepEntry(SleepEntry entry);

  Future<Either<Failure, void>> deleteSleepEntry(String id);

  /// Pulls data from HealthKit / Health Connect for the given date range.
  Future<Either<Failure, List<SleepEntry>>> syncFromHealthPlatform({
    required DateTime from,
    required DateTime to,
  });

  /// Returns the rolling 7-day average sleep duration in hours.
  Future<Either<Failure, double>> getWeeklyAverageDuration();
}
