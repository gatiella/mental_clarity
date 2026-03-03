import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../data/datasources/sleep_local_datasource.dart';
import '../../data/repositories/sleep_repository_impl.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/repositories/sleep_repository.dart';

// ── Repository provider ─────────────────────────────────────────────────────
final sleepRepositoryProvider = Provider<SleepRepository>((ref) {
  return SleepRepositoryImpl(
    localDatasource: SleepLocalDatasourceImpl(),
    health: Health(),
  );
});

// ── Recent sleep entries (last 7 days) ─────────────────────────────────────
final recentSleepEntriesProvider = FutureProvider<List<SleepEntry>>((ref) async {
  final repo = ref.watch(sleepRepositoryProvider);
  final to   = DateTime.now();
  final from = to.subtract(const Duration(days: 7));
  final result = await repo.getSleepEntries(from: from, to: to);
  return result.fold((f) => throw Exception(f.message), (entries) => entries);
});

// ── Weekly average ──────────────────────────────────────────────────────────
final weeklyAverageSleepProvider = FutureProvider<double>((ref) async {
  final repo   = ref.watch(sleepRepositoryProvider);
  final result = await repo.getWeeklyAverageDuration();
  return result.fold((f) => 0.0, (avg) => avg);
});

// ── Sleep form state ────────────────────────────────────────────────────────
class SleepFormState {
  final DateTime bedtime;
  final DateTime wakeTime;
  final double qualityScore;
  final bool isLoading;
  final Failure? failure;
  final bool saved;

  const SleepFormState({
    required this.bedtime,
    required this.wakeTime,
    required this.qualityScore,
    required this.isLoading,
    this.failure,
    this.saved = false,
  });

  factory SleepFormState.initial() {
    final now = DateTime.now();
    return SleepFormState(
      bedtime: now.subtract(const Duration(hours: 8)),
      wakeTime: now,
      qualityScore: 3.0,
      isLoading: false,
    );
  }

  SleepFormState copyWith({
    DateTime? bedtime,
    DateTime? wakeTime,
    double? qualityScore,
    bool? isLoading,
    Failure? failure,
    bool? saved,
  }) =>
      SleepFormState(
        bedtime: bedtime ?? this.bedtime,
        wakeTime: wakeTime ?? this.wakeTime,
        qualityScore: qualityScore ?? this.qualityScore,
        isLoading: isLoading ?? this.isLoading,
        failure: failure,
        saved: saved ?? this.saved,
      );
}

class SleepFormNotifier extends StateNotifier<SleepFormState> {
  final SleepRepository _repo;
  SleepFormNotifier(this._repo) : super(SleepFormState.initial());

  void setBedtime(DateTime dt)  => state = state.copyWith(bedtime: dt);
  void setWakeTime(DateTime dt) => state = state.copyWith(wakeTime: dt);
  void setQuality(double q)     => state = state.copyWith(qualityScore: q);

  Future<void> save() async {
    state = state.copyWith(isLoading: true, failure: null, saved: false);
    final entry = SleepEntry(
      id: const Uuid().v4(),
      bedtime: state.bedtime,
      wakeTime: state.wakeTime,
      qualityScore: state.qualityScore,
      fromHealthKit: false,
      createdAt: DateTime.now(),
    );
    final result = await _repo.saveSleepEntry(entry);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, failure: f),
      (_) => state = state.copyWith(isLoading: false, saved: true),
    );
  }

  void reset() => state = SleepFormState.initial();
}

final sleepFormProvider =
    StateNotifierProvider<SleepFormNotifier, SleepFormState>((ref) =>
        SleepFormNotifier(ref.read(sleepRepositoryProvider)));