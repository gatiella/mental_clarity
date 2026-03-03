import '../database/app_database.dart';

/// Singleton wrapper around AppDatabase.
/// Call [DatabaseService.instance] anywhere after init.
class DatabaseService {
  DatabaseService._();

  static AppDatabase? _db;

  static AppDatabase get instance {
    _db ??= AppDatabase();
    return _db!;
  }

  static Future<void> closeAndReset() async {
    await _db?.close();
    _db = null;
  }
}
