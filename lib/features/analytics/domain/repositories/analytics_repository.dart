import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/insight.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, List<Insight>>> getInsights();
  Future<Either<Failure, void>> refreshInsights();
  Future<Either<Failure, Insight?>> getInsightById(String id);
}
