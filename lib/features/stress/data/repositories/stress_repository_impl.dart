import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/stress_entry.dart';
import '../../domain/repositories/stress_repository.dart';
import '../datasources/stress_local_datasource.dart';

class StressRepositoryImpl implements StressRepository {
  final StressLocalDatasource localDatasource;
  StressRepositoryImpl({required this.localDatasource});

  @override
  Future<Either<Failure, List<StressEntry>>> getStressEntries({
    required DateTime from, required DateTime to}) async {
    try {
      return Right(await localDatasource.getStressEntries(from: from, to: to));
    } catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, StressEntry>> saveStressEntry(StressEntry entry) async {
    try { return Right(await localDatasource.saveStressEntry(entry)); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, void>> deleteStressEntry(String id) async {
    try { await localDatasource.deleteStressEntry(id); return const Right(null); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, double>> getWeeklyAverage() async {
    try {
      final to = DateTime.now();
      final from = to.subtract(const Duration(days: 7));
      final entries = await localDatasource.getStressEntries(from: from, to: to);
      if (entries.isEmpty) return const Right(0.0);
      final avg = entries.map((e) => e.level.toDouble()).reduce((a, b) => a + b) / entries.length;
      return Right(avg);
    } catch (e) { return Left(DatabaseFailure(e.toString())); }
  }
}
