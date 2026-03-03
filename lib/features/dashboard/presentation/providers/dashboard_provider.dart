import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../journal/presentation/providers/journal_provider.dart';
import '../../../sleep/presentation/providers/sleep_provider.dart';
import '../../../stress/presentation/providers/stress_provider.dart';

// ── Streak ────────────────────────────────────────────────────────────────────

final streakProvider = FutureProvider<int>((ref) async {
  final sleepRepo   = ref.watch(sleepRepositoryProvider);
  final stressRepo  = ref.watch(stressRepositoryProvider);
  final journalRepo = ref.watch(journalRepositoryProvider);

  final now  = DateTime.now();
  final from = now.subtract(const Duration(days: 60)); // look back 60 days max

  final sleepResult   = await sleepRepo.getSleepEntries(from: from, to: now);
  final stressResult  = await stressRepo.getStressEntries(from: from, to: now);
  final journalResult = await journalRepo.getEntries(from: from, to: now);

  final sleepDays = sleepResult.fold(
      (_) => <String>{},
      (e) => e.map((s) => _dayKey(s.bedtime)).toSet());
  final stressDays = stressResult.fold(
      (_) => <String>{},
      (e) => e.map((s) => _dayKey(s.date)).toSet());
  final journalDays = journalResult.fold(
      (_) => <String>{},
      (e) => e.map((j) => _dayKey(j.date)).toSet());

  int streak = 0;
  final todayKey = _dayKey(now);
  final todayDone = sleepDays.contains(todayKey) &&
      stressDays.contains(todayKey) &&
      journalDays.contains(todayKey);

  int daysBack = todayDone ? 0 : 1;

  while (daysBack <= 60) {
    final day = now.subtract(Duration(days: daysBack));
    final key = _dayKey(day);
    if (sleepDays.contains(key) &&
        stressDays.contains(key) &&
        journalDays.contains(key)) {
      streak++;
      daysBack++;
    } else {
      break;
    }
  }

  return streak;
});

// ── Weekly Summary ────────────────────────────────────────────────────────────

class WeeklySummary {
  final double avgSleep;
  final double avgStress;
  final int focusSessions;
  final double avgMood;
  final int daysLogged;
  final double sleepVsLastWeek;   // difference in hours
  final double stressVsLastWeek;  // difference in score

  const WeeklySummary({
    required this.avgSleep,
    required this.avgStress,
    required this.focusSessions,
    required this.avgMood,
    required this.daysLogged,
    required this.sleepVsLastWeek,
    required this.stressVsLastWeek,
  });
}

final weeklySummaryProvider = FutureProvider<WeeklySummary>((ref) async {
  final sleepRepo   = ref.watch(sleepRepositoryProvider);
  final stressRepo  = ref.watch(stressRepositoryProvider);
  final journalRepo = ref.watch(journalRepositoryProvider);

  final now       = DateTime.now();
  final weekStart = now.subtract(const Duration(days: 7));
  final prevStart = now.subtract(const Duration(days: 14));

  // This week
  final sleepThis   = await sleepRepo.getSleepEntries(from: weekStart, to: now);
  final stressThis  = await stressRepo.getStressEntries(from: weekStart, to: now);
  final journalThis = await journalRepo.getEntries(from: weekStart, to: now);

  // Last week (for comparison)
  final sleepPrev  = await sleepRepo.getSleepEntries(from: prevStart, to: weekStart);
  final stressPrev = await stressRepo.getStressEntries(from: prevStart, to: weekStart);

  final sleepEntries   = sleepThis.fold((_) => [], (e) => e);
  final stressEntries  = stressThis.fold((_) => [], (e) => e);
  final journalEntries = journalThis.fold((_) => [], (e) => e);
  final sleepPrevList  = sleepPrev.fold((_) => [], (e) => e);
  final stressPrevList = stressPrev.fold((_) => [], (e) => e);

  final avgSleep = sleepEntries.isEmpty
      ? 0.0
      : sleepEntries
              .map((e) => e.wakeTime.difference(e.bedtime).inMinutes / 60.0)
              .reduce((a, b) => a + b) /
          sleepEntries.length;

  final avgStress = stressEntries.isEmpty
      ? 0.0
      : stressEntries.map((e) => e.level.toDouble()).reduce((a, b) => a + b) /
          stressEntries.length;

  final avgMood = journalEntries.isEmpty
      ? 0.0
      : journalEntries
              .map((e) => e.mood.index.toDouble())
              .reduce((a, b) => a + b) /
          journalEntries.length;

  // Days where at least one check-in happened
  final loggedDays = {
    ...sleepEntries.map((e) => _dayKey(e.bedtime)),
    ...stressEntries.map((e) => _dayKey(e.date)),
    ...journalEntries.map((e) => _dayKey(e.date)),
  }.length;

  // Previous week averages for comparison
  final prevAvgSleep = sleepPrevList.isEmpty
      ? avgSleep
      : sleepPrevList
              .map((e) => e.wakeTime.difference(e.bedtime).inMinutes / 60.0)
              .reduce((a, b) => a + b) /
          sleepPrevList.length;

  final prevAvgStress = stressPrevList.isEmpty
      ? avgStress
      : stressPrevList.map((e) => e.level.toDouble()).reduce((a, b) => a + b) /
          stressPrevList.length;

  return WeeklySummary(
    avgSleep: avgSleep,
    avgStress: avgStress,
    focusSessions: 0, // will come from focus provider — wired in dashboard
    avgMood: avgMood,
    daysLogged: loggedDays,
    sleepVsLastWeek: avgSleep - prevAvgSleep,
    stressVsLastWeek: avgStress - prevAvgStress,
  );
});

// ── Today's check-in status ───────────────────────────────────────────────────

final hasSleepTodayProvider = FutureProvider<bool>((ref) async {
  final repo  = ref.watch(sleepRepositoryProvider);
  final now   = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final result = await repo.getSleepEntries(from: start, to: now);
  return result.fold((_) => false, (entries) => entries.isNotEmpty);
});

final hasStressTodayProvider = FutureProvider<bool>((ref) async {
  final repo  = ref.watch(stressRepositoryProvider);
  final now   = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final result = await repo.getStressEntries(from: start, to: now);
  return result.fold((_) => false, (entries) => entries.isNotEmpty);
});

final hasJournalTodayProvider = FutureProvider<bool>((ref) async {
  final repo  = ref.watch(journalRepositoryProvider);
  final now   = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final result = await repo.getEntries(from: start, to: now);
  return result.fold((_) => false, (entries) => entries.isNotEmpty);
});

// ── Smart notification data ───────────────────────────────────────────────────

/// Returns contextual notification body based on last night's sleep
final smartNotificationBodyProvider = FutureProvider<String>((ref) async {
  final sleepRepo = ref.watch(sleepRepositoryProvider);
  final now   = DateTime.now();
  final since = now.subtract(const Duration(hours: 20));
  final result = await sleepRepo.getSleepEntries(from: since, to: now);
  final entries = result.fold((_) => <dynamic>[], (e) => e);
  if (entries.isEmpty) {
    return 'Log your sleep, stress, and mood to unlock insights 🌙';
  }
  final lastSleep = entries.last;
  final hours =
      lastSleep.wakeTime.difference(lastSleep.bedtime).inMinutes / 60.0;
  if (hours < 6) {
    return 'You slept ${hours.toStringAsFixed(1)}h last night — stress tends to run higher on short sleep days. Check in now 💙';
  } else if (hours >= 8) {
    return 'Great sleep last night (${hours.toStringAsFixed(1)}h)! Log today\'s check-in to track the impact 🌟';
  } else {
    return 'You slept ${hours.toStringAsFixed(1)}h last night. How are you feeling today? Log your check-in 📊';
  }
});

// ── Sleep goal ────────────────────────────────────────────────────────────────

/// Last night's sleep hours (for goal progress on dashboard)
final lastNightSleepProvider = FutureProvider<double?>((ref) async {
  final sleepRepo = ref.watch(sleepRepositoryProvider);
  final now   = DateTime.now();
  final since = now.subtract(const Duration(hours: 20));
  final result = await sleepRepo.getSleepEntries(from: since, to: now);
  final entries = result.fold((_) => <dynamic>[], (e) => e);
  if (entries.isEmpty) return null;
  final last = entries.last;
  return last.wakeTime.difference(last.bedtime).inMinutes / 60.0;
});

// ── Helpers ───────────────────────────────────────────────────────────────────

String _dayKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';