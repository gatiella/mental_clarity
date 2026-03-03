import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/stress_entry.dart';

abstract class StressRepository {
  Future<Either<Failure, List<StressEntry>>> getStressEntries({
    required DateTime from,
    required DateTime to,
  });
  Future<Either<Failure, StressEntry>> saveStressEntry(StressEntry entry);
  Future<Either<Failure, void>> deleteStressEntry(String id);
  Future<Either<Failure, double>> getWeeklyAverage();
}
