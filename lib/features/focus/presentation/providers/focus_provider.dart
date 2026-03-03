import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/notification_service.dart';
import '../../data/datasources/focus_local_datasource.dart';
import '../../data/repositories/focus_repository_impl.dart';
import '../../domain/entities/focus_session.dart';
import '../../domain/repositories/focus_repository.dart';

final focusRepositoryProvider = Provider<FocusRepository>((ref) =>
    FocusRepositoryImpl(localDatasource: FocusLocalDatasourceImpl()));

final todaySessionCountProvider = FutureProvider<int>((ref) async {
  final result = await ref.watch(focusRepositoryProvider).getTodaySessionCount();
  return result.fold((f) => 0, (v) => v);
});

final todayFocusMinutesProvider = FutureProvider<int>((ref) async {
  final result = await ref.watch(focusRepositoryProvider).getTodayFocusMinutes();
  return result.fold((f) => 0, (v) => v);
});

// ── Pomodoro timer ─────────────────────────────────────────────────────────────
enum PomodoroPhase { work, shortBreak, longBreak }

class PomodoroState {
  final PomodoroPhase phase;
  final int secondsRemaining;
  final bool isRunning;
  final int completedPomodoros;

  const PomodoroState({
    required this.phase,
    required this.secondsRemaining,
    required this.isRunning,
    required this.completedPomodoros,
  });

  factory PomodoroState.initial() => const PomodoroState(
        phase: PomodoroPhase.work,
        secondsRemaining: AppConstants.pomodoroWorkMinutes * 60,
        isRunning: false,
        completedPomodoros: 0,
      );

  PomodoroState copyWith({
    PomodoroPhase? phase,
    int? secondsRemaining,
    bool? isRunning,
    int? completedPomodoros,
  }) =>
      PomodoroState(
        phase: phase ?? this.phase,
        secondsRemaining: secondsRemaining ?? this.secondsRemaining,
        isRunning: isRunning ?? this.isRunning,
        completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      );
}

class PomodoroNotifier extends StateNotifier<PomodoroState> {
  final FocusRepository _repo;
  Timer? _timer;
  DateTime? _sessionStart;

  PomodoroNotifier(this._repo) : super(PomodoroState.initial());

  void toggle() {
    if (state.isRunning) {
      _timer?.cancel();
      state = state.copyWith(isRunning: false);
    } else {
      _sessionStart ??= DateTime.now();
      state = state.copyWith(isRunning: true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void skipPhase() {
    _timer?.cancel();
    _sessionStart = null;
    final done = state.completedPomodoros;
    final isLong = (done + 1) % AppConstants.pomodoroLongBreakAfter == 0;
    final nextPhase = state.phase == PomodoroPhase.work
        ? (isLong ? PomodoroPhase.longBreak : PomodoroPhase.shortBreak)
        : PomodoroPhase.work;
    state = PomodoroState(
      phase: nextPhase,
      secondsRemaining: _secsFor(nextPhase),
      isRunning: false,
      completedPomodoros: done,
    );
  }

  void _tick() {
    if (state.secondsRemaining > 0) {
      state = state.copyWith(secondsRemaining: state.secondsRemaining - 1);
    } else {
      _complete();
    }
  }

  Future<void> _complete() async {
    _timer?.cancel();

    // Haptic feedback
    HapticFeedback.heavyImpact();

    final done = state.completedPomodoros + 1;

    // Save completed work session
    if (state.phase == PomodoroPhase.work && _sessionStart != null) {
      final session = FocusSession(
        id: const Uuid().v4(),
        startTime: _sessionStart!,
        endTime: DateTime.now(),
        plannedMinutes: AppConstants.pomodoroWorkMinutes,
        completed: true,
        createdAt: DateTime.now(),
      );
      await _repo.saveSession(session);
      _sessionStart = null;

      // Show notification
      await NotificationService.instance.showImmediateNotification(
        id: 100,
        title: 'Focus session complete! 🎉',
        body: 'Great job! Time for a break.',
        channelId: 'pomodoro_timer',
        channelName: 'Pomodoro Timer',
      );
    }

    // Transition to next phase
    final isLong = done % AppConstants.pomodoroLongBreakAfter == 0;
    final nextPhase = state.phase == PomodoroPhase.work
        ? (isLong ? PomodoroPhase.longBreak : PomodoroPhase.shortBreak)
        : PomodoroPhase.work;

    state = PomodoroState(
      phase: nextPhase,
      secondsRemaining: _secsFor(nextPhase),
      isRunning: false,
      completedPomodoros: done,
    );
  }

  void reset() {
    _timer?.cancel();
    _sessionStart = null;
    state = PomodoroState.initial();
  }

  int _secsFor(PomodoroPhase p) {
    switch (p) {
      case PomodoroPhase.work:
        return AppConstants.pomodoroWorkMinutes * 60;
      case PomodoroPhase.shortBreak:
        return AppConstants.pomodoroShortBreak * 60;
      case PomodoroPhase.longBreak:
        return AppConstants.pomodoroLongBreak * 60;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final pomodoroProvider =
    StateNotifierProvider<PomodoroNotifier, PomodoroState>((ref) =>
        PomodoroNotifier(ref.read(focusRepositoryProvider)));