import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/focus_session.dart';
import '../../domain/repositories/focus_repository.dart';
import '../datasources/focus_local_datasource.dart';

class FocusRepositoryImpl implements FocusRepository {
  final FocusLocalDatasource localDatasource;
  FocusRepositoryImpl({required this.localDatasource});

  @override
  Future<Either<Failure, List<FocusSession>>> getSessions({
    required DateTime from, required DateTime to}) async {
    try { return Right(await localDatasource.getSessions(from: from, to: to)); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, FocusSession>> saveSession(FocusSession session) async {
    try { return Right(await localDatasource.saveSession(session)); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, void>> deleteSession(String id) async {
    try { await localDatasource.deleteSession(id); return const Right(null); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, int>> getTodaySessionCount() async {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final sessions = await localDatasource.getSessions(from: start, to: now);
      return Right(sessions.where((s) => s.completed).length);
    } catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, int>> getTodayFocusMinutes() async {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final sessions = await localDatasource.getSessions(from: start, to: now);
      final total = sessions
          .where((s) => s.completed)
          .fold<int>(0, (sum, s) => sum + s.actualMinutes);
      return Right(total);
    } catch (e) { return Left(DatabaseFailure(e.toString())); }
  }
}
