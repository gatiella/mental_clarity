import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/focus_session.dart';

abstract class FocusRepository {
  Future<Either<Failure, List<FocusSession>>> getSessions({
    required DateTime from,
    required DateTime to,
  });
  Future<Either<Failure, FocusSession>> saveSession(FocusSession session);
  Future<Either<Failure, void>> deleteSession(String id);
  Future<Either<Failure, int>> getTodaySessionCount();
  Future<Either<Failure, int>> getTodayFocusMinutes();
}
