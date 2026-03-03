import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>(
    (_) => const FlutterSecureStorage());

final onboardingDoneProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final val = await storage.read(key: AppConstants.keyOnboardingDone);
  return val == 'true';
});

// ── Settings keys ─────────────────────────────────────────────────────────────
abstract class _Keys {
  static const healthSync    = 'health_sync_enabled';
  static const dailyReminder = 'daily_reminder_enabled';
  static const weeklyInsight = 'weekly_insight_enabled';
  static const sleepGoal     = 'sleep_goal_hours';       // NEW
}

class SettingsState {
  final bool onboardingDone;
  final bool healthSyncEnabled;
  final bool dailyReminderEnabled;
  final bool weeklyInsightEnabled;
  final double sleepGoalHours;   // NEW

  const SettingsState({
    this.onboardingDone = false,
    this.healthSyncEnabled = false,
    this.dailyReminderEnabled = true,
    this.weeklyInsightEnabled = true,
    this.sleepGoalHours = AppConstants.sleepTargetHours, // default 7.5
  });

  SettingsState copyWith({
    bool? onboardingDone,
    bool? healthSyncEnabled,
    bool? dailyReminderEnabled,
    bool? weeklyInsightEnabled,
    double? sleepGoalHours,
  }) =>
      SettingsState(
        onboardingDone: onboardingDone ?? this.onboardingDone,
        healthSyncEnabled: healthSyncEnabled ?? this.healthSyncEnabled,
        dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
        weeklyInsightEnabled: weeklyInsightEnabled ?? this.weeklyInsightEnabled,
        sleepGoalHours: sleepGoalHours ?? this.sleepGoalHours,
      );
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final FlutterSecureStorage _storage;
  SettingsNotifier(this._storage) : super(const SettingsState()) {
    _loadAll();
  }

  Future<void> _loadAll() async {
    final health  = await _storage.read(key: _Keys.healthSync);
    final daily   = await _storage.read(key: _Keys.dailyReminder);
    final weekly  = await _storage.read(key: _Keys.weeklyInsight);
    final goal    = await _storage.read(key: _Keys.sleepGoal);
    state = SettingsState(
      healthSyncEnabled:    health == 'true',
      dailyReminderEnabled: daily  != 'false',
      weeklyInsightEnabled: weekly != 'false',
      sleepGoalHours: goal != null
          ? double.tryParse(goal) ?? AppConstants.sleepTargetHours
          : AppConstants.sleepTargetHours,
    );
  }

  Future<void> completeOnboarding() async {
    await _storage.write(key: AppConstants.keyOnboardingDone, value: 'true');
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> setHealthSync(bool value) async {
    await _storage.write(key: _Keys.healthSync, value: value.toString());
    state = state.copyWith(healthSyncEnabled: value);
  }

  Future<void> setDailyReminder(bool value) async {
    await _storage.write(key: _Keys.dailyReminder, value: value.toString());
    state = state.copyWith(dailyReminderEnabled: value);
  }

  Future<void> setWeeklyInsight(bool value) async {
    await _storage.write(key: _Keys.weeklyInsight, value: value.toString());
    state = state.copyWith(weeklyInsightEnabled: value);
  }

  Future<void> setSleepGoal(double hours) async {
    await _storage.write(key: _Keys.sleepGoal, value: hours.toString());
    state = state.copyWith(sleepGoalHours: hours);
  }

  Future<void> clearAllData() async {
    await _storage.deleteAll();
    state = const SettingsState();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) =>
        SettingsNotifier(ref.read(secureStorageProvider)));