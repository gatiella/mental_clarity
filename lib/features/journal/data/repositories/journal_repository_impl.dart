import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';
import '../datasources/journal_local_datasource.dart';

class JournalRepositoryImpl implements JournalRepository {
  final JournalLocalDatasource localDatasource;
  JournalRepositoryImpl({required this.localDatasource});

  @override
  Future<Either<Failure, List<JournalEntry>>> getEntries({
    required DateTime from, required DateTime to}) async {
    try { return Right(await localDatasource.getEntries(from: from, to: to)); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, JournalEntry>> saveEntry(JournalEntry entry) async {
    try { return Right(await localDatasource.saveEntry(entry)); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, void>> deleteEntry(String id) async {
    try { await localDatasource.deleteEntry(id); return const Right(null); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, JournalEntry?>> getById(String id) async {
    try { return Right(await localDatasource.getById(id)); }
    catch (e) { return Left(DatabaseFailure(e.toString())); }
  }
}
