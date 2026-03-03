import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../data/datasources/journal_local_datasource.dart';
import '../../data/repositories/journal_repository_impl.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';

final journalRepositoryProvider = Provider<JournalRepository>((ref) =>
    JournalRepositoryImpl(localDatasource: JournalLocalDatasourceImpl()));

final recentJournalEntriesProvider = FutureProvider<List<JournalEntry>>((ref) async {
  final repo = ref.watch(journalRepositoryProvider);
  final to   = DateTime.now();
  final from = to.subtract(const Duration(days: 30));
  final result = await repo.getEntries(from: from, to: to);
  return result.fold((f) => throw Exception(f.message), (e) => e);
});

// ── Entry form state ──────────────────────────────────────────────────────────
class JournalFormState {
  final String? editingId; // non-null when editing an existing entry
  final MoodEmoji mood;
  final String body;
  final Set<String> tags;
  final bool isLoading;
  final Failure? failure;
  final bool saved;

  const JournalFormState({
    this.editingId,
    this.mood = MoodEmoji.neutral,
    this.body = '',
    this.tags = const {},
    this.isLoading = false,
    this.failure,
    this.saved = false,
  });

  JournalFormState copyWith({
    String? editingId,
    MoodEmoji? mood,
    String? body,
    Set<String>? tags,
    bool? isLoading,
    Failure? failure,
    bool? saved,
  }) =>
      JournalFormState(
        editingId: editingId ?? this.editingId,
        mood: mood ?? this.mood,
        body: body ?? this.body,
        tags: tags ?? this.tags,
        isLoading: isLoading ?? this.isLoading,
        failure: failure,
        saved: saved ?? this.saved,
      );
}

class JournalFormNotifier extends StateNotifier<JournalFormState> {
  final JournalRepository _repo;
  JournalFormNotifier(this._repo) : super(const JournalFormState());

  void setMood(MoodEmoji mood) => state = state.copyWith(mood: mood);
  void setBody(String body)     => state = state.copyWith(body: body);

  void toggleTag(String tag) {
    final tags = Set<String>.from(state.tags);
    tags.contains(tag) ? tags.remove(tag) : tags.add(tag);
    state = state.copyWith(tags: tags);
  }

  /// ✅ Load an existing entry into the form for editing
  Future<void> loadForEdit(String id) async {
    state = state.copyWith(isLoading: true);
    final result = await _repo.getById(id);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, failure: f),
      (entry) {
        if (entry == null) {
          state = state.copyWith(isLoading: false);
          return;
        }
        state = JournalFormState(
          editingId: entry.id,
          mood: entry.mood,
          body: entry.body ?? '',
          tags: Set<String>.from(entry.tags),
          isLoading: false,
        );
      },
    );
  }

  Future<void> save() async {
    state = state.copyWith(isLoading: true, failure: null, saved: false);
    final entry = JournalEntry(
      // ✅ Preserve original ID when editing, generate new uuid for new entries
      id: state.editingId ?? const Uuid().v4(),
      date: DateTime.now(),
      mood: state.mood,
      body: state.body.isEmpty ? null : state.body,
      tags: state.tags.toList(),
      createdAt: DateTime.now(),
    );
    final result = await _repo.saveEntry(entry);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, failure: f),
      (_) => state = state.copyWith(isLoading: false, saved: true),
    );
  }

  void reset() => state = const JournalFormState();
}

final journalFormProvider =
    StateNotifierProvider<JournalFormNotifier, JournalFormState>((ref) =>
        JournalFormNotifier(ref.read(journalRepositoryProvider)));