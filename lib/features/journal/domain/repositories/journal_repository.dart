import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/journal_entry.dart';

abstract class JournalRepository {
  Future<Either<Failure, List<JournalEntry>>> getEntries({
    required DateTime from,
    required DateTime to,
  });
  Future<Either<Failure, JournalEntry>> saveEntry(JournalEntry entry);
  Future<Either<Failure, void>> deleteEntry(String id);
  Future<Either<Failure, JournalEntry?>> getById(String id);
}
