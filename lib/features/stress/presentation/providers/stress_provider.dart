import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../data/datasources/stress_local_datasource.dart';
import '../../data/repositories/stress_repository_impl.dart';
import '../../domain/entities/stress_entry.dart';
import '../../domain/repositories/stress_repository.dart';

final stressRepositoryProvider = Provider<StressRepository>((ref) =>
    StressRepositoryImpl(localDatasource: StressLocalDatasourceImpl()));

final recentStressEntriesProvider = FutureProvider<List<StressEntry>>((ref) async {
  final repo = ref.watch(stressRepositoryProvider);
  final to   = DateTime.now();
  final from = to.subtract(const Duration(days: 7));
  final result = await repo.getStressEntries(from: from, to: to);
  return result.fold((f) => throw Exception(f.message), (e) => e);
});

final weeklyAverageStressProvider = FutureProvider<double>((ref) async {
  final result = await ref.watch(stressRepositoryProvider).getWeeklyAverage();
  return result.fold((f) => 0.0, (v) => v);
});

// ── Stress form ──────────────────────────────────────────────────────────────
class StressFormState {
  final int level;
  final String notes;
  final bool isLoading;
  final Failure? failure;
  final bool saved;

  const StressFormState({
    this.level = 5,
    this.notes = '',
    this.isLoading = false,
    this.failure,
    this.saved = false,
  });

  StressFormState copyWith({
    int? level,
    String? notes,
    bool? isLoading,
    Failure? failure,
    bool? saved,
  }) =>
      StressFormState(
        level: level ?? this.level,
        notes: notes ?? this.notes,
        isLoading: isLoading ?? this.isLoading,
        failure: failure,
        saved: saved ?? this.saved,
      );
}

class StressFormNotifier extends StateNotifier<StressFormState> {
  final StressRepository _repo;
  StressFormNotifier(this._repo) : super(const StressFormState());

  void setLevel(int level) => state = state.copyWith(level: level);
  void setNotes(String notes) => state = state.copyWith(notes: notes);

  // Reset form to defaults after saving
  void reset() => state = const StressFormState();

  Future<void> save() async {
    state = state.copyWith(isLoading: true, failure: null, saved: false);
    final entry = StressEntry(
      id: const Uuid().v4(), // ✅ uuid instead of millisecondsSinceEpoch
      date: DateTime.now(),
      level: state.level,
      notes: state.notes.isEmpty ? null : state.notes,
      createdAt: DateTime.now(),
    );
    final result = await _repo.saveStressEntry(entry);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, failure: f),
      (_) => state = state.copyWith(isLoading: false, saved: true),
    );
  }
}

final stressFormProvider =
    StateNotifierProvider<StressFormNotifier, StressFormState>((ref) =>
        StressFormNotifier(ref.read(stressRepositoryProvider)));